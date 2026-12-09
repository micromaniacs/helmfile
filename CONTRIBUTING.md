# Contributing

## Branching

- Never push to `master`.
- Branch from `master`: `git checkout -b feat/<topic>`.
- Commit messages: no conventional prefixes (`feat:`, `fix:`, …), past tense —
  e.g. `Added node to the image`, `Fixed the CI build`.

## Development

Build and test the image locally before pushing:

```sh
docker build -t ghcr.io/micromaniacs/helmfile:local .
docker run --rm ghcr.io/micromaniacs/helmfile:local sh -c 'helmfile version && helm version && helm diff version && kubectl version --client && node --version && npm --version'
```

CI discovers the newest stable tool versions and passes them as build args;
the `ARG` defaults in the `Dockerfile` only apply to local builds.

Format changed Markdown and YAML files with Prettier:

```sh
npx prettier --write README.md CONTRIBUTING.md .github/
```

## Publishing

Nothing to do manually. The `docker` workflow
([`.github/workflows/docker.yml`](.github/workflows/docker.yml)) builds the
multi-arch image and pushes it to GHCR daily at 03:00 UTC, or on demand via
`workflow_dispatch`. Untagged image versions are cleaned up automatically.
There are no releases, git tags or changelog. Image tags are derived at build
time from the bundled helmfile version by `docker/metadata-action`: `latest`,
major, major.minor and the full version. Tagged versions are never deleted.
