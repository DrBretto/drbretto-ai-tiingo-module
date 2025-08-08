# Concrete Conversion Plan for drbretto.ai Template

This document provides exact, concrete specifications for adapting the existing work template into a personal development template for the `drbretto.ai` platform. This template will serve as a foundational starting point for creating new projects (e.g., the main React frontend application, individual AI/ML modules), ensuring consistent conventions and integration points across all derived projects.

## 1. Project Template Files

### a. `std-*.md` files (Standards and Rules)

*   **Files to Keep**:
    *   `rules/std-lang-nodejs.md`
    *   `rules/std-lang-python.md`
    *   `rules/std-naming-conventions.md`
    *   `rules/std-markdown-doc-gen.md`
*   **Files to Remove**:
    *   `rules/std-aws-clfm-template.md` (This template will use AWS SAM, which is a higher-level abstraction over CloudFormation. Direct CloudFormation template standards are not needed.)
    *   `rules/std-database-schema.md`
    *   `rules/std-lang-java.md`
*   **Files to Modify**:
    *   `rules/std-naming-conventions.md`:
        *   **Remove**: All sections related to `Project`, `Owner`, `CostCenter` tagging.
        *   **Remove**: Strict `com.company.project.module` package naming conventions.
        *   **Modify**: Any existing "CloudFormation naming rules" will be rephrased or replaced to specify "AWS SAM resource naming conventions" or general "AWS resource naming best practices" for personal accounts (e.g., `drbretto-ai-project-name-resource-type`). There will be no rules for raw CloudFormation.
        *   **Keep**: Sections defining clear naming conventions for files, variables, and functions (e.g., `snake_case` for Python, `camelCase` for Node.js).
    *   `rules/std-markdown-doc-gen.md`:
        *   **Modify**: Update guidelines to emphasize clear, concise, and context-rich documentation specifically for AI understanding and continuity. This includes:
            *   **Adding**: Specific guidance on documenting thought processes, decision-making, and rationale behind code changes within code comments, docstrings, and dedicated `NOTES.md` or `DECISIONS.md` files.
            *   **Adding**: Requirements for detailed `README.md` files at the root of any project created from this template, and within significant subdirectories (e.g., `src/`, `modules/individual-module/` when a module is created), outlining purpose, setup, usage, and key architectural decisions.
            *   **Adding**: Emphasis on using comments and docstrings to explain complex logic, algorithms, and data structures, ensuring the AI can easily interpret code functionality.
            *   **Replacing**: Any concept of "personal quick notes" with "AI-readable development logs" or "structured progress notes," specifying that these logs should capture incremental progress, challenges, and solutions in a structured format (e.g., daily logs, task-specific notes) to enable the AI to pick up work seamlessly.
        *   **Remove**: Enterprise-specific documentation versioning requirements that are tied to formal release cycles (e.g., `v1.1.0/` directories).
*   **Files to Add**:
    *   None.

### b. Directory Structure

*   **Directories/Files to Keep**:
    *   `.github/` (for GitHub Actions, if used for personal CI/CD)
    *   `.husky/` (for Git hooks)
    *   `data/` (for shared data, e.g., datasets for AI/ML models)
    *   `docs/` (for general project documentation)
    *   `docker/` (to contain the `Dockerfile` for the template's environment)
    *   `rules/` (to contain the `std-*.md` files)
    *   `scripts/` (for general utility scripts)
    *   `src/` (generic source code directory for the template, to be adapted by projects created from it)
    *   `tests/` (for all test-related files)
    *   `.gitignore`
    *   `README.md`
    *   `package.json`
    *   `package-lock.json`
    *   `pyproject.toml`
    *   `setup.cfg`
    *   `requirements-dev.txt`
    *   `requirements.txt`
    *   `eslint.config.js`
    *   `Makefile`
    *   `manager.sh`
    *   `Dockerfile` (root level)
*   **Directories/Files to Remove**:
    *   `cloudformation/` (entire directory)
    *   `secrets/` (entire directory; use `.env` for local and AWS Secrets Manager for deployed)
    *   `templates/` (entire directory)
    *   `v1.1.0/` (entire directory)
    *   `v1.1.2/` (entire directory)
    *   `release.template.txt`
    *   `release.txt`
*   **Directories/Files to Modify**:
    *   `docker/`:
        *   **Remove**: `docker/Dockerfile` (consolidate into root `Dockerfile`).
        *   **Remove**: `docker/manager.sh`.
        *   **Keep**: The `docker/` directory itself, as it will contain the root `Dockerfile`.
    *   `src/`: This directory will remain `src/` and serve as a placeholder for generic source code in projects created from this template. Projects created from this template will then adapt `src/` (e.g., rename it to `frontend/`, `backend/`, or `my-module-name/`).
    *   `tests/`:
        *   **Keep**: `tests/data/`, `tests/docs/`, `tests/scripts/`, `tests/src/`.
        *   **Modify**: Content within these subdirectories to be relevant for generic AI/ML testing examples.
*   **Directories/Files to Add**:
    *   `sam/`: New top-level directory for AWS SAM templates and serverless configurations. This is a generic infrastructure component that can be used by any project created from the template.
    *   `.env`: New file for local environment variables (example).

### c. Configuration Files (`package.json`, `pyproject.toml`, `setup.cfg`, `eslint.config.js`, `requirements.txt`, `requirements-dev.txt`)

*   **Files to Keep**:
    *   `package.json`
    *   `package-lock.json`
    *   `pyproject.toml`
    *   `setup.cfg`
    *   `requirements-dev.txt`
    *   `requirements.txt`
    *   `eslint.config.js`
*   **Files to Remove**:
    *   None. These files are essential for Node.js and Python projects created from the template.
*   **Files to Modify**:
    *   `package.json`:
        *   **Modify**: `name` field to `drbretto-ai-template`.
        *   **Modify**: `description` field to "A foundational template for drbretto.ai projects, including React frontends and AI/ML modules."
        *   **Remove**: All CloudFormation-specific scripts from the `scripts` section.
        *   **Add**: Generic scripts for building and deploying static content (e.g., `build-static`, `deploy-s3-static`) as examples for projects created from the template.
        *   **Modify**: `author` and `license` fields for personal use.
        *   **Modify**: `dependencies` to include only common development tools or template-specific dependencies.
    *   `eslint.config.js`:
        *   **Modify**: Review and relax linting/formatting rules to personal preference, while maintaining readability.
        *   **Ensure**: Configuration applies to generic JavaScript/TypeScript files within `src/` or `scripts/`.
    *   `pyproject.toml`, `setup.cfg`, `requirements.txt`, `requirements-dev.txt`:
        *   **Modify**: Update project names and descriptions to reflect `drbretto-ai-template`.
        *   **Modify**: Dependencies to include common Python development tools or template-specific dependencies.
*   **Files to Add**:
    *   None.

### d. Build/Deployment Scripts (`Makefile`, `manager.sh`)

*   **Files to Keep**:
    *   `Makefile`
    *   `manager.sh`
*   **Files to Remove**:
    *   `cloudformation/scripts/deploy.js`
    *   `cloudformation/scripts/package-python-layers.js`
    *   `cloudformation/scripts/post-script.sh`
    *   `cloudformation/scripts/pre-script.sh`
*   **Files to Modify**:
    *   `Makefile`:
        *   **Remove**: All ECR tagging, multi-account/region logic, and any commands specifically for raw CloudFormation Stack Sets.
        *   **Add**: Generic targets for building static content (`build-static`).
        *   **Add**: Generic targets for deploying static content to S3 (`deploy-s3-static`).
        *   **Add**: Generic targets for AWS SAM packaging and deployment (`sam-package`, `sam-deploy`).
        *   **Modify**: Existing Docker commands to focus on local development and testing of the template's environment.
    *   `manager.sh`:
        *   **Remove**: Complex `assume-role` logic.
        *   **Modify**: Streamline to fewer, more direct commands for local development, building, and deployment examples.
        *   **Add**: Generic commands for interacting with SAM applications (e.g., `sam local invoke`, `sam build`).
        *   **Add**: Generic commands for S3 operations (e.g., `aws s3 sync`).
*   **Files to Add**:
    *   None at the top level.

### e. Docker Setup (`Dockerfile`)

*   **Files to Keep**:
    *   `Dockerfile` (root level)
*   **Files to Remove**:
    *   `docker/Dockerfile`
    *   `docker/manager.sh`
*   **Files to Modify**:
    *   `Dockerfile`:
        *   **Consolidate**: Any relevant instructions from `docker/Dockerfile` into the root `Dockerfile`.
        *   **Optimize**: For a generic AI/ML development environment, including common ML libraries (e.g., a base Python image with pip, and instructions for installing common ML frameworks).
        *   **Ensure**: It supports both Python and Node.js development environments within the container, as this is a template for both types of projects.
        *   **Modify**: `WORKDIR` and `PYTHONPATH` as needed for a generic template.
*   **Files to Add**:
    *   None at the top level.

### f. Test Structure (`tests/`)

*   **Directories/Files to Keep**:
    *   `tests/` (directory)
    *   `tests/README.md`
    *   `tests/data/`
    *   `tests/docs/`
    *   `tests/scripts/`
    *   `tests/src/`
*   **Directories/Files to Remove**:
    *   None explicitly.
*   **Directories/Files to Modify**:
    *   `tests/README.md`:
        *   **Update**: To reflect generic testing practices and tools (e.g., Pytest, Jest).
        *   **Add**: Guidance for testing AI/ML models (e.g., data validation, model performance tests) as *examples* for projects created from the template.
        *   **Simplify**: The level of detail if overly prescriptive.
*   **Directories/Files to Add**:
    *   Generic examples of AI/ML specific tests within `tests/src/` (e.g., `tests/src/example_model_test.py`, `tests/src/example_data_test.js`).
    *   Sample datasets for testing within `tests/data/`.

### 2. Roo System Files (Mode Definitions, Rules, Custom Instructions, Tool Configurations, Workflow Patterns)

*   **Elements to Keep**:
    *   Core mode definitions (Architect, Code, Ask, Debug, Orchestrator).
    *   Structured problem-solving approach (planning, breaking down tasks).
    *   Use of `update_todo_list` for task tracking.
    *   Clear communication and use of Mermaid diagrams for complex concepts.
    *   Switching modes for different types of tasks.
*   **Elements to Remove**:
    *   Any rules or instructions that enforce corporate compliance, extensive reporting, or multi-team coordination.
    *   Strict versioning of documentation if not desired for personal projects.
*   **Elements to Modify**:
    *   Custom instructions:
        *   **Adapt**: To align with personal development preferences and the `drbretto.ai` vision.
        *   **Emphasize**: Learning, experimentation, and rapid prototyping for AI/ML.
        *   **Relax**: Formality in documentation and planning, while maintaining AI-readability.
    *   Tool configurations:
        *   **Optimize**: For personal AWS CLI, SAM CLI, and local development tools.
        *   **Ensure**: Seamless interaction with the `drbretto-ai` S3 bucket.
    *   Workflow patterns:
        *   **Adjust**: To prioritize rapid prototyping and personal learning.
        *   **Support**: Iterative development and quick feedback loops for AI/ML model development.
*   **Elements to Add**:
    *   Emphasis on learning and experimentation in custom instructions.
    *   Flexibility in documentation style (e.g., more informal notes, but structured for AI).
    *   Workflow patterns that support iterative development and quick feedback loops for AI/ML model development.

### Visual Representation of New Directory Structure (for the Template)

```mermaid
graph TD
    A[drbretto-ai-template] --> B[.github/]
    A --> C[.husky/]
    A --> D[data/]
    A --> E[docs/]
    A --> F[docker/]
    A --> G[rules/]
    A --> H[sam/]
    A --> I[scripts/]
    A --> J[src/]
    A --> K[tests/]
    A --> L[.env]
    A --> M[.gitignore]
    A --> N[Makefile]
    A --> O[manager.sh]
    A --> P[package.json]
    A --> Q[package-lock.json]
    A --> R[pyproject.toml]
    A --> S[setup.cfg]
    A --> T[requirements.txt]
    A --> U[requirements-dev.txt]
    A --> V[eslint.config.js]
    A --> W[Dockerfile]
    A --> X[README.md]

    G --> G1[std-lang-nodejs.md]
    G --> G2[std-lang-python.md]
    G --> G3[std-naming-conventions.md]
    G --> G4[std-markdown-doc-gen.md]

    K --> K1[data/]
    K --> K2[docs/]
    K --> K3[scripts/]
    K --> K4[src/]
    K --> K5[README.md]