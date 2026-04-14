---
name: commit
description: Use when the user runs /commit or asks to commit changes in a healthcare/data-science repo - scans staged changes for PHI, secrets, large files, and notebook outputs before creating the commit, honoring a per-repo allowlist of test patient values.
---

# /commit — Pre-commit safety checks

## Overview

Wraps `git commit` with safety checks appropriate for healthcare and data science work. Scans staged changes, surfaces findings, and requires explicit confirmation before committing anything flagged. **Warn-and-confirm, never silently block** — regex detection has false positives, and the human judges.

## When to use

- User types `/commit` or asks you to commit
- Working in a repo that may contain PHI, secrets, or large data files
- Jupyter notebooks are part of the project

Do NOT use for: amending published commits, rebases, or non-git version control.

## Workflow

1. **Run `git status` and `git diff --cached`** to see what's staged. If nothing is staged, ask the user what to stage — do not `git add -A`.
2. **Load allowlist** from `.claude/commit-allowlist.yaml` at repo root (see format below). If absent, proceed with defaults and mention it once.
3. **Run the checks** (see Checks section) against the staged diff and staged file list.
4. **Report findings** to the user as a structured list: severity, file:line, what matched, and the matched snippet (redacted if clearly PHI).
5. **If any findings exist**, stop and ask the user to confirm, ignore specific findings, or add values to the allowlist. Do not proceed without explicit approval.
6. **Draft a commit message** following the repo's existing style (check `git log`). Focus on *why*, not *what*.
7. **Commit** via heredoc. Never use `--no-verify`. Never `git add -A` or `git add .` — stage files by name.
8. **Run `git status`** after to confirm success.

## Checks

Run all of these against staged content only:

| Check | Pattern / Rule | Severity |
|-------|----------------|----------|
| SSN | `\b\d{3}-\d{2}-\d{4}\b` | high |
| MRN-like | Columns/keys named `mrn`, `medical_record`, `patient_id` with non-allowlisted values | high |
| DOB | `\b(19|20)\d{2}-\d{2}-\d{2}\b` near birth/dob context, or `dob`/`birth_date` columns | medium |
| Phone | `\b\d{3}[-.]?\d{3}[-.]?\d{4}\b` | medium |
| Email | RFC-ish email regex, excluding `@example.com`, `@test.*` | medium |
| Name columns in CSV/Parquet samples | Headers matching `first_name`, `last_name`, `patient_name`, `full_name` with row data | high |
| Secrets | `.env`, `*.pem`, `*.key`, `credentials.json`, AWS keys (`AKIA[0-9A-Z]{16}`), `-----BEGIN .* PRIVATE KEY-----`, high-entropy strings in `token=`/`api_key=`/`password=` assignments | high |
| Large files | Any staged file >10MB not in allowlist | medium |
| Notebook outputs | `.ipynb` files with non-empty `outputs` or `execution_count` cells | medium |
| Data file extensions | Staged `.csv`, `.parquet`, `.xlsx`, `.sav`, `.dta`, `.sas7bdat` — always flag for review | medium |

**Allowlist application:** Before flagging, check if the matched value (or filename) appears in the repo's allowlist. If yes, skip silently. Mention in the final report how many findings were suppressed by the allowlist.

**Notebook outputs:** Use `jq` or a small Python check. Example: `jq '.cells[] | select(.outputs != null and (.outputs | length) > 0)' notebook.ipynb`. Suggest `nbstripout` if outputs are found repeatedly.

## Allowlist format

`.claude/commit-allowlist.yaml` at repo root:

```yaml
# Values known to be synthetic test data - suppress PHI warnings that match these.
test_patients:
  names:
    - "Test Patient"
    - "John Doe"
    - "Jane Doe"
  mrns:
    - "TEST-0001"
    - "TEST-0002"
  ssns:
    - "000-00-0000"
    - "123-45-6789"  # common test SSN
  dobs:
    - "1900-01-01"

# Files allowed to exceed the 10MB threshold.
allowed_large_files:
  - "fixtures/reference_data.parquet"

# Files or globs to skip entirely from PHI scanning (e.g. synthetic datasets).
skip_scan:
  - "tests/fixtures/**"
  - "data/synthetic/**"

# Disable specific checks by name (use sparingly).
disabled_checks: []
```

If the file is missing, tell the user once and offer to create a starter version.

## Reporting findings

Format findings like this so the user can scan quickly:

```
[HIGH] src/loader.py:42  SSN pattern  "***-**-1234"
[HIGH] data/sample.csv    name column "patient_name" with 3 rows of data
[MED]  notebooks/eda.ipynb  12 cells contain outputs
[MED]  data/extract.parquet  file size 47MB (threshold 10MB)

Suppressed by allowlist: 2 findings
```

Then ask: *"Proceed, skip specific findings, or update allowlist?"*

## Commit message

After the user approves, draft the message using the repo's existing style (read `git log --oneline -20`). Pass via heredoc:

```bash
git commit -m "$(cat <<'EOF'
<subject line>

<body explaining why>
EOF
)"
```

Do not include Claude co-author footers unless the repo's existing commits show that pattern.

## Red flags — STOP

- User asks to commit `.env`, `credentials.json`, `*.pem` → refuse and explain
- User asks for `--no-verify` → refuse unless they give a specific reason tied to a broken hook
- High-severity finding with no allowlist match and user hasn't seen the finding yet → do not commit
- `git add -A` / `git add .` → never; stage by name
- Amending a pushed commit → confirm first, it rewrites shared history

## Common mistakes

- **Scanning the working tree instead of staged content.** Always use `git diff --cached` and the staged file list.
- **Treating the allowlist as exhaustive.** It suppresses known-safe values; it does not guarantee the rest is safe.
- **Redacting in the report too aggressively.** The user needs to see enough of the match to judge it. Redact PHI digits, not context.
- **Silent allowlist application.** Always report the count of suppressed findings so users know the allowlist is working.
