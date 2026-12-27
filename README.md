# Microservices GitOps Project

A hands-on DevOps project demonstrating a Python-based microservices architecture deployed on Kubernetes using Docker, Kustomize, Kind and Argo CD.

The project contains two independent FastAPI services that communicate over HTTP. It implements containerization, Kubernetes orchestration, environment-specific configuration, automated CI testing, GitOps-based deployment and Kubernetes health-check automation.

**Project:** Microservices GitOps
**Author:** Kanishka Bhardwaj
**Repository:** [github.com/Kanishkcanny/microservices-gitops](https://github.com/Kanishkcanny/microservices-gitops)
**Deployment Environment:** Local Kubernetes cluster using Kind

---

## 1. Project Overview

This project demonstrates how to build, containerize, deploy and manage a microservices application using modern DevOps practices.

It contains two independent services:

- **User Service:** Manages user information and exposes REST API endpoints.
- **Order Service:** Manages order information and communicates with the User Service to retrieve associated user details.

The application is deployed to Kubernetes with separate Development and Production environments.

Argo CD continuously monitors the Git repository and synchronizes Kubernetes resources with the desired configuration.

The project also includes:

- Docker-based application containerization.
- Docker Compose for local integration testing.
- GitHub Actions CI pipeline.
- Kubernetes deployments using Kustomize.
- Argo CD GitOps automation.
- Automated Kubernetes health checks using Bash and jq.

## 2. Architecture

### Application Architecture

```mermaid
flowchart TD
    A[Client / API Request]
    A --> B[Order Service :8002]
    A --> C[User Service :8001]
    B -->|HTTP Request| C
    C --> D[User Data]
    B --> E[Order Data]
```

### CI/CD and GitOps Architecture

```mermaid
flowchart TD
    A[Developer]
    B[GitHub Repository]
    C[GitHub Actions CI]
    D[Docker Compose Integration Tests]
    E[Docker Hub]
    F[Argo CD]
    G[Kind Kubernetes Cluster]
    H[Development Namespace]
    I[Production Namespace]

    A -->|Git Push| B
    B --> C
    C --> D
    D -->|Successful Tests| E
    E --> F
    B -->|GitOps Configuration| F
    F --> G
    G --> H
    G --> I
```

### GitOps Workflow

1. Kubernetes configuration is maintained in GitHub.
2. Kustomize manages shared base configuration.
3. Development and Production overlays define environment-specific settings.
4. Argo CD monitors the Git repository.
5. Argo CD synchronizes Kubernetes resources.
6. Self-healing restores resources when manual changes create configuration drift.

## 3. Technology Stack

| Technology | Purpose |
|---|---|
| Python | Application development |
| FastAPI | REST API framework |
| Uvicorn | ASGI application server |
| HTTPX | Service-to-service communication |
| Pydantic | Data validation |
| Docker | Application containerization |
| Docker Compose | Local multi-container orchestration |
| Kubernetes | Container orchestration |
| Kind | Local Kubernetes cluster |
| Kustomize | Kubernetes configuration management |
| Argo CD | GitOps continuous delivery |
| GitHub Actions | CI automation |
| Docker Hub | Container image registry |
| Bash | Operational automation |
| jq | JSON processing |
| Git | Version control |
| GitHub | Source code and configuration repository |
| Linux / WSL2 | Development environment |

## 4. Project Structure

```text
microservices-gitops/
│
├── services/
│   ├── user-service/
│   │   ├── main.py
│   │   └── Dockerfile
│   │
│   └── order-service/
│       ├── main.py
│       └── Dockerfile
│
├── docker/
│
├── kubernetes/
│   ├── base/
│   │   ├── kustomization.yaml
│   │   ├── namespace.yaml
│   │   ├── user-service.yaml
│   │   └── order-service.yaml
│   │
│   └── overlays/
│       ├── dev/
│       │   └── kustomization.yaml
│       │
│       └── prod/
│           └── kustomization.yaml
│
├── gitops/
│   └── argocd/
│       ├── microservices-dev.yaml
│       └── microservices-prod.yaml
│
├── scripts/
│   └── k8s-health-check.sh
│
├── tests/
│
├── .github/
│   └── workflows/
│       └── ci.yml
│
├── docs/
│   ├── daily-progress/
│   ├── troubleshooting/
│   ├── architecture/
│   └── screenshots/
│
├── docker-compose.yml
├── requirements.txt
├── .gitignore
└── README.md
```

## 5. Application Services

### User Service

**Port:** 8001

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/health` | Health check |
| GET | `/users` | List users |
| GET | `/docs` | Interactive API documentation |

### Order Service

**Port:** 8002

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/health` | Health check |
| GET | `/orders` | List orders |
| GET | `/orders/{order_id}` | Retrieve an order |
| GET | `/orders/{order_id}/details` | Retrieve order with associated user details |
| GET | `/docs` | Interactive API documentation |

The Order Service communicates with the User Service over HTTP.

## 6. Run the Application with Docker Compose

### Prerequisites

- Ubuntu / Linux
- Docker
- Docker Compose
- Git

Clone the repository:

```bash
git clone https://github.com/Kanishkcanny/microservices-gitops.git

cd microservices-gitops
```

Build and start the services:

```bash
docker compose up -d --build
```

Check containers:

```bash
docker compose ps
```

View logs:

```bash
docker compose logs -f
```

Stop the application:

```bash
docker compose down
```

## 7. Test Application Endpoints

### User Service

```bash
curl http://localhost:8001/health

curl http://localhost:8001/users
```

### Order Service

```bash
curl http://localhost:8002/health

curl http://localhost:8002/orders

curl http://localhost:8002/orders/101/details
```

Expected User Service health response:

```json
{
  "status": "healthy",
  "service": "user-service"
}
```

Expected Order Service health response:

```json
{
  "status": "healthy",
  "service": "order-service"
}
```

The order details endpoint should return order information together with its associated user information.

## 8. Docker-Based Integration Testing

Docker Compose is used to start both microservices in a shared environment for integration testing.

The testing process includes:

1. Building both service images.
2. Starting both services.
3. Waiting for services to become healthy.
4. Running integration tests.
5. Stopping containers and cleaning temporary resources.

The integration tests validate communication between the Order Service and User Service.

## 9. GitHub Actions CI Pipeline

GitHub Actions automates application validation and Docker image publishing.

### Pipeline Workflow

The CI workflow is maintained at:

```text
.github/workflows/ci.yml
```

The pipeline performs the following stages:

1. Checks out the GitHub repository.
2. Sets up Python 3.12.
3. Installs application dependencies.
4. Runs unit tests for both services.
5. Validates Python syntax.
6. Validates Docker Compose configuration.
7. Builds Docker images for both services.
8. Starts both microservices using Docker Compose.
9. Waits for services to become healthy.
10. Runs integration tests.
11. Stops containers and removes temporary volumes.
12. Authenticates with Docker Hub.
13. Tags and pushes Docker images when changes are pushed to the `main` branch.

### Automated Testing

Unit tests:

```bash
python -m pytest -v tests/test_order_service.py tests/test_user_service.py
```

Docker Compose validation:

```bash
docker compose config
```

Run integration tests locally:

```bash
docker compose up -d --build

python -m pytest -v

docker compose down
```

### CI Pipeline Benefits

- Automated application testing.
- Early detection of code and configuration errors.
- Docker image build validation.
- Automated integration testing.
- Consistent image publishing workflow.

## 10. Kubernetes Deployment

The application is deployed to a local Kind Kubernetes cluster.

The Kubernetes configuration uses:

- Deployments for both services.
- ClusterIP Services for internal communication.
- Readiness probes.
- Liveness probes.
- CPU and memory requests and limits.
- Kustomize for reusable configuration.

### Verify the Cluster

```bash
kubectl get nodes
```

### Verify Development Resources

```bash
kubectl get all -n microservices
```

### Verify Production Resources

```bash
kubectl get all -n microservices-prod
```

### Check Deployments

```bash
kubectl get deployments -n microservices

kubectl get deployments -n microservices-prod
```

### Check Pods

```bash
kubectl get pods -o wide -n microservices

kubectl get pods -o wide -n microservices-prod
```

## 11. Kustomize Environment Configuration

Kustomize maintains a common Kubernetes base configuration and environment-specific overlays.

### Base Configuration

The base contains shared Kubernetes resources:

- Namespace
- User Service
- Order Service
- Deployments
- Services

### Development Environment

Path:

```text
kubernetes/overlays/dev/
```

Apply Development configuration:

```bash
kubectl apply -k kubernetes/overlays/dev
```

### Production Environment

Path:

```text
kubernetes/overlays/prod/
```

Apply Production configuration:

```bash
kubectl apply -k kubernetes/overlays/prod
```

### Validate Rendered Manifests

Development:

```bash
kubectl kustomize kubernetes/overlays/dev
```

Production:

```bash
kubectl kustomize kubernetes/overlays/prod
```

### Environment Configuration

| Configuration | Development | Production |
|---|---|---|
| Namespace | microservices | microservices-prod |
| Order Service replicas | 2 | 1 |
| User Service replicas | 2 | 1 |
| Configuration | Dev overlay | Prod overlay |

## 12. Argo CD GitOps Deployment

Argo CD implements GitOps continuous delivery.

Two Argo CD Applications are configured:

- `microservices-dev`
- `microservices-prod`

Both applications use the GitHub repository as their source of truth.

### Argo CD Configuration

Repository:

```text
https://github.com/Kanishkcanny/microservices-gitops.git
```

Development path:

```text
kubernetes/overlays/dev
```

Production path:

```text
kubernetes/overlays/prod
```

### Verify Argo CD Applications

```bash
kubectl get applications -n argocd
```

Expected status:

```text
NAME                SYNC STATUS   HEALTH STATUS
microservices-dev   Synced        Healthy
microservices-prod  Synced        Healthy
```

### Inspect an Application

```bash
kubectl describe application microservices-dev -n argocd
```

```bash
kubectl describe application microservices-prod -n argocd
```

### Important GitOps Settings

The applications use:

- Automated sync.
- Prune enabled.
- Self-heal enabled.
- Namespace creation enabled.

These settings allow Argo CD to reconcile the cluster with the desired configuration stored in Git.

## 13. Service-to-Service Communication Testing

The Order Service communicates with the User Service using Kubernetes service discovery.

Test communication from the Order Service pod in Development:

```bash
kubectl exec -n microservices deployment/order-service -- \
python -c "import urllib.request; print(urllib.request.urlopen('http://user-service:8001/health').read().decode())"
```

Test communication in Production:

```bash
kubectl exec -n microservices-prod deployment/order-service -- \
python -c "import urllib.request; print(urllib.request.urlopen('http://user-service:8001/health').read().decode())"
```

Expected response:

```json
{"status":"healthy","service":"user-service"}
```

## 14. Testing and Validation

The following scenarios have been verified in the local Kind cluster:

| Test | Result |
|---|---|
| Development deployment | Verified |
| Production deployment | Verified |
| Development Argo CD sync | Verified |
| Production Argo CD sync | Verified |
| Kubernetes pod readiness | Verified |
| Service-to-service communication | Verified |
| Application health endpoints | Verified |
| Automated synchronization | Verified |
| Argo CD self-healing | Verified |
| Production replica restoration | Verified |
| Docker-based integration testing | Verified |
| GitHub Actions CI integration | Implemented |

These results refer to the local Kind environment, not a cloud-hosted production environment.

## 15. Kubernetes Health Check Automation

A reusable Bash automation script was developed to monitor the health of the Kind Kubernetes cluster, application workloads, deployments and Argo CD applications.

**Script location:** `scripts/k8s-health-check.sh`

### Objective

Automate routine Kubernetes health checks and provide a clear summary of cluster health without manually executing multiple `kubectl` commands.

### Environment

| Component | Version / Details |
|---|---|
| Operating System | Debian GNU/Linux 13 (WSL2) |
| Container Runtime | containerd |
| Kubernetes | Kind |
| Kubernetes Version | v1.37.0 |
| GitOps | Argo CD |
| Scripting Language | Bash |
| JSON Processor | jq 1.7 |
| Version Control | Git and GitHub |

### Implemented Health Checks

The script performs four independent health checks.

**1. Kubernetes Node Readiness**

- Checks all Kubernetes nodes.
- Verifies that every node is in the `Ready` state.
- Reports failure if any node is not ready.

**2. Pod Readiness**

- Checks pods across all namespaces.
- Validates pod phase.
- Checks regular container readiness.
- Detects init containers that are waiting or have failed.
- Excludes successfully completed pods from readiness failures.

Pod information is retrieved in JSON format and evaluated using `jq`.

**3. Deployment Availability**

- Checks deployments across all namespaces.
- Compares desired replicas with available replicas.
- Reports failure if deployments do not have their desired replicas available.

**4. Argo CD Application Health**

- Checks all Argo CD applications.
- Validates synchronization status.
- Verifies application health status.
- Reports failure if an application is not `Synced` or `Healthy`.

### Health Summary and Exit Codes

At the end of execution, the script displays:

- Total passed checks.
- Total failed checks.
- Overall cluster health.
- Process exit code.

| Exit Code | Meaning |
|---|---|
| `0` | All health checks passed |
| `1` | One or more health checks failed |

### Dependencies

The script requires `kubectl`, `jq` and access to the target Kubernetes cluster.

Install jq on Ubuntu/Debian:

```bash
sudo apt update
sudo apt install -y jq
```

Verify the installation:

```bash
jq --version
command -v jq
```

### Script Validation

Validate Bash syntax:

```bash
bash -n scripts/k8s-health-check.sh
```

Execute the health-check script:

```bash
./scripts/k8s-health-check.sh
```

Check the exit code:

```bash
echo $?
```

### Verified Test Results

The script was executed against the local Kind Kubernetes cluster.

| Health Check | Result |
|---|---|
| Kubernetes node readiness | PASS |
| Pod readiness | PASS |
| Deployment availability | PASS |
| Argo CD application health | PASS |

**Execution Summary:**

| Metric | Result |
|---|---:|
| Total Checks Passed | 4 |
| Total Checks Failed | 0 |
| Overall Cluster Status | HEALTHY |
| Exit Code | 0 |

Bash syntax validation also completed successfully without errors.

### Key Learnings

- Automating Kubernetes health checks using Bash.
- Retrieving and validating Kubernetes resource information.
- Parsing Kubernetes JSON output using `jq`.
- Understanding pod phases, container readiness and init container states.
- Comparing desired and available deployment replicas.
- Validating Argo CD synchronization and application health.
- Using exit codes to communicate script execution results.
- Building reusable scripts for operational automation.

### Outcome

Successfully developed and tested a reusable Kubernetes health-check automation script.

The script provides read-only cluster health information and can be used as a foundation for operational monitoring and future CI/CD integration.

### Future Improvements

- Improve command dependency and error handling.
- Add configurable namespace filtering.
- Generate timestamped health-check reports.
- Integrate health checks into GitHub Actions.
- Add automated failure scenarios to validate the script's detection capabilities.

## 16. Argo CD Self-Healing Verification

Self-healing was tested in the Production environment.

### Test Scenario

1. Checked the Production Order Service replica count.
2. Manually scaled the deployment from one replica to zero.
3. Argo CD detected the configuration drift.
4. Argo CD restored the replica count to the desired value of one.
5. Verified the deployment returned to a healthy state.

### Test Commands

Check the deployment:

```bash
kubectl get deployment order-service -n microservices-prod
```

Manually scale the deployment:

```bash
kubectl scale deployment order-service \
--replicas=0 -n microservices-prod
```

Check the deployment again:

```bash
kubectl get deployment order-service -n microservices-prod
```

Verify Argo CD:

```bash
kubectl get applications -n argocd
```

**Verified outcome:** Argo CD restored the manually changed replica count to one and the application returned to `Synced / Healthy`.

## 17. Troubleshooting and Documentation

Project implementation notes and troubleshooting reports are maintained in:

```text
docs/
├── daily-progress/
├── troubleshooting/
├── architecture/
└── screenshots/
```

Topics documented include:

- Docker and WSL networking.
- Kubernetes deployment configuration.
- Kustomize overlays.
- Namespace configuration.
- Argo CD synchronization.
- Production deployment validation.
- Self-healing verification.
- Kubernetes pod restart investigation.
- Registry connectivity and image-pull troubleshooting.
- Kubernetes health-check automation.

## 18. Current Implementation Status

### Completed

- [x] User Service
- [x] Order Service
- [x] REST API endpoints
- [x] Health-check endpoints
- [x] HTTP service-to-service communication
- [x] Dockerfiles
- [x] Docker Compose configuration
- [x] Kubernetes Deployments and Services
- [x] Readiness and liveness probes
- [x] Kustomize base configuration
- [x] Development overlay
- [x] Production overlay
- [x] Kind local Kubernetes cluster
- [x] Argo CD installation and configuration
- [x] GitHub repository integration
- [x] Automated synchronization
- [x] Automated pruning and self-healing
- [x] Development and Production deployment validation
- [x] Production self-healing test
- [x] Docker-based application integration testing
- [x] GitHub Actions CI workflow
- [x] Kubernetes health-check automation
- [x] Bash and jq-based readiness validation
- [x] Technical documentation

### Planned

- [ ] Helm chart implementation
- [ ] Prometheus monitoring
- [ ] Grafana dashboards
- [ ] Cloud deployment
- [ ] Production-grade security and secrets management
- [ ] Kubernetes health-check integration with GitHub Actions
- [ ] Automated failure testing for health-check validation

## 19. Future Roadmap

The next development stages will focus on:

1. Packaging Kubernetes deployments with Helm.
2. Integrating Prometheus and Grafana.
3. Implementing observability and alerting.
4. Deploying the application to AWS.
5. Improving security and secrets management.
6. Integrating Kubernetes health checks into CI/CD.
7. Implementing automated failure testing.

## 20. Learning Objectives

This project provides practical experience with:

- Microservices architecture.
- REST API development using FastAPI.
- Docker containerization.
- Docker Compose networking.
- Automated application testing.
- GitHub Actions CI workflows.
- Kubernetes orchestration.
- Kubernetes Deployments and Services.
- Kustomize configuration management.
- Kind local Kubernetes clusters.
- Argo CD GitOps workflows.
- Automated synchronization and self-healing.
- Service discovery and internal networking.
- Bash automation for Kubernetes operations.
- JSON parsing with jq.
- Kubernetes health monitoring and validation.
- Exit-code-based automation.
- Deployment troubleshooting.
- Infrastructure and application documentation.

---

## Project Status

**Local Kubernetes GitOps implementation completed and verified using Kind and Argo CD.**

The application has separate Development and Production configurations, automated CI testing, GitOps synchronization, a verified self-healing workflow and reusable Kubernetes health-check automation.

Cloud deployment, monitoring and additional CI/CD automation remain planned.

## Author

**Kanishka Bhardwaj**

DevOps Engineer | AWS | Kubernetes | Terraform | Docker | CI/CD

- GitHub: [Kanishkcanny](https://github.com/Kanishkcanny)
- LinkedIn: [Kanishka Bhardwaj](https://www.linkedin.com/in/kanishka-bhardwaj-a88a09193/)
