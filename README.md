# helmfile

Docker image for Kubernetes deploys in CI/CD pipelines.

Bundled tools:

- helmfile, helm, helm diff (from the official helmfile base image, which also
  ships helm-secrets, helm-s3, helm-git, kustomize, sops, age)
- kubectl (latest stable, layered on top)
- node (npm, npx included)

## Image

Published to GHCR as `ghcr.io/micromaniacs/helmfile` (the image name is derived
from the repository name):

- Tags: `latest`, major (e.g. `1`), major.minor (e.g. `1.8`) and the full
  version (e.g. `1.8.7`); all track the newest build
- Multi-arch: `linux/amd64` and `linux/arm64`
- Alpine-based via the official helmfile base image (shell available, so scripts
  work)
- Rebuilt daily at 03:00 UTC via CI (also manually triggerable); untagged
  versions are cleaned up automatically
- CI always builds with the newest stable helmfile, kubectl, Node.js and Alpine
  releases

## Local build

The `ARG` defaults in the `Dockerfile` only apply to local builds; CI builds
with the newest stable tool versions. Run `make build` to build
`ghcr.io/micromaniacs/helmfile:local` and `make smoke` to run every bundled tool
in it; both need Docker.

## License

[BSD-2-Clause](LICENSE)
