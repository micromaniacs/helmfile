# helmfile

A Docker image for Kubernetes deploys in CI/CD: the official helmfile image with
kubectl and Node.js layered on top. The bundled tool set and the image tags are
in [README.md](README.md); the contributor workflow is in
[CONTRIBUTING.md](CONTRIBUTING.md).

## Working in this repository

### Documentation conventions

- All documentation is written in English.
- `README.md` is for humans, this file is for agents.
- Do not duplicate docs — cross-reference instead.
- Human-first: anything useful to both humans and agents goes in `README.md`.
- The bundled tool set lives in `README.md` — keep it there, do not repeat it
  here.

### Image design decisions (not recorded elsewhere)

- Final base image: the official `ghcr.io/helmfile/helmfile:v<version>` (pinned
  to the latest helmfile release, resolved by the workflow from the GitHub API)
  — chosen after hand-mounting the helm-diff plugin broke at runtime: the plugin
  archive wraps its content in a `diff/` directory, which helm's one-level
  plugin glob missed, so `helm diff` failed with "unknown command diff for
  helm". The base is alpine-based and ships helmfile, helm, helm-diff and the
  other plugins correctly installed, plus its own helm env (`HOME=/helm`,
  `HELM_DATA_HOME`, …) — we no longer set helm ENV or download/assemble
  helm/helm-diff ourselves
- Our layers on top: (1) kubectl latest stable from dl.k8s.io, overriding the
  base's older upstream-pinned kubectl at `/usr/local/bin/kubectl` — the builder
  stage detects its architecture at build time via `uname -m` (x86_64→amd64,
  aarch64→arm64), not `ARG TARGETARCH` (classic docker builders don't populate
  automatic platform args); (2) Node.js delivered multi-stage from
  `docker.io/library/node:<version>-alpine` (musl binary) — COPY of the node
  binary + node_modules, then npm/npx symlinks recreated with `ln -sf` (Docker
  COPY dereferences symlinks, which silently broke `npm` with "Cannot find
  module ../lib/cli.js"); the final stage runs
  `apk add --no-cache libatomic libstdc++`. Ships node+npm+npx only — no
  corepack (dropped from the Node.js ≥ 25 distribution)
- Node version = semver-max of exact `<X.Y.Z>-alpine` tags from the Docker Hub
  tag API (`hub.docker.com/v2/repositories/library/node/tags/?name=alpine`) that
  have both `linux/amd64` and `linux/arm64` images. The `?name=alpine` filter is
  required: Hub orders tags by last push, and the crowd of named alias tags
  (`lts-*`, `krypton-*`, `current-*`, …) pushed exact `X.Y.Z-alpine` tags off
  the first 100-result page, which broke the resolver ("no multi-arch node tag
  found"). Not the nodejs.org dist index: docker-node images lag nodejs.org
  releases by ~1.5–2 days (arm64 is built from source), which would break the
  daily 03:00 UTC cron; resolving from Docker Hub guarantees the pinned tag
  exists multi-arch at build time
- Tool versions (kubectl/helmfile/node/alpine): latest stable discovered by the
  workflow on every build, no pinning. kubectl comes from dl.k8s.io; helmfile (→
  base image tag) from the GitHub API, called with the workflow token because
  anonymous calls are limited to 60 requests/hour per IP and failed with `403`;
  node and alpine from the Docker Hub tag API — node: exact `X.Y.Z-alpine` tags,
  alpine: exact `X.Y` tags, both required to have `linux/amd64` and
  `linux/arm64` images. Alpine is not taken from the dl-cdn.alpinelinux.org
  directory index: it lists a new release before the Docker Hub tag exists,
  which broke CI with `alpine:3.25: not found`
- Builder stage (alpine) only downloads kubectl
- Build & publish: `.github/workflows/docker.yml` builds the multi-arch image
  (daily 03:00 UTC + manual) and pushes it to GHCR, then smoke-tests the pushed
  `:latest`
  (`helmfile version && helm version && helm diff version && kubectl version --client && node --version && npm --version`),
  then deletes untagged GHCR image versions (`dataaxiom/ghcr-cleanup-action`);
  tagged versions are never deleted

### Layout

- `Dockerfile` is committed and edited directly. Its global `ARG`s are version
  defaults that only apply to local builds. `ARG KUBECTL_VERSION` is re-declared
  without a default inside the builder stage so that it inherits the global
  value
- `.github/workflows/docker.yml` discovers the newest stable tool versions,
  passes them as build args and publishes with `docker/metadata-action` tags
  (derived from the bundled helmfile version; the tag list is in `README.md`)
  and labels

## Checks

- `make check` verifies the Markdown formatting and needs the prettier CLI (3.x)
  on `PATH`. Format changed Markdown files with `make format` and changed YAML
  files with `npx prettier --write .github/`.
- A change is verified when `make build` and then `make smoke` succeed: they
  build `ghcr.io/micromaniacs/helmfile:local` and run every bundled tool in it.
  The build uses the `ARG` defaults, while CI uses the newest stable versions.
- The lookups below are copied from the workflow's
  `Discover latest tool versions` step (keep them in sync; the GitHub API call
  is anonymous here). Run them after changing that step, when all four variables
  must be non-empty, or to pass the discovered versions as
  `--build-arg NAME=value` to `docker build` and test with what CI will use:

```sh
KUBECTL_VERSION="$(curl -fsSL 'https://dl.k8s.io/release/stable.txt' | sed 's/^v//' | tr -d '[:space:]')"
HELMFILE_VERSION="$(curl -fsSL \
  -H 'Accept: application/vnd.github+json' \
  'https://api.github.com/repos/helmfile/helmfile/releases/latest' \
  | jq -r '.tag_name | select(. != null) | ltrimstr("v")')"
NODE_VERSION="$(curl -fsSL 'https://hub.docker.com/v2/repositories/library/node/tags/?name=alpine&page_size=100' \
  | jq -r '[.results[]? | select(.name | test("^[0-9]+\\.[0-9]+\\.[0-9]+-alpine$")) | select(([.images[]? | select(.os == "linux") | .architecture] | (index("amd64") != null) and (index("arm64") != null))) | .name | rtrimstr("-alpine")] | sort_by(split(".") | map(tonumber)) | last // empty')"
ALPINE_VERSION="$(curl -fsSL 'https://hub.docker.com/v2/repositories/library/alpine/tags/?page_size=100' \
  | jq -r '[.results[]? | select(.name | test("^[0-9]+\\.[0-9]+$")) | select(([.images[]? | select(.os == "linux") | .architecture] | (index("amd64") != null) and (index("arm64") != null))) | .name] | sort_by(split(".") | map(tonumber)) | last // empty')"
```

## Git boundaries

- Commit, push, and tag only on the user's explicit request. There are no
  releases: image tags come from the `docker` workflow, never from git tags.
