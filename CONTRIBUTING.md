# Contributing

## Proposing a change

Open a pull request against `master` that explains the purpose and scope of the
change and lists the verification you ran.

## Branch naming

- Never push to `master`.
- Use `type/<kebab-desc>` for branch names, with a type of `feat`, `fix`,
  `docs`, `refactor`, `test`, or `chore`.

## Commit messages

No conventional prefixes (`feat:`, `fix:`, …). Write the subject in the past
tense, for example `Added node to the image`. Keep the subject under 72
characters and write no description body.

## Validation

- `make check` verifies the Markdown formatting and needs the prettier CLI (3.x)
  on `PATH`.
- A change to the image is verified with `make build` and `make smoke`, which
  build `ghcr.io/micromaniacs/helmfile:local` and run every bundled tool in it.
  Both need Docker; the build uses the `ARG` defaults, while CI uses the newest
  stable helmfile versions.

## Development

- CI discovers the newest stable tool versions and passes them as build args;
  the `ARG` defaults in the `Dockerfile` only apply to local builds.
- Format changed Markdown files with `make format` and changed YAML files with
  `npx prettier --write .github/`.

## Publishing

Nothing to do manually. The `docker` workflow
([`.github/workflows/docker.yml`](.github/workflows/docker.yml)) builds the
multi-arch image and pushes it to GHCR daily at 03:00 UTC, or on demand via
`workflow_dispatch`. Untagged image versions are cleaned up automatically. There
are no releases, git tags or changelog. Image tags are derived at build time
from the bundled helmfile version by `docker/metadata-action`: `latest`, major,
major.minor and the full version. Tagged versions are never deleted.
