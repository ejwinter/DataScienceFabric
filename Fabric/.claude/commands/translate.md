# /translate

Translates a script into a target architecture. Reads the architecture definition from `standards/architectures/` and follows it. Produces one or more output files as defined by the architecture.

## Usage

```
/translate <script-path>
/translate <script-path> to <architecture-name>
/translate <script-path> --templatize
```

`--templatize` chains directly into `/templatize` behavior after translation: produces a Jinja2 template + YAML parameter file as part of the same operation.

## Behavior

### Step 1: Determine target architecture

If `to <architecture-name>` was given: look up `standards/architectures/<architecture-name>.md`. If the file does not exist: "Architecture `<name>` not found in `standards/architectures/`. Available architectures: [list files]. Proceeding with a different one or stopping?"

If no architecture was specified: read `team_configurations.md` for a `target_architecture:` field. If set, use that architecture. If not set and no architectures exist: "No target architecture configured. Run `/configure-architecture` to define one, or specify one with `to <name>`." Stop.

If multiple architectures exist and none is configured as default: "Which architecture? [list names]" Wait for answer.

### Step 2: Read the architecture definition

Read `standards/architectures/<name>.md` in full. This defines: what files to produce, how to separate data logic from orchestration, what languages to use, what conventions to follow, and what the output should look like.

### Step 3: Read the source script

Read the source script in full. Understand what it does: cohort criteria, data sources, output routing, hardcoded values.

### Step 4: Propose the translation

Before writing anything, present a summary:

```
Translating extract_cohort_adapted.sql → sql-python architecture.

Files I'll produce:
  studies/IRB-2025-0047/scripts/extract_cohort_adapted.sql   (rewritten as Jinja2 template)
  studies/IRB-2025-0047/scripts/extract_cohort_adapted.py    (new — thin Python wrapper)

Data logic staying in SQL:
  - Cohort WHERE criteria (ICD codes, date range)
  - All JOINs and CTEs

Moving to parameters ({{ placeholders }}):
  - start_date: "2022-01-01" (from script)
  - end_date: "2024-12-31" (from script)
  - project_id: (not found — will leave as placeholder)

New Python wrapper will:
  - Load params from extract_cohort_adapted.yaml
  - Render extract_cohort_adapted.sql via Jinja2
  - Execute against BigQuery
  - Write results to params["output_path"]

Proceed? (y/n)
```

Adjust the summary to match the actual architecture and actual script contents. Wait for confirmation.

### Step 5: Apply style guides

Before generating output, check `standards/style-guides/<language>.md` for each language in the output. If the file exists, read it and apply its rules to the generated code.

### Step 6: Write the output files

Write the translated files as specified in the architecture. Each output file gets a provenance header:

**SQL:**
```sql
-- Source: <original script path>
-- Adapted: <YYYY-MM-DD>
-- Study: <study id from original header, or focused study>
-- Changes: Translated to sql-python architecture; parameterized <list of parameters>
```

**Python:**
```python
# Source: <original script path>
# Adapted: <YYYY-MM-DD>
# Study: <study id>
# Changes: Translated to sql-python architecture — thin orchestration wrapper
```

Write all files to the same directory as the source script unless the source is outside `studies/` — in that case, ask which study to write to.

### Step 7: Report

List every file written with its path. If `--templatize` was requested, continue directly into templatize behavior (rewrite the SQL output file as a Jinja2 template — adding `{{ }}` placeholders for hardcoded values in-place — and generate a `.yaml` parameter file with defaults).

## Red flags — STOP

- Source file does not exist → "File not found: <path>"
- Architecture definition not found → say so, stop (see Step 1)
- User asks to run the translated script → refuse: "DSFabric doesn't run scripts."
- Script contains PHI write-path issues → flag before writing (check `fabric-irb.md`)
