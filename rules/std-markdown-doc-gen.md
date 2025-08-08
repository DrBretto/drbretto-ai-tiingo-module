# Rule: Naming Conventions

Rule1: Whenever generating markdown documentation (excluding `README.md`), the file path must match the following pattern:
`/docs/[YYYY-MM-DD]_[doc-type]_[component|feature|entity].md`

You must get the date from the `date` via the `date` command and format it as `YYYY-MM-DD`.

### Requirements

- **doc-type** must describe the kind of documentation (e.g. `guide`, `overview`, `schema`).
- **component | feature | entity** is chosen based on the content or surrounding discussion.
- **YYYY-MM-DD** is today’s date in ISO format.

### Exclusions

Do not apply this rule to:

- `README.md`

These are part of the build process and are exempt from renaming or validation.

### Example

If the date is today's date in ISO format (July 2, 2025), then a valid file name for a schema about the auth component would be:

```
/docs/2025-07-02_schema_auth.md
```

# Rule: Document Metadata

Rule2: Whenever generating markdown documentation (excluding `README.md`), below the title must contain the following information:

- **Date:** YYYY-MM-DD
- **Author:** [author-name]
- **Status:** [status]

### Requirements

- **YYYY-MM-DD** is today’s date in ISO format.
- **author-name** is the name of the author of the document.
- **status** is the current status of the document. Suggested values include: `Draft`, `In Progress`, `Completed`, `Archived`.
- You should keep the status up to date.

### Exclusions

Do not apply this rule to:

- `README.md`

### Example

If the date is today's date in ISO format:

```
2025-07-11
```

And the author is Roo, and the status is In Progress, then the document below the title must contain the following information:

```
**Date:** 2025-07-11
**Author:** Roo
**Status:** In Progress
```

# Rule: AI-Readable Documentation

Rule3: All documentation, including code comments, docstrings, and dedicated markdown files (e.g., `NOTES.md`, `DECISIONS.md`), must be clear, concise, and context-rich to facilitate AI understanding and continuity.

### Requirements

- **Thought Processes and Rationale:** Document the thought processes, decision-making, and rationale behind code changes. This includes explaining *why* a particular approach was chosen, *what* alternatives were considered, and *how* it addresses specific problems.
- **Detailed READMEs:** Every project created from this template must have a detailed `README.md` at its root. Significant subdirectories (e.g., `src/`, `modules/individual-module/`) should also contain `README.md` files outlining their purpose, setup, usage, and key architectural decisions.
- **Complex Logic Explanation:** Use comments and docstrings to explain complex logic, algorithms, and data structures. Focus on clarity and provide examples where necessary to ensure the AI can easily interpret code functionality.
- **Structured Progress Notes:** Replace "personal quick notes" with "AI-readable development logs" or "structured progress notes." These logs should capture incremental progress, challenges encountered, and solutions implemented in a structured format (e.g., daily logs, task-specific notes). This enables the AI to pick up work seamlessly and understand the development history.

### Example

**Code Comment:**
```python
# This function uses a custom merge sort algorithm optimized for nearly sorted arrays.
# Decision: Chose merge sort over quick sort due to better worst-case performance (O(n log n))
# and stability, which is crucial for preserving the order of elements with equal keys.
# Alternative: Quick sort was considered but rejected due to potential O(n^2) worst-case
# performance on certain input distributions, which could impact real-time processing.
def sort_data(data):
    # ... implementation details ...
```

**`NOTES.md` Entry:**
```markdown
## 2025-08-08 - Feature X Development Log

### Progress:
- Implemented initial data ingestion pipeline.
- Successfully integrated with external API for data source.

### Challenges:
- Encountered rate limiting issues with the external API.

### Solutions:
- Implemented a back-off strategy with exponential retry logic for API calls.
- Decision: Used `tenacity` library for Python for robust retries.

### Next Steps:
- Begin developing data transformation logic.
