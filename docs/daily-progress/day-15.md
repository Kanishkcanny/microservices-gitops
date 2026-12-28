
# Day 15: Kubernetes Health Check Automation

## Objective

Build a reusable Bash automation script to monitor Kubernetes cluster health, pod readiness, deployment availability, and Argo CD application status.

## Environment

- Operating System: Debian GNU/Linux 13 (WSL2)
- Container Runtime: containerd
- Kubernetes: Kind
- Kubernetes Version: v1.37.0
- GitOps: Argo CD
- Scripting Language: Bash
- JSON Processor: jq 1.7
- Version Control: Git and GitHub

## Implementation

Created:

`scripts/k8s-health-check.sh`

The script performs five checks:

1. Dependency validation (kubectl and jq).
2. Kubernetes node readiness.
3. Pod and container readiness.
4. Deployment replica availability.
5. Argo CD application sync and health.

### Pod Readiness Validation

Uses Kubernetes JSON output and jq to inspect:

- Pod phase.
- Regular container readiness.
- Init container waiting states.
- Failed init container termination.
- Container status availability.

Successfully completed init containers are accepted.

Completed pods are excluded from readiness validation.

### Deployment Validation

Compares desired deployment replicas against available replicas.

Reports deployments with unavailable replicas.

### Argo CD Validation

Checks whether applications are:

- Synced.
- Healthy.

### Error Handling

Added handling for:

- Missing kubectl or jq.
- Kubernetes API retrieval failures.
- Missing nodes, pods, deployments, or Argo CD applications.
- Unhealthy resources.

### Health Summary

The script reports:

- Passed checks.
- Failed checks.
- Overall cluster health.

Exit codes:

- 0: All checks passed.
- 1: One or more checks failed.

## Dependencies

Installed jq:

```bash
sudo apt update
sudo apt install -y jq
```

Verified:

```bash
jq --version
command -v jq
```

## Testing

### 1. Bash Syntax Validation

```bash
bash -n scripts/k8s-health-check.sh
```

Result: Passed with no syntax errors.

### 2. Healthy Cluster Test

Executed:

```bash
./scripts/k8s-health-check.sh
echo $?
```

Results:

| Component | Result |
|---|---|
| Dependencies | PASS |
| Node readiness | PASS |
| Pod readiness | PASS |
| Deployment availability | PASS |
| Argo CD applications | PASS |

Summary:

- Passed: 5
- Failed: 0
- Overall Status: HEALTHY
- Exit Code: 0

### 3. Failure Detection Test

Created an isolated test namespace:

```bash
kubectl create namespace health-check-test
```

Created a deployment with an intentionally invalid image:

```bash
kubectl create deployment broken-test \
  --image=invalid-image-name-12345:latest \
  -n health-check-test
```

The test pod entered an image-pull failure state.

Executed the health-check script.

Detected failures:

- Pod readiness check detected the unhealthy pod.
- Deployment check detected unavailable replicas.
- Desired replicas: 1.
- Available replicas: 0.

Summary:

- Passed: 3
- Failed: 2
- Overall Status: UNHEALTHY
- Exit Code: 1

### 4. Test Environment Cleanup

Deleted the temporary namespace:

```bash
kubectl delete namespace health-check-test
```

Verified that the namespace no longer existed.

### 5. Final Cluster Verification

Executed the health-check script again after cleanup.

Result:

- Cluster returned to HEALTHY.
- Exit Code: 0.

## Learnings

- Automating Kubernetes health checks using Bash.
- Parsing Kubernetes JSON output with jq.
- Understanding pod phases and container readiness.
- Handling init container states.
- Checking deployment desired and available replicas.
- Validating Argo CD application health.
- Implementing Bash error handling.
- Using exit codes for CI/CD integration.
- Testing both healthy and unhealthy cluster scenarios.

## Outcome

Successfully implemented and tested a reusable, read-only Kubernetes health-check automation script.

The script detects unhealthy pods and unavailable deployment replicas, validates Argo CD application status, and returns meaningful exit codes.

It can serve as a foundation for future GitHub Actions monitoring integration.

## Next Steps

- Add configurable namespace filtering.
- Improve reporting and logging.
- Integrate health checks into GitHub Actions.
- Add automated failure testing.

## GitHub Actions CI Integration

Created a dedicated GitHub Actions workflow:

`.github/workflows/kubernetes-health-check.yml`

### Workflow Responsibilities

1. Checks out the repository.
2. Installs jq.
3. Sets up Docker Buildx.
4. Creates a temporary Kind cluster.
5. Builds User Service and Order Service Docker images.
6. Loads locally built images into Kind.
7. Deploys microservices using the CI Kustomize overlay.
8. Waits for both deployments to become available.
9. Executes the Kubernetes health-check script.
10. Collects Kubernetes diagnostics if a step fails.
11. Deletes the temporary Kind cluster.

### CI-specific Kustomize Overlay

Created:

`kubernetes/overlays/ci/kustomization.yaml`

The overlay:
- Uses locally built Docker images.
- Sets image pull policy to `IfNotPresent`.
- Configures one replica for each service.
- Keeps development and production overlays separate.

### Health Check Configuration

The workflow sets:

`CHECK_ARGOCD=false`

Argo CD validation is skipped in CI because the temporary Kind cluster does not install Argo CD.

Local execution continues to validate Argo CD by default.

### Validation

- YAML parsing: PASS.
- Bash syntax validation: PASS.
- Git whitespace validation: PASS.
- Local Kubernetes health check: PASS.
- CI workflow execution: Pending.

The complete GitHub Actions workflow still needs to be executed and verified.
