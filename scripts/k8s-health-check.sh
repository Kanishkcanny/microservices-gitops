
#!/usr/bin/env bash

set -uo pipefail

PASS_COUNT=0
FAIL_COUNT=0

pass() {
    echo "[PASS] $1"
    ((PASS_COUNT+=1))
}

fail() {
    echo "[FAIL] $1"
    ((FAIL_COUNT+=1))
}

echo "======================================"
echo "       KUBERNETES HEALTH CHECK"
echo "======================================"
echo "Date: $(date)"
echo

# 0. Dependency validation
echo "========== DEPENDENCY CHECK =========="

MISSING=0

for cmd in kubectl jq; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        fail "Required command not found: $cmd"
        MISSING=1
    fi
done

if [[ "$MISSING" -eq 1 ]]; then
    echo "Cannot continue without required dependencies."
    exit 1
fi

pass "kubectl and jq are installed"

CONTEXT=$(kubectl config current-context 2>/dev/null)

if [[ -z "$CONTEXT" ]]; then
    fail "Unable to determine Kubernetes context"
    exit 1
fi

echo "Context: $CONTEXT"
echo

# 1. Node readiness
echo "========== NODE CHECK =========="

if ! NODES_JSON=$(kubectl get nodes -o json 2>/dev/null); then
    fail "Unable to retrieve Kubernetes nodes"
else
    UNREADY_NODES=$(printf '%s' "$NODES_JSON" | jq -r '
        .items[]
        | select(
            ([.status.conditions[]?
              | select(.type == "Ready" and .status == "True")]
             | length) == 0
        )
        | .metadata.name
    ')

    NODE_COUNT=$(printf '%s' "$NODES_JSON" | jq '.items | length')

    if [[ "$NODE_COUNT" -eq 0 ]]; then
        fail "No Kubernetes nodes found"
    elif [[ -n "$UNREADY_NODES" ]]; then
        fail "Unready nodes detected:"
        printf '%s\n' "$UNREADY_NODES"
    else
        pass "All $NODE_COUNT Kubernetes nodes are Ready"
    fi
fi

# 2. Pod readiness
echo
echo "========== POD CHECK =========="

if ! PODS_JSON=$(kubectl get pods -A -o json 2>/dev/null); then
    fail "Unable to retrieve Kubernetes pods"
else
    UNHEALTHY_PODS=$(printf '%s' "$PODS_JSON" | jq -r '
        .items[]
        | select(.status.phase != "Succeeded")
        | select(
            .status.phase != "Running"
            or (
                (.status.containerStatuses // [] | length)
                != (.spec.containers // [] | length)
            )
            or any(
                .status.containerStatuses[]?;
                .ready != true
            )
            or any(
                .status.initContainerStatuses[]?;
                (
                    .state.waiting? != null
                )
                or (
                    .state.terminated? != null
                    and .state.terminated.exitCode != 0
                )
                or (
                    .state.running? != null
                    and .ready != true
                )
            )
            or (
                (.status.initContainerStatuses // [] | length)
                != (.spec.initContainers // [] | length)
            )
        )
        | "\(.metadata.namespace)/\(.metadata.name) - phase: \(.status.phase)"
    ')

    POD_COUNT=$(printf '%s' "$PODS_JSON" | jq '.items | length')

    if [[ "$POD_COUNT" -eq 0 ]]; then
        fail "No Kubernetes pods found"
    elif [[ -n "$UNHEALTHY_PODS" ]]; then
        fail "Unhealthy pods detected:"
        printf '%s\n' "$UNHEALTHY_PODS"
    else
        pass "All $POD_COUNT pods are healthy"
    fi
fi

# 3. Deployment availability
echo
echo "========== DEPLOYMENT CHECK =========="

if ! DEPLOYMENTS=$(kubectl get deployments -A -o json 2>/dev/null); then
    fail "Unable to retrieve deployments"
else
    UNAVAILABLE=$(printf '%s' "$DEPLOYMENTS" | jq -r '
        .items[]
        | select(
            (.status.availableReplicas // 0)
            < (.spec.replicas // 1)
        )
        | "\(.metadata.namespace)/\(.metadata.name): desired=\(.spec.replicas // 1), available=\(.status.availableReplicas // 0)"
    ')

    DEPLOYMENT_COUNT=$(printf '%s' "$DEPLOYMENTS" | jq '.items | length')

    if [[ "$DEPLOYMENT_COUNT" -eq 0 ]]; then
        fail "No deployments found"
    elif [[ -n "$UNAVAILABLE" ]]; then
        fail "Deployments with unavailable replicas:"
        printf '%s\n' "$UNAVAILABLE"
    else
        pass "All $DEPLOYMENT_COUNT deployments have available replicas"
    fi
fi


# 4. Argo CD application health
echo
echo "========== ARGO CD CHECK =========="

CHECK_ARGOCD="${CHECK_ARGOCD:-true}"

case "$CHECK_ARGOCD" in
    true)
        if ! APPLICATIONS=$(kubectl get applications.argoproj.io -A -o json 2>/dev/null); then
            fail "Unable to retrieve Argo CD applications"
        else
            UNHEALTHY_APPS=$(printf '%s' "$APPLICATIONS" | jq -r '
                .items[]
                | select(
                    .status.sync.status != "Synced"
                    or .status.health.status != "Healthy"
                )
                | "\(.metadata.namespace)/\(.metadata.name): sync=\(.status.sync.status // "Unknown"), health=\(.status.health.status // "Unknown")"
            ')

            APP_COUNT=$(printf '%s' "$APPLICATIONS" | jq '.items | length')

            if [[ "$APP_COUNT" -eq 0 ]]; then
                fail "No Argo CD applications found"
            elif [[ -n "$UNHEALTHY_APPS" ]]; then
                fail "Unhealthy Argo CD applications:"
                printf '%s\n' "$UNHEALTHY_APPS"
            else
                pass "All $APP_COUNT Argo CD applications are Synced and Healthy"
            fi
        fi
        ;;
    false)
        echo "[SKIP] Argo CD check disabled by configuration"
        ;;
    *)
        fail "Invalid CHECK_ARGOCD value: $CHECK_ARGOCD (use true or false)"
        ;;
esac


# 5. Final summary
echo
echo "======================================"
echo "               SUMMARY"
echo "======================================"

echo "Passed: $PASS_COUNT"
echo "Failed: $FAIL_COUNT"

if [[ "$FAIL_COUNT" -eq 0 ]]; then
    echo "Overall Status: HEALTHY"
    exit 0
else
    echo "Overall Status: UNHEALTHY"
    exit 1
fi
