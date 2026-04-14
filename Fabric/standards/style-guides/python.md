# Python Style Guide

Follow [PEP 8](https://peps.python.org/pep-0008/) for all Python scripts.

**Key rules:**
- Indentation: 4 spaces (no tabs)
- Line length: 88 characters max
- Naming: `snake_case` for variables, functions, and module names; `PascalCase` for classes
- Imports: standard library first, then third-party, then local — each group separated by a blank line
- Docstrings: triple-quoted for all public functions
- Type hints: encouraged for function signatures

**Team additions:**
- BigQuery client instantiation: use `google.cloud.bigquery.Client()` with application-default credentials — do not hardcode project IDs in the client constructor
- Output paths: write results to the path provided as a parameter, never hardcode output paths
- Add this to all scripts at module level: `# ruff: noqa: E501` if BigQuery SQL strings would otherwise exceed line limits

---
*Override this file to add team-specific rules or link to an internal guide.*
