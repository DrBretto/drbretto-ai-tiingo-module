# Module Integration Guide for drbretto.ai

**Date:** 2025-08-08
**Author:** Roo
**Status:** In Progress

This guide provides comprehensive documentation for integrating modules with the main `drbretto.ai` frontend application. It outlines the necessary guidelines, integration patterns, communication protocols, and resource access mechanisms to ensure seamless development and deployment of both frontend and module components.

## 1. How Modules Integrate with the Main drbretto.ai Frontend

Modules in `drbretto.ai` are designed to be independently deployable units that extend the functionality of the main frontend application. Integration is achieved through a combination of:

*   **Dynamic Loading:** The frontend discovers and loads modules at runtime, typically based on configuration or API responses.
*   **Standardized Interfaces:** Modules expose well-defined interfaces (e.g., React components, API endpoints) that the frontend can interact with.
*   **Routing and Navigation:** The frontend provides mechanisms for routing to module-specific views or functionalities.

### Integration Flow

```mermaid
graph TD
    A[drbretto.ai Frontend] --> B{Module Discovery};
    B --> C[Module Registry/API];
    C --> D[Module Metadata];
    D --> E[Dynamic Module Loader];
    E --> F[Module Component/App];
    F --> G[Frontend UI];
    G --> H[User Interaction];
    H --> F;
```

## 2. Module Development Guidelines

To ensure consistency, maintainability, and optimal integration, module developers should adhere to the following guidelines:

*   **Independent Deployment:** Modules should be designed to be deployable as standalone units (e.g., separate AWS Lambda functions).
*   **API-First Approach:** If a module provides backend functionality, it should expose a clear, versioned API.
*   **Frontend Framework Compatibility:** Frontend modules should ideally be built using the same or compatible frontend framework (e.g., React) as the main application to facilitate seamless integration and shared component libraries.
*   **Naming Conventions:** Follow the `rules/std-naming-conventions.md` for all code, resources, and documentation within the module.
*   **Documentation:** Maintain detailed `README.md` files within the module's root and significant subdirectories, explaining its purpose, setup, usage, and architectural decisions. Adhere to `rules/std-markdown-doc-gen.md` for all documentation.
*   **Testing:** Implement comprehensive tests for both backend logic and frontend components.

## 3. Integration Patterns and Requirements

### a. Frontend Integration Patterns

*   **Component Embedding:** Modules can expose React components that the main frontend embeds directly into its UI.
*   **Route-Based Integration:** Modules can define their own routes, and the frontend can navigate to these routes.
*   **Micro-Frontend Architecture (Optional):** For larger, more complex modules, a micro-frontend approach might be considered, allowing modules to be entirely separate frontend applications integrated at the browser level.

### b. Backend Integration Requirements

*   **API Gateway:** All module backend APIs should be exposed via AWS API Gateway for centralized management, security, and routing.
*   **Authentication and Authorization:** Modules must integrate with the `drbretto.ai` authentication system (e.g., AWS Cognito) to secure their APIs.
*   **Data Contracts:** Define clear data contracts (e.g., JSON schemas) for all API requests and responses.

## 4. How Modules Access Shared S3 Resources

Modules often need to access shared resources, such as datasets, model artifacts, or static assets, stored in AWS S3.

*   **Central S3 Bucket:** A single bucket per environment is used for shared assets, e.g., `drbretto-ai-[env]-shared-data`.
*   **IAM Roles and Policies:** Modules should be granted appropriate IAM roles and policies that provide least-privilege access. Start with bucket-level access; later, restrict to prefixes such as `modules/[module-name]/`.
*   **AWS SDK:** Modules should use the AWS SDK (e.g., `boto3` for Python, `aws-sdk` for Node.js) to interact with S3.

### S3 Access Flow

```mermaid
graph TD
    A[Module Backend/Lambda] --> B[AWS SDK];
    B --> C[Assume IAM Role];
    C --> D[S3 Shared Bucket];
    D --> E[Shared Resource];
```

## 5. Communication Between Frontend and Modules

Effective communication is crucial for a cohesive user experience.

### a. Frontend to Module (Client-Side)

*   **Props and Callbacks:** For embedded components, data can be passed via props, and events can be communicated via callbacks.
*   **Global State Management:** A shared context or global state management library (e.g., Redux, React Context) can be used for cross-module state sharing, though this should be used judiciously to maintain module independence.
*   **Custom Events:** Browser custom events can be used for loosely coupled communication between different frontend modules.

### b. Frontend to Module (API Calls)

*   **RESTful APIs:** Frontend applications will typically communicate with module backends via RESTful API calls exposed through API Gateway.
*   **GraphQL (Optional):** For more complex data fetching requirements, GraphQL could be considered.

### c. Module to Frontend (Backend to Client)

*   **WebSockets:** For real-time updates (e.g., model inference progress, notifications), WebSockets (e.g., AWS API Gateway WebSockets) can be used.
*   **Polling:** Less efficient but simpler for infrequent updates.
*   **Server-Sent Events (SSE):** For one-way streaming of data from the backend to the frontend.

### d. Module to Module (Backend to Backend)

*   **Internal API Calls:** Modules can communicate with each other via internal API Gateway endpoints or direct service-to-service calls within the VPC (e.g., using AWS Lambda invocations).
*   **Message Queues:** For asynchronous communication and decoupling, message queues like AWS SQS or SNS can be used.

### Communication Patterns

```mermaid
graph TD
    F[drbretto.ai Frontend] -->|API Calls| MB[Module Backend];
    F -->|Props/Events| FM[Frontend Module];
    MB -->|WebSockets/SSE| F;
    MB -->|Internal API/SQS| MB2[Other Module Backend];
```