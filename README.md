# Hotel Planner CloudFormation Deployment Utilities

A reference template for automating AWS CloudFormation StackSet deployments with robust CI/CD, multi-account/multi-region support, and optional ECR image builds. Designed for Hotel Planner projects, but adaptable for any AWS automation use case.

---

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [CI/CD Pipeline](#cicd-pipeline)
- [CloudFormation Templates](#cloudformation-templates)
- [Local Development & Testing](#local-development--testing)
- [Coding Standards](#coding-standards)
- [Usage Instructions](#usage-instructions)
- [Best Practices](#best-practices)
- [Contributing & Support](#contributing--support)

---

## Overview

This project provides a reusable, production-grade template for:

- Automated AWS CloudFormation StackSet deployments across multiple accounts and regions.
- Optional Docker image build and push to Amazon ECR.
- Slack notifications for deployment status.
- Pre- and post-deployment scripting.
- Automated release creation and tagging.

It is intended as a reference for Hotel Planner teams and any AWS automation project seeking best practices in CI/CD and infrastructure-as-code.

> **Important:** The files `cloudformation/scripts/deploy.js` and `.github/workflows/deploy.yml` are core automation files for this template. Do **not** modify or tamper with these files unless you are a maintainer. Changes to these files can break the deployment automation and CI/CD pipeline.

---

## Features

- **Multi-Account, Multi-Region Deployments:**
  - Deploy CloudFormation StackSets to multiple AWS accounts and regions from a single pipeline.
- **Optional ECR Image Build:**
  - Build and push Docker images to ECR (can be enabled/disabled as needed).
- **Optional Python Lambda Layer Packaging:**
  - Automatically packages Python dependencies as Lambda layers from `requirements/*.txt` and uploads them to S3 for use in your CloudFormation templates. (See below for enabling.)
- **Slack Notifications:**
  - Get notified on deployment start and result (success/failure) for production deployments.
- **Pre/Post Deployment Scripting:**
  - Run custom shell scripts before and after deployment for environment checks or custom logic.
- **Automated Release Management:**
  - Tag releases and publish release notes automatically after successful production deployments.
- **Pull Request Automation:**
  - Automatically create PRs from stage to main for streamlined promotion.
- **Testing:**
  - Run tests as part of the deployment pipeline (with the ability to skip in production).

---

## Project Structure

```
├── .github/workflows/deploy.yml   # Main CI/CD workflow
├── cloudformation/
│   ├── templates/                 # CloudFormation templates
│   │   └── cloudformation-stack-set.yml
│   ├── scripts/                   # Deployment and utility scripts
│   │   ├── deploy.js
│   │   ├── pre-script.sh
│   │   └── post-script.sh
├── docker/                        # Dockerfile and related assets
├── docs/                          # Documentation and release notes
├── requirements/                  # Python requirements files for Lambda layers
├── src/                           # Example Lambda/function source code
├── tests/                         # TODO: Test cases
├── Makefile                       # Local build and Docker commands
├── package.json                   # Node.js project metadata and scripts
```

**Note:** When packaging Node.js Lambda functions, ensure that each function's own `package.json` (and dependencies) are placed inside the `src` directory (or relevant subdirectory). The root-level `package.json` is only for deployment tooling and should not be bundled with Lambda function code.

The root-level `package.json` also contains the version for the entire application. This version is used in deployment and should be incremented (major, minor, patch) as needed for each release or deployment requiring a version bump.

---

## Getting Started

To contribute to this project, a full local setup is required to ensure all code adheres to our quality and formatting standards. The guide below provides a comprehensive walkthrough of the entire automation ecosystem, from git hooks to editor configuration.

**Following this guide is mandatory for all developers.**

- **[Comprehensive Linter & Formatter Setup Guide](./docs/v1.1.0/guide_linter-formatter-setup_2025-07-08.md)**

---

## CI/CD Pipeline

The pipeline is defined in `.github/workflows/deploy.yml` and supports both push and manual triggers. Key jobs:

### 1. **Quality Checks**

- **Jobs:** `nodejs-checks`, `python-checks`
- **What it Does:** Before any deployment, the pipeline runs a series of quality checks to ensure code standards are met. This includes:
  - **Node.js:** Runs Prettier for formatting and ESLint for linting.
  - **Python:** Runs Black for formatting and Flake8 for linting.
- These checks must pass before the build and deployment process can begin.

### 2. **Pull Request Automation**

- Automatically creates a PR from `stage` to `main` when changes are pushed to `stage`.

### 3. **Build ECR Container Image (Optional)**

- **Job Name:** `build-image` (commented out by default)
- **How to Enable:**
  - Uncomment the `build-image` job and its dependencies in `deploy.yml`.
  - Set ECR-related environment variables in the workflow or repository settings.
  - **Tip:** Search the project for comments `# BUILD_IMAGE` to find all locations where static updates are needed to enable or configure Docker image deployment.
- **What it Does:**
  - Builds a Docker image using the Makefile, tags it, and pushes to ECR.
  - Passes the image tag to the deployment job.

### 4. **Package Python Lambda Layers (Optional)**

- **Script:** `cloudformation/scripts/package-python-layers.js`
- **How to Enable:**
  - In `cloudformation/scripts/deploy.js`, uncomment the line:
    ```js
    // const { packagePythonLayers } = require('./package-python-layers')
    // await packagePythonLayers();
    ```
    so it becomes:
    ```js
    const { packagePythonLayers } = require("./package-python-layers");
    await packagePythonLayers();
    ```
  - Ensure you have one or more requirements files in the `requirements/` directory (e.g., `requirements/common.txt`).
  - The script will install dependencies, build a Lambda layer zip, and upload it to the appropriate S3 bucket for each requirements file.
- **What it Does:**
  - Installs Python dependencies listed in each `requirements/*.txt` file into a Lambda layer structure.
  - Zips and uploads each layer to S3, naming with the build timestamp for traceability.
  - These layers can then be referenced in your CloudFormation templates for Lambda functions.

### 5. **Deploy CloudFormation StackSet (Optional)**

- **Job Name:** `build-and-deploy`
- **What it Does:**
  - Installs dependencies, configures AWS credentials, and runs deployment scripts.
  - Deploys the CloudFormation StackSet to all target accounts/regions.
  - Runs optional pre- and post-deployment scripts if enabled.
  - Notifies Slack on deployment start and result (for production).

### 6. **Pre/Post Deployment Scripts (Optional)**

- **Files:** `cloudformation/scripts/pre-script.sh`, `cloudformation/scripts/post-script.sh`
- **How to Enable:**
  - Set `BUILD_PRE_SCRIPT` or `BUILD_POST_SCRIPT` to `true` in the workflow or repository variables.
  - Add your custom logic to the respective scripts.

### 7. **Testing (Optional)**

- **Job Name:** `Execute Tests`
- Runs `npm test` unless explicitly skipped (e.g., in production).

### 8. **Release Automation**

- **Job Name:** `release`
- **What it Does:**
  - After a successful production deployment, tags the release and publishes release notes from `docs/release.txt`.

### 9. **Slack Notifications**

- **Job Name:** `Notify Slack`
- Sends notifications at the start and end of production deployments.
- Requires `SLACK_WEBHOOK_URL` secret.

#### **Enabling/Disabling Features via Deployment Flags**

The CI/CD pipeline uses environment variables as flags to enable or disable specific jobs. These are set in the `env` block of the `.github/workflows/deploy.yml` file.

- `BUILD_PRE_SCRIPT`: Set to `true` to run the pre-deployment script.
- `BUILD_ECR_IMAGE`: Set to `true` to build and push a Docker image to ECR.
- `BUILD_CLOUD_FORMATION`: Set to `true` to deploy the CloudFormation StackSet.
- `BUILD_POST_SCRIPT`: Set to `true` to run the post-deployment script.
- `BUILD_EXECUTE_TESTS`: Set to `true` to run tests.

---

## CloudFormation Templates

- Main template: `cloudformation/templates/cloudformation-stack-set.yml`
- Example resources:
  - Node.js and Python Lambda functions
  - IAM roles
- Parameters for versioning, log level, and (optionally) ECR image tags.
- Customize the template to add your own resources and parameters.

**Node.js Lambda Packaging:**

- Place a `package.json` (and any dependencies) for your Lambda function inside the `src` directory (or a subdirectory for each function).
- The root `package.json` is for deployment tooling only and should not be included in Lambda function zips.

**Root package.json Versioning:**

- The root-level `package.json` also controls the version of the entire deployment/application. This version is injected into the deployment pipeline and CloudFormation templates.
- Be sure to update the version (major, minor, patch) in the root `package.json` for each new deployment or release as appropriate.

---

## Local Development & Testing

### **Docker & Makefile**

- Build and push Docker images:
  ```sh
  make build-and-push
  ```
- Run locally:
  ```sh
  make run-local
  ```
- Clean up:
  ```sh
  make clean-docker
  make clean-local
  ```

> **Note:** Local development and testing is not fully tested yet. In the future, this section will include instructions for using [localstack](https://github.com/localstack/localstack) to mock AWS services for offline development and testing.

### **Linting and Formatting**

All linting and formatting is handled automatically by a `pre-commit` hook using **Husky** and **lint-staged**. For this automation to work, you must follow the setup instructions in the comprehensive guide linked in the [Getting Started](#getting-started) section.

### **Testing**

- Run tests with:
  ```sh
  npm test
  ```

---

## Coding Standards

This project enforces a strict set of coding standards to ensure consistency and quality. For detailed information on these standards, please refer to the documentation in the `docs/v1.1.0` directory.

- **[Naming Conventions](./docs/v1.1.0/overview_naming-conventions_2025-07-07.md)**
- **[AWS CloudFormation Standards](./docs/v1.1.0/standard_aws-cloudformation_2025-07-07.md)**
- **[Database Standards](./docs/v1.1.0/standard_database_2025-07-07.md)**
- **[Java Standards](./docs/v1.1.0/standard_java_2025-07-07.md)**
- **[Node.js Standards](./docs/v1.1.0/standard_nodejs_2025-07-07.md)**
- **[Python Standards](./docs/v1.1.0/standard_python_2025-07-07.md)**

---

## Usage Instructions

1. **Copy the contents of this repository into your own repository.**
2. **Update the project details as needed in the following files:**
   - CloudFormation
     - `cloudformation/templates/cloudformation-stack-set.yml`
     - `cloudformation/scripts/pre-script.sh`
     - `cloudformation/scripts/post-script.sh`
   - CI/CD Pipeline
     - `.github/workflows/deploy.yml`
   - Docker
     - `docker/Dockerfile`
     - `Makefile`
   - Application
     - `package.json`
     - `src/`
     - `tests/`
     - `docs/`
3. **Configure GitHub Settings:**
   - Create a `stage` branch.
   - Create a `prod` environment mapped to the `main` branch.
   - Create a `stage` environment mapped to the `stage` branch.
   - Create GitHub Actions secrets and variables as needed. (Refer to /secrets/README.md)
4. **Customize CloudFormation templates and scripts for your use case.**
5. **Push to `stage` or `main` to trigger deployments**

6. **(Optional) Enable Python Lambda Layer Packaging:**
   - Uncomment the relevant lines in `cloudformation/scripts/deploy.js` as described above.
   - Add your requirements files to the `requirements/` directory.

---

## Best Practices

- **Security:** Use OIDC for GitHub Actions to assume AWS roles securely.
- **Modularity:** Keep templates and scripts modular for easy reuse.
- **Documentation:** Update release notes and documentation for each change.
- **Testing:** Always test in `stage` before promoting to `main`/production.
- **Secrets Management:** Never hardcode secrets; use GitHub secrets and environment variables.

---

**Questions?**
For any questions about this template or its usage, please contact Matthew Mouring.
