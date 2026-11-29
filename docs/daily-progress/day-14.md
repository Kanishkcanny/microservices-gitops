# Day 14: Docker-Based CI Pipeline and Automated Integration Testing

## Objective

Enhance the GitHub Actions CI pipeline to build, start, validate, and integration-test both microservices using Docker Compose before publishing Docker images to Docker Hub.

## Environment

- Operating System: Ubuntu (WSL)
- Programming Language: Python 3.12
- Application Framework: FastAPI
- Containerization: Docker, Docker Compose
- Testing: Pytest, HTTPX
- CI/CD: GitHub Actions
- Container Registry: Docker Hub
- Version Control: Git and GitHub
- Services: User Service and Order Service

## Implementation

Updated the GitHub Actions workflow:

`.github/workflows/ci.yml`

The workflow now performs the following stages:

1. Checks out the GitHub repository.
2. Sets up Python 3.12.
3. Installs application dependencies.
4. Runs unit tests for both services.
5. Validates Python syntax.
6. Validates Docker Compose configuration.
7. Builds Docker images for both services.
8. Starts both microservices using Docker Compose.
9. Waits for both services to become healthy.
10. Runs integration tests against the running services.
11. Stops containers and removes temporary volumes.
12. Authenticates with Docker Hub.
13. Tags and pushes Docker images when changes are pushed to the `main` branch.

## Automated Testing

### Unit Tests

Executed:

```bash
python -m pytest -v tests/test_order_service.py tests/test_user_service.py
```

Result:

