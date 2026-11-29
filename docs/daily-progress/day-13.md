
# Day 13: GitOps Image Versioning and Deployment Verification

## Objective

Deploy microservices using immutable Docker image tags based on Git commit SHA and verify deployment through Argo CD.

## Environment

- Kubernetes: Kind
- GitOps: Argo CD
- Configuration Management: Kustomize
- Container Registry: Docker Hub
- Namespace: microservices
- Environment: Development

## Implementation

Updated the development Kustomize overlay to replace the `latest` image tags with commit-specific SHA tags.

Both services use the following image version:

`97a04aecb6ab50ce0342bc474f523c3da777bc88`

- Order Service
- User Service

## Git Configuration

- Commit: `c4ca8cf`
- Commit message: `deploy: pin dev images to commit SHA`
- Branch: main
- Changes pushed to GitHub successfully.

## Validation

1. Validated rendered manifests using `kubectl kustomize`.
2. Checked configuration differences using `kubectl diff`.
3. Confirmed Argo CD synchronized the latest Git revision.
4. Verified both live Deployments use SHA-tagged images.
5. Checked Kubernetes rollout status for both services.
6. Verified application pods.

## Deployment Results

| Service | Desired Replicas | Ready Replicas |
|---|---:|---:|
| Order Service | 2 | 2 |
| User Service | 2 | 2 |

## Pod Verification

- Total application pods: 4
- Running pods: 4
- Failed pods: 0
- Restarts: 0

## Argo CD Status

- Development: Synced / Healthy
- Production: Synced / Healthy
- Production configuration was not modified.

## Key Learnings

- Immutable Docker image tagging.
- Git-based deployment version tracking.
- Kustomize image transformations.
- Argo CD synchronization and reconciliation.
- Kubernetes rollout verification.
- Deployment troubleshooting.

## Outcome

Successfully deployed both microservices using commit-specific Docker image tags through the GitOps workflow.

Argo CD synchronized the updated Git configuration, and Kubernetes completed both rollouts successfully.

All four application pods are running with zero restarts.

Production remained unchanged during this development deployment.
