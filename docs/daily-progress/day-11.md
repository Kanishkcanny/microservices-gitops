# Day 11: Kubernetes Kustomize and GitOps Validation

## Objective

Validate Kubernetes manifests, environment-specific configurations, container images, and deployment rollout status for development and production environments.

## Environment

- Kubernetes: Kind
- Kubernetes Version: v1.37.0
- GitOps: Argo CD
- Configuration Management: Kustomize
- Container Runtime: Docker

## 1. Cluster Health

Command:

```bash
kubectl get nodes
```

Result:

- Kind control-plane node: Ready.

## 2. Argo CD Application Health

Command:

```bash
kubectl get applications -n argocd
```

Result:

| Application | Sync Status | Health Status |
|---|---|---|
| microservices-dev | Synced | Healthy |
| microservices-prod | Synced | Healthy |

## 3. Kustomize Configuration Validation

Commands:

```bash
kubectl kustomize kubernetes/overlays/dev
kubectl kustomize kubernetes/overlays/prod
```

Results:

Development:
- Namespace: microservices
- Order Service replicas: 2
- User Service replicas: 2

Production:
- Namespace: microservices-prod
- Order Service replicas: 1
- User Service replicas: 1

Both overlays rendered successfully.

## 4. Container Image Validation

Verified the images configured in the live deployments.

| Service | Container Image |
|---|---|
| Order Service | kanishkcanny/order-service:latest |
| User Service | kanishkcanny/user-service:latest |

Both development and production use the expected image names and tags.

## 5. Deployment Rollout Validation

Commands:

```bash
kubectl rollout status deployment/order-service -n microservices
kubectl rollout status deployment/user-service -n microservices

kubectl rollout status deployment/order-service -n microservices-prod
kubectl rollout status deployment/user-service -n microservices-prod
```

Result:

All four deployments successfully rolled out.

## Outcome

Successfully validated the Kubernetes deployment configuration across development and production environments.

Verified:
- Kubernetes node readiness.
- Argo CD synchronization and application health.
- Kustomize overlay rendering.
- Environment-specific namespaces and replica counts.
- Container image configuration.
- Deployment rollout status.

No configuration changes were required during this validation.

## Learning

Kustomize provides environment-specific Kubernetes configurations using reusable base manifests and overlays.

Argo CD continuously reconciles the cluster state with the desired configuration stored in Git.
