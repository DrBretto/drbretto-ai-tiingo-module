# Personal AWS Setup Guide for drbretto.ai

**Date:** 2025-08-08
**Author:** Roo
**Status:** In Progress

This guide outlines the steps and considerations for setting up your personal AWS environment to deploy and manage the drbretto.ai platform. It assumes you have an AWS profile named "personal" already configured.

## 1. Using the "personal" AWS Profile

Your AWS CLI and SDKs should be configured to use the "personal" profile for all operations related to drbretto.ai. This ensures that all deployments and resource interactions are performed under the correct AWS account and permissions.

To verify your "personal" profile is configured correctly, you can run the following command:

```bash
aws sts get-caller-identity --profile personal
```

This command should return details about the AWS identity associated with your "personal" profile. If it fails, please ensure your `~/.aws/credentials` and `~/.aws/config` files are set up correctly.

## 2. Required AWS Services and Permissions for drbretto.ai

The drbretto.ai platform leverages several AWS services. To successfully deploy and operate the platform, your "personal" AWS profile will need appropriate permissions for these services.

**Core Services:**
*   **AWS S3:** For static website hosting (frontend), data storage (data lake), and artifact storage.
*   **AWS Lambda:** For hosting AI/ML modules as serverless functions.
*   **Amazon API Gateway:** To expose Lambda functions as RESTful APIs.
*   **AWS CloudFormation / AWS SAM:** For defining and deploying infrastructure as code.
*   **AWS IAM:** For managing roles and policies for Lambda functions and deployment processes.
*   **AWS CloudWatch:** For logging and monitoring Lambda functions and other resources.

**Recommended Permissions (for the 'personal' profile user/role):**
For a personal setup, it's often practical to grant administrative access for simplicity, but for a more secure approach, you would create specific IAM policies. The SAM templates (`sam/templates/*.yaml`) define the granular permissions required by the deployed resources (e.g., Lambda execution roles). However, the user deploying these templates (via the "personal" profile) needs permissions to create and manage these resources.

A policy similar to `AdministratorAccess` might be used for a personal account, or a custom policy granting `*` access to `s3`, `lambda`, `apigateway`, `cloudformation`, `iam`, `cloudfront`, and `cloudwatch` actions, restricted to resources prefixed with `drbretto-ai-*`.

## 3. S3 Bucket Setup for the Central Data Lake (drbretto-ai bucket)

The central data lake for drbretto.ai is provisioned as an S3 bucket. This bucket will store shared datasets, model artifacts, and other critical data. The `sam/templates/storage.yaml` template defines this bucket.

The bucket name will follow the pattern `drbretto-ai-[environment]-shared-data`, where `[environment]` defaults to `dev`.

**Example Bucket Name:** `drbretto-ai-dev-shared-data`

This bucket is configured with versioning and lifecycle rules for data management. It is *not* publicly accessible by default, ensuring data security.

## 4. IAM Roles and Policies Needed for the Platform

The platform utilizes several IAM roles and policies, defined in `sam/templates/iam.yaml`, to ensure least-privilege access for different components:

*   **BaseLambdaRole:** Used by Lambda functions for basic execution and access to shared resources (e.g., the shared data lake S3 bucket).
*   **DeploymentRole:** A broader role for CI/CD or manual deployments, granting permissions to manage CloudFormation stacks and various AWS services.
*   **FrontendDeploymentRole:** Specifically for deploying frontend resources (S3, CloudFront).
*   **ModuleDeploymentRole:** Specifically for deploying AI/ML modules (Lambda, API Gateway, S3, IAM PassRole).

These roles are created by the `setup-infrastructure.sh` script when the `--iam` or `--all` flag is used.

## 5. SAM CLI Installation and Configuration

The AWS Serverless Application Model (SAM) CLI is essential for building, testing, and deploying your serverless applications.

**Installation:**
Follow the official AWS documentation for installing SAM CLI:
[https://docs.aws.amazon.com/serverless-application-model/latest/developerguide/serverless-sam-cli-install.html](https://docs.aws.amazon.com/serverless-application-model/latest/developerguide/serverless-sam-cli-install.html)

**Verification:**
After installation, verify it by running:
```bash
sam --version
```

**Configuration:**
No specific SAM CLI configuration is typically needed beyond ensuring your AWS CLI "personal" profile is correctly set up, as SAM CLI leverages the AWS CLI configuration.

## 6. How to Deploy Infrastructure Using the Scripts We Created

The `scripts/` directory contains several bash scripts to streamline the deployment process. All scripts assume the "personal" AWS profile is configured and will use it by default.

### a. Initial Infrastructure Setup (`scripts/setup-infrastructure.sh`)

This script deploys core infrastructure components like shared S3 buckets and IAM roles.

**Usage:**
```bash
./scripts/setup-infrastructure.sh --profile personal --all
```
*   `--profile personal`: Specifies the AWS profile to use.
*   `--all`: Deploys both storage (shared data, artifacts, logs buckets) and IAM roles.
    *   You can also use `--storage` to deploy only storage, or `--iam` to deploy only IAM.

**Example Output:**
The script will output the names and ARNs of the created resources, such as S3 bucket names and IAM role ARNs.

### b. Deploying Frontend Applications (`scripts/deploy-frontend.sh`)

This script deploys a static frontend application to an S3 bucket and sets up a CloudFront distribution.

**Usage:**
```bash
./scripts/deploy-frontend.sh --profile personal --project-name my-react-app --build-dir ./path/to/my-react-app/dist
```
*   `--profile personal`: Specifies the AWS profile.
*   `--project-name my-react-app`: A unique name for your frontend project. This will be used in the S3 bucket and CloudFormation stack names (e.g., `drbretto-ai-my-react-app-frontend`).
*   `--build-dir ./path/to/my-react-app/dist`: The local directory containing your built static frontend files (e.g., `build`, `dist`).

**Example Output:**
The script will output the S3 bucket URL and the CloudFront distribution URL for your deployed frontend.

### c. Deploying AI/ML Modules (`scripts/deploy-module.sh`)

This script deploys an AI/ML module as an AWS Lambda function with an API Gateway endpoint.

**Usage:**
```bash
./scripts/deploy-module.sh --profile personal --module-name sentiment-analyzer --runtime python3.9 --source-dir ./src/sentiment-analyzer-module
```
*   `--profile personal`: Specifies the AWS profile.
*   `--module-name sentiment-analyzer`: A unique name for your module. This will be used in the Lambda function and CloudFormation stack names (e.g., `drbretto-ai-sentiment-analyzer-module`).
*   `--runtime python3.9`: The Lambda runtime environment (e.g., `python3.9`, `nodejs18.x`).
*   `--source-dir ./src/sentiment-analyzer-module`: The local directory containing your module's source code.

**Optional Parameters:**
*   `--memory [MB]`: Memory allocated to the Lambda function (e.g., `2048`).
*   `--timeout [seconds]`: Function execution timeout (e.g., `60`).

**Example Output:**
The script will provide the API Gateway endpoint URL and the Lambda function ARN.

### d. Orchestrated Deployment (`scripts/deploy.sh`)

This script acts as an orchestrator, allowing you to deploy infrastructure, frontends, and modules in a coordinated manner.

**Usage Examples:**

**Deploy all infrastructure:**
```bash
./scripts/deploy.sh infrastructure --profile personal --all-infra
```

**Deploy a specific frontend:**
```bash
./scripts/deploy.sh frontend --profile personal --frontend-name my-dashboard --build-dir ./dashboard/build
```

**Deploy a specific module:**
```bash
./scripts/deploy.sh module --profile personal --module-name image-processor --runtime python3.10 --source-dir ./modules/image-processor
```

**Full deployment (infrastructure + frontend + module):**
```bash
./scripts/deploy.sh full --profile personal --frontend-name main-app --build-dir ./frontend/dist --module-name recommendation-engine --runtime python3.9 --source-dir ./modules/recommendation-engine
```

This `deploy.sh` script simplifies complex deployments by wrapping the individual setup and deployment scripts.