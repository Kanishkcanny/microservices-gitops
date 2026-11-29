# Day 13: GitOps Image Versioning, Deployment and API Testing Verification

## Objective

Deploy microservices using immutable Docker image tags based on Git commit SHA, verify deployment through Argo CD, and test the application APIs and service-to-service communication.

## Environment

- Kubernetes: Kind
- GitOps: Argo CD
- Configuration Management: Kustomize
- Container Registry: Docker Hub
- Namespace: microservices
- Environment: Development
- Application Framework: FastAPI
- API Documentation: Swagger UI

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

## Deployment Validation

1. Validated rendered manifests using `kubectl kustomize`.
2. Checked configuration differences using `kubectl diff -k`.
3. Confirmed Argo CD synchronized with the latest Git revision.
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

## API Integration Testing

Tested both microservices using their FastAPI Swagger UI interfaces.

### Order Service

| Endpoint | Test Input | HTTP Status | Result |
|---|---|---:|---|
| `GET /orders` | All orders | 200 | Passed |
| `GET /orders/{order_id}` | Order ID: 101 | 200 | Passed |
| `GET /orders/{order_id}/details` | Order ID: 101 | 200 | Passed |
| `GET /orders/{order_id}/details` | Order ID: 999 | 404 | Passed |

### User Service

| Endpoint | Test Input | HTTP Status | Result |
|---|---|---:|---|
| `GET /users` | All users | 200 | Passed |
| `GET /users/{user_id}` | User ID: 1 | 200 | Passed |
| `GET /users/{user_id}` | User ID: 999 | 404 | Passed |

### Health Check Verification

| Service | Endpoint | HTTP Status | Result |
|---|---|---:|---|
| User Service | `/health` | 200 | Passed |
| Order Service | `/health` | 200 | Passed |

## Service-to-Service Communication

Verified communication between Order Service and User Service.

Request:

`GET /orders/101/details`

Verified response:

- Order ID: 101
- User ID: 1
- Product: Laptop
- Amount: 55000
- User Name: Kanishka
- User Email: kanishka@example.com

Order Service successfully retrieved the associated user information from User Service through the internal Kubernetes service URL:

`http://user-service:8001`

## Error Handling

Verified API behaviour for invalid resource IDs.

- Invalid order ID (`999`) returned HTTP 404.
- Invalid user ID (`999`) returned HTTP 404.
- Order Service response: `Order not found`.
- User Service response: `User not found`.

## API Testing Summary

- Total checks performed: 9
- Successful checks: 9
- Unexpected failures: 0
- Expected HTTP responses: 200 and 404
- Service-to-service communication: Successful

## Key Learnings

- Immutable Docker image tagging using Git commit SHA.
- Git-based deployment version tracking.
- Kustomize image transformations.
- Argo CD synchronization and reconciliation.
- Kubernetes rollout verification.
- FastAPI Swagger UI testing.
- REST API endpoint validation.
- HTTP status codes and error handling.
- Kubernetes internal DNS and service discovery.
- Microservice-to-microservice communication.

## Outcome

Successfully deployed both microservices using commit-specific Docker image tags through the GitOps workflow.

Argo CD synchronized the updated Git configuration, and Kubernetes completed both rollouts successfully.

All four application pods are running with zero restarts.

Both microservices passed the nine API and health checks performed during verification, including successful service-to-service communication and expected 404 responses for invalid IDs.

Production remained unchanged during this development deployment.
