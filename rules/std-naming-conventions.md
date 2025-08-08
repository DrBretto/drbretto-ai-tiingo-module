# Rule: Repository Naming

When creating a new repository for a drbretto.ai project, its name should follow the format `drbretto-ai-[project-name]`.\n\n- **Case:** `kebab-case` (all lowercase, words separated by hyphens).\n\n**Example:** `drbretto-ai-user-authentication-service`

# Rule: Directory Naming

- **Case:** `kebab-case` for general directories, `snake_case` for Python packages.
- **Pluralization:** Use plural nouns for directories that contain multiple items of the same type (e.g., `services`, `components`, `utils`).

**Example:** `src/components/`, `my_python_package/`

# Rule: File Naming

File names must be descriptive and follow the conventions of the language or framework being used.

- **JavaScript/Node.js:** `kebab-case.js` for all files unless forced differently by a framework.
- **Python:** `snake_case.py`
- **Configuration:** `kebab-case.json`, `kebab-case.yml`
- **Markdown:** `kebab-case.md`

**Example:** `src/api/user-routes.js`, `src/utils/data_processing.py`

# Rule: AWS SAM Resource Naming

AWS SAM resources should follow a consistent naming convention for personal accounts, typically `drbretto-ai-project-name-resource-type`.

- **Prefix:** `drbretto-ai` to denote personal projects.
- **Project Name:** A short, descriptive name for the specific project (e.g., `frontend`, `user-auth-module`).
- **Resource Type:** A clear identifier for the type of AWS resource (e.g., `bucket`, `function`, `table`, `api`).
- **Case:** `kebab-case` for the entire name.

**Example:** `drbretto-ai-frontend-bucket`, `drbretto-ai-user-auth-module-function`
