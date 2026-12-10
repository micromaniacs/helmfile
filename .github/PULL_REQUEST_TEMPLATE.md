## Summary

Describe the change and its motivation.

## Verification

- [ ] `docker build -t image .`
- [ ] `docker run --rm image:latest sh -c 'helmfile version && helm version && helm diff version && kubectl version --client && node --version && npm --version'`

Include relevant output and explain any checks that were not run.
