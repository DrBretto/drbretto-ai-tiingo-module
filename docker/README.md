# Docker Directory (`docker/`)

This directory contains resources for building and managing Docker images and containers for the drbretto.ai template.

## Contents

- **Dockerfile**
  - Example Dockerfile for a mixed Node.js + Python environment.
  - Useful for local development, packaging Lambda code, or CI tasks.

## How This Relates to the Makefile

- The **Makefile** in the project root provides targets for building and running Docker images/containers (e.g., `make docker-build`, `make run`).

## Typical Usage

- Local Development & Testing:
  - Build: `make docker-build`
  - Run: `make run`

## Best Practices

- Keep the Dockerfile minimal and focused on your required dependencies.
- Prefer scripts under `scripts/` for deploys; the Dockerfile is optional.