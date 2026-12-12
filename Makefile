.DEFAULT_GOAL := help

# build and smoke need Docker and pull base images from registries. The
# format targets require the prettier CLI (3.x) on PATH; printWidth and
# proseWrap come from .prettierrc.
IMAGE := ghcr.io/micromaniacs/helmfile
SMOKE := helmfile version && helm version && helm diff version \
	&& kubectl version --client && node --version \
	&& npm --version

.PHONY: help
help: ## Show available targets
	@awk 'BEGIN { FS = "## " } /^[a-zA-Z0-9_-]+:.* ##/ \
	{ sub(/:.*/, "", $$1); printf "  %-16s %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

.PHONY: build
build: ## Build the local image tagged local
	docker build -t $(IMAGE):local .

.PHONY: smoke
smoke: ## Run every bundled tool in the local image
	docker run --rm $(IMAGE):local sh -c '$(SMOKE)'

.PHONY: format
format: ## Rewrite every Markdown file with Prettier
	prettier --write "**/*.md"

.PHONY: format-check
format-check: ## Verify Markdown formatting without changing files
	prettier --check "**/*.md"

.PHONY: check
check: format-check ## Run every gate that needs no Docker: format-check
