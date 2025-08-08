# Docker Directory (`docker/`)

This directory contains resources for building and managing Docker images and containers for the Hotel Planner Deployment Utilities project.

## Contents

- **Dockerfile**
  - This is an **example Dockerfile for building a Python-based image**.
  - Suitable for packaging Python Lambda functions or for local Python development and testing.
  - Installs system and Python dependencies, copies application code, and sets up the environment for running Lambda-like workloads locally or in CI.

- **manager.sh**
  - A helper script for managing the local Docker container lifecycle.
  - Provides commands to build, run, rebuild, show logs, stop, and clean up the container.
  - Wraps common Makefile targets and Docker commands for convenience.

## How This Relates to the Makefile

- The **Makefile** (in the project root) provides targets for building, running, and cleaning Docker images and containers (e.g., `make docker-build`, `make run-local`, `make clean-local`).
- `manager.sh` calls these Makefile targets to automate common workflows.
- The Makefile also supports building images for different platforms (e.g., `amd64`, `arm64`) and pushing images to ECR if needed.

## How This Relates to the CI/CD Pipeline (`deploy.yml`)

- The `.github/workflows/deploy.yml` workflow can optionally trigger Docker image builds and pushes as part of the CI/CD process (see the commented `build-image` job in the workflow).
- When enabled, the pipeline uses the Dockerfile and Makefile to build and push images to ECR for deployment.
- Local Docker builds are primarily for development and testing, but the same process can be used in CI for production images.

## Typical Usage Patterns

- **Local Development & Testing:**
  - Use the Makefile or `manager.sh` to build and run the container locally for testing code and dependencies.
  - Example: `./docker/manager.sh run` or `make run-local`

- **CI/CD Image Builds:**
  - When the `build-image` job is enabled in `deploy.yml`, the pipeline will build and push Docker images using the Dockerfile and Makefile.

- **Container Management:**
  - Use `manager.sh` for quick container lifecycle management (build, run, logs, clean, etc.).

## Best Practices

- Keep the Dockerfile minimal and focused on the dependencies needed for your Lambda functions or local testing.
- Use the Makefile and manager.sh to standardize local workflows.
- Only enable Docker image builds in CI/CD if your deployment requires container images (e.g., for Lambda container images or ECS).

**Note:** The provided Dockerfile is specifically designed as an example for Python-based projects. If you need to build images for Node.js or other runtimes, you should adapt or create a new Dockerfile to match your requirements.