## Workflow Responsibilities

1. Checks out the repository.
2. Installs `jq`.
3. Sets up Docker Buildx.
4. Creates a temporary Kind cluster.
5. Builds User Service and Order Service Docker images.
6. Loads locally built images into Kind.
7. Deploys microservices using the CI Kustomize overlay.
8. Waits for both deployments to become available.
9. Validates Kubernetes nodes, pods and deployments.
10. Executes the Kubernetes health-check script.
11. Collects Kubernetes diagnostics if a step fails.
12. Deletes the temporary Kind cluster.

### CI-specific Kustomize Overlay

Created:

`kubernetes/overlays/ci/kustomization.yaml`

The overlay:

- Uses locally built Docker images.
- Sets image pull policy to `IfNotPresent`.
- Configures one replica for each service.
- Keeps CI, development and production configurations separate.
- Uses dedicated CI image tags for both services.

### Health Check Configuration

The workflow sets:

`CHECK_ARGOCD=false`

Argo CD validation is skipped in CI because the temporary Kind cluster does not install Argo CD.

Local execution continues to validate Argo CD by default.

### Validation Results

- YAML parsing: PASS.
- Bash syntax validation: PASS.
- Git whitespace validation: PASS.
- CI Kustomize rendering: PASS.
- Local Kubernetes health check: PASS.
- Kubernetes node readiness: PASS.
- Pod health validation: PASS.
- Deployment availability validation: PASS.
- Local Argo CD application health: PASS.
- GitHub Actions Kubernetes Health Check: PASS.
- GitHub Actions Microservices CI: PASS.
- Fresh Kind cluster deployment validation: PASS.
- Automatic Kind cluster cleanup: PASS.

### GitHub Actions Execution

Both GitHub Actions workflows completed successfully on the `main` branch.

| Workflow | Result | Duration |
|---|---|---|
| Kubernetes Health Check | PASS | 1m 47s |
| Microservices CI | PASS | 1m 12s |

Commit verified: `dff0e98`

### Outcome

Implemented and verified automated Kubernetes health-check CI using GitHub Actions and Kind.

The pipeline builds Docker images, deploys microservices into an isolated Kubernetes cluster, validates workload health, collects diagnostics on failure and automatically cleans up the temporary cluster.

Both application-level CI and Kubernetes deployment validation completed successfully.
