

# Microservices GitOps Project

A hands-on DevOps project demonstrating a Python-based microservices architecture deployed on Kubernetes using Docker, Kustomize, Kind and Argo CD.

The project contains two independent FastAPI services that communicate over HTTP. It implements containerization, Kubernetes orchestration, environment-specific configuration, GitOps deployment, automated CI workflows and Kubernetes health-check automation.

**Project:** Microservices GitOps
**Author:** Kanishka Bhardwaj
**Repository:** [github.com/Kanishkcanny/microservices-gitops](https://github.com/Kanishkcanny/microservices-gitops)
**Deployment environment:** Local Kubernetes cluster using Kind

---

## 1. Project Overview

This project demonstrates how to build, containerize, deploy and manage a microservices application using modern DevOps practices.

It contains two services:

- **User Service:** Manages user information and exposes REST API endpoints.
- **Order Service:** Manages order information and communicates with the User Service to retrieve associated user details.

The application is deployed to Kubernetes with separate Development and Production environments.

Argo CD continuously monitors the Git repository and synchronizes Kubernetes resources with the desired configuration.

## 2. Architecture

### Application architecture

```mermaid
flowchart TD
    A[Client / API Request]
    A --> B[Order Service :8002]
    A --> C[User Service :8001]
    B -->|HTTP Request| C
    C --> D[User Data]
    B --> E[Order Data]
```

### GitOps deployment architecture

```mermaid
flowchart TD
    A[Developer]
    B[GitHub Repository]
    C[Argo CD]
    D[Kind Kubernetes Cluster]
    E[Development Environment]
    F[Production Environment]
    G[Order Service]
    H[User Service]

    A -->|Git Push| B
    B -->|Repository Monitoring| C
    C -->|Automated Sync| D
    D --> E
    D --> F
    E --> G
    E --> H
    F --> G
    F --> H
```

### GitOps workflow

1. Kubernetes configuration is maintained in GitHub.
2. Kustomize manages the shared base configuration.
3. Development and Production overlays define environment-specific settings.
4. Argo CD monitors the repository.
5. Argo CD automatically synchronizes Kubernetes resources.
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
| Bash | Kubernetes health-check automation |
| jq | JSON processing |
| Git | Version control |
| GitHub | Source code and configuration repository |
| GitHub Actions | CI automation |
| Linux / Debian | Development environment |

## 4. Project Structure

```text
microservices-gitops/
│
├── services/
│   ├── user-service/
│   │   ├── main.py
│   │   ├── requirements.txt
│   │   └── Dockerfile
│   │
│   └── order-service/
│       ├── main.py
│       ├── requirements.txt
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
│       ├── prod/
│       │   └── kustomization.yaml
│       │
│       └── ci/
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
├── docs/
│   ├── daily-progress/
│   ├── troubleshooting/
│   ├── architecture/
│   └── screenshots/
│
├── .github/
│   └── workflows/
│       ├── ci.yml
│       └── kubernetes-health-check.yml
│
├── CHANGELOG.md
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
| GET | `/orders/{order_id}/details` | Retrieve an order with associated user details |
| GET | `/docs` | Interactive API documentation |

The Order Service communicates with the User Service over HTTP.

## 6. Run the Application with Docker Compose

### Prerequisites

- Linux / Debian / Ubuntu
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

Test the User Service:

```bash
curl http://localhost:8001/health
curl http://localhost:8001/users
```

Test the Order Service:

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

## 8. Kubernetes Deployment

The application is deployed to a local Kind Kubernetes cluster.

The Kubernetes configuration uses:

- Deployments for both services.
- ClusterIP Services for internal communication.
- Readiness probes.
- Liveness probes.
- CPU and memory requests and limits.
- Kustomize for reusable configuration.

### Verify the cluster

```bash
kubectl get nodes
```

### Verify Development resources

```bash
kubectl get all -n microservices
```

### Verify Production resources

```bash
kubectl get all -n microservices-prod
```

### Check deployments

```bash
kubectl get deployments -n microservices
kubectl get deployments -n microservices-prod
```

### Check pods

```bash
kubectl get pods -o wide -n microservices
kubectl get pods -o wide -n microservices-prod
```

## 9. GitHub Actions CI/CD Pipelines

GitHub Actions is used to automate application validation, container builds and Kubernetes health-check testing.

Two independent workflows are configured.

### 9.1 Microservices CI Pipeline

**Workflow:** `.github/workflows/ci.yml`

**Triggers:**
- Push to `main`.
- Pull requests targeting `main`.

**Pipeline stages:**

1. Checkout repository.
2. Set up Python.
3. Install application dependencies.
4. Run automated unit tests.
5. Validate Python compilation.
6. Validate Docker Compose configuration.
7. Build User Service Docker image.
8. Build Order Service Docker image.
9. Start services and perform health checks.
10. Run integration tests.
11. Stop Docker Compose services.
12. Authenticate with Docker Hub and publish images for successful pushes to `main`.
13. Update Development Kubernetes image tags with the Git commit SHA and commit the GitOps change.

**Required GitHub Actions secrets:**

| Secret | Purpose |
|---|---|
| `DOCKERHUB_USERNAME` | Docker Hub authentication |
| `DOCKERHUB_TOKEN` | Docker Hub access token |

Never store credentials directly in workflow files.

### 9.2 Kubernetes Health Check Workflow

**Workflow:** `.github/workflows/kubernetes-health-check.yml`

**Triggers:**
- Push to `main`.
- Pull requests targeting `main`.
- Manual execution using `workflow_dispatch`.

The workflow creates a temporary Kind cluster and validates the application deployment.

**Pipeline stages:**

1. Checkout repository.
2. Install jq.
3. Configure Docker Buildx.
4. Create a temporary Kind cluster named `ci-health-check`.
5. Build the User Service image.
6. Build the Order Service image.
7. Load both locally built images into Kind.
8. Deploy the CI Kustomize overlay.
9. Wait for both Kubernetes deployments to become available.
10. Validate Kubernetes nodes, pods and deployments.
11. Execute the Kubernetes health-check script.
12. Collect Kubernetes diagnostics if the workflow fails.
13. Delete the temporary Kind cluster.

### CI-specific Kustomize overlay

**Location:** `kubernetes/overlays/ci/`

The CI overlay:

- Uses the shared Kubernetes base.
- Configures one replica for each service.
- Uses locally built Docker images.
- Sets `imagePullPolicy: IfNotPresent`.
- Keeps CI deployment configuration separate from Development and Production.

The workflow sets:

```yaml
CHECK_ARGOCD: "false"
```

This is because the temporary CI cluster does not install Argo CD. The script skips the Argo CD check while validating the remaining Kubernetes resources.

### 9.3 Verified GitHub Actions Results

Both workflows completed successfully on GitHub Actions.

| Workflow | Result |
|---|---|
| Microservices CI | PASS |
| Kubernetes Health Check | PASS |

**Recorded successful executions:**

| Workflow | Execution time |
|---|---:|
| Microservices CI | 1m 12s |
| Kubernetes Health Check | 1m 47s |

These results verify the successful executions recorded in GitHub Actions.

## 10. Kustomize Environment Configuration

Kustomize maintains a common Kubernetes base configuration and environment-specific overlays.

### Base configuration

The base contains shared Kubernetes resources:

- Namespace
- User Service
- Order Service
- Deployments
- Services

### Development environment

Path:

```text
kubernetes/overlays/dev/
```

Apply Development configuration:

```bash
kubectl apply -k kubernetes/overlays/dev
```

### Production environment

Path:

```text
kubernetes/overlays/prod/
```

Apply Production configuration:

```bash
kubectl apply -k kubernetes/overlays/prod
```

### CI environment

Path:

```text
kubernetes/overlays/ci/
```

Render CI manifests:

```bash
kubectl kustomize kubernetes/overlays/ci
```

### Validate rendered manifests

Development:

```bash
kubectl kustomize kubernetes/overlays/dev
```

Production:

```bash
kubectl kustomize kubernetes/overlays/prod
```

### Environment configuration

| Configuration | Development | Production |
|---|---|---|
| Namespace | microservices | microservices-prod |
| Order Service replicas | 2 | 1 |
| User Service replicas | 2 | 1 |
| Configuration | Dev overlay | Prod overlay |

## 11. Argo CD GitOps Deployment

Argo CD is used to implement GitOps continuous delivery.

Two Argo CD Applications are configured:

- `microservices-dev`
- `microservices-prod`

Both applications use the GitHub repository as their source of truth.

### Argo CD configuration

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

### Verify Argo CD applications

```bash
kubectl get applications -n argocd
```

Expected status:

```text
NAME                SYNC STATUS   HEALTH STATUS
microservices-dev   Synced        Healthy
microservices-prod  Synced        Healthy
```

### Inspect an application

```bash
kubectl describe application microservices-dev -n argocd
kubectl describe application microservices-prod -n argocd
```

### Important GitOps settings

The applications use automated synchronization with:

- Automated sync.
- Prune enabled.
- Self-heal enabled.
- Namespace creation enabled.

This allows Argo CD to reconcile the cluster with the desired configuration stored in Git.

## 12. Service-to-Service Communication Testing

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

## 13. Argo CD Self-Healing Verification

Self-healing was tested in the Production environment.

### Test scenario

1. Checked the Production Order Service replica count.
2. Manually scaled the deployment from one replica to zero.
3. Argo CD detected the configuration drift.
4. Argo CD restored the replica count to the desired value of one.
5. Verified the deployment returned to a healthy state.

### Test commands

```bash
kubectl get deployment order-service -n microservices-prod
```

Manually scale the deployment:

```bash
kubectl scale deployment order-service \
  --replicas=0 -n microservices-prod
```

Check the deployment:

```bash
kubectl get deployment order-service -n microservices-prod
```

Verify Argo CD:

```bash
kubectl get applications -n argocd
```

Verify the final replica count:

```bash
kubectl get deployment order-service -n microservices-prod
```

**Verified outcome:** Argo CD restored the manually changed replica count to one and the application returned to `Synced / Healthy`.

## 14. Testing and Validation

The following scenarios have been verified in the local Kind cluster and GitHub Actions.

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
| Microservices CI workflow | Verified |
| Kubernetes Health Check workflow | Verified |
| CI Kustomize manifest rendering | Verified |
| Temporary Kind deployment validation | Verified |

These results refer to the local Kind environment and successful GitHub Actions executions, not a cloud-hosted production environment.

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

The script validates dependencies and performs four main health-check categories.

**1. Dependency Validation**

- Checks whether `kubectl` is available.
- Checks whether `jq` is available.
- Validates the required command dependencies before running health checks.

**2. Kubernetes Node Readiness**

- Checks all Kubernetes nodes.
- Verifies that every node is in the `Ready` state.
- Reports failure if any node is not ready.

**3. Pod Readiness**

- Checks pods across all namespaces.
- Validates pod phase.
- Checks regular container readiness.
- Detects init containers that are waiting or have failed.
- Excludes successfully completed pods from readiness failures.

Pod information is retrieved in JSON format and evaluated using `jq`.

**4. Deployment Availability**

- Checks deployments across all namespaces.
- Compares desired replicas with available replicas.
- Reports failure if deployments do not have their desired replicas available.

**5. Argo CD Application Health**

- Checks all Argo CD applications.
- Validates synchronization status.
- Verifies application health status.
- Reports failure if an application is not `Synced` or `Healthy`.

### Configurable Argo CD Check

The script supports the `CHECK_ARGOCD` environment variable.

Enable the Argo CD check:

```bash
./scripts/k8s-health-check.sh
```

Skip the Argo CD check:

```bash
CHECK_ARGOCD=false ./scripts/k8s-health-check.sh
```

This configuration is used in the temporary CI cluster because Argo CD is not installed there.

### Health Summary and Exit Codes

At the end of execution, the script displays:

- Total passed checks.
- Total failed checks.
- Overall cluster health.
- Process exit code.

| Exit Code | Meaning |
|---|---|
| `0` | All enabled health checks passed |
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

### Verified Local Test Results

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
| Total Checks Passed | 5 |
| Total Checks Failed | 0 |
| Overall Cluster Status | HEALTHY |
| Exit Code | 0 |

The summary includes dependency validation as well as the four main health-check categories.

### CI Execution

The health-check script also runs inside the Kubernetes Health Check GitHub Actions workflow.

In CI:

- A temporary Kind cluster is created.
- Both microservices are built and deployed.
- Kubernetes workloads are validated.
- The health-check script runs with Argo CD disabled.
- Diagnostics are collected if a failure occurs.
- The temporary cluster is deleted after execution.

### Key Learnings

- Automating Kubernetes health checks using Bash.
- Retrieving and validating Kubernetes resource information.
- Parsing Kubernetes JSON output using `jq`.
- Understanding pod phases, container readiness and init container states.
- Comparing desired and available deployment replicas.
- Validating Argo CD synchronization and application health.
- Using environment variables to configure script behavior.
- Using exit codes to communicate script execution results.
- Integrating operational scripts into GitHub Actions.

### Outcome

Successfully developed and tested a reusable Kubernetes health-check automation script.

The script provides read-only cluster health information and is integrated into a dedicated GitHub Actions workflow.

## 16. Troubleshooting and Documentation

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
- Kubernetes health-check automation.
- CI workflow validation.

## 17. Current Implementation Status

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
- [x] CI Kustomize overlay
- [x] Kind local Kubernetes cluster
- [x] Argo CD installation and configuration
- [x] GitHub repository integration
- [x] Automated synchronization
- [x] Automated pruning and self-healing
- [x] Development and Production deployment validation
- [x] Production self-healing test
- [x] Microservices CI GitHub Actions workflow
- [x] Kubernetes Health Check GitHub Actions workflow
- [x] Kubernetes health-check automation script
- [x] CI deployment validation using Kind
- [x] Automated failure diagnostics in CI
- [x] Technical documentation

### Planned

- [ ] Helm chart implementation
- [ ] Prometheus monitoring
- [ ] Grafana dashboards
- [ ] Advanced observability and alerting
- [ ] Cloud deployment on AWS
- [ ] Production-grade security and secrets management
- [ ] Automated failure scenario testing

## 18. Future Roadmap

The next development stages will focus on:

1. Packaging Kubernetes deployments with Helm.
2. Integrating Prometheus and Grafana.
3. Implementing observability and alerting.
4. Deploying the application to AWS.
5. Improving security and secrets management.
6. Extending Kubernetes health checks and CI/CD validation.
7. Implementing automated failure testing.

## 19. Learning Objectives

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

Cloud deployment, monitoring and additional infrastructure enhancements remain planned.

## Author

**Kanishka Bhardwaj**

DevOps Engineer | AWS | Kubernetes | Terraform | Docker | CI/CD

- GitHub: [Kanishkcanny](https://github.com/Kanishkcanny)
- LinkedIn: [Kanishka Bhardwaj](https://www.linkedin.com/in/kanishka-bhardwaj-a88a09193/)
