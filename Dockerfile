ARG HELMFILE_VERSION=1.8.7
ARG NODE_VERSION=26.14.0
ARG ALPINE_VERSION=3.25
ARG KUBECTL_VERSION=1.37.3

FROM docker.io/library/node:${NODE_VERSION}-alpine AS node

FROM alpine:${ALPINE_VERSION} AS builder

ARG KUBECTL_VERSION

RUN apk add --no-cache curl \
 && mkdir -p /out \
 && case "$(uname -m)" in \
      x86_64) KUBECTL_ARCH=amd64 ;; \
      aarch64) KUBECTL_ARCH=arm64 ;; \
      *) echo "unsupported architecture: $(uname -m)" >&2 && exit 1 ;; \
    esac \
 && curl -fsSLo /out/kubectl "https://dl.k8s.io/release/v${KUBECTL_VERSION}/bin/linux/${KUBECTL_ARCH}/kubectl" \
 && chmod +x /out/kubectl

FROM ghcr.io/helmfile/helmfile:v${HELMFILE_VERSION}
RUN apk add --no-cache libatomic libstdc++

COPY --from=builder /out/kubectl /usr/local/bin/kubectl
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -sf ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
 && ln -sf ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

WORKDIR /tmp
