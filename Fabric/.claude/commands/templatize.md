# /templatize

Analyzes a script for hardcoded values that should become parameters. Produces a Jinja2 template (`.j2` suffix appended) and a YAML parameter file with defaults drawn from the original script.

## Usage

```
/templatize <script-path>
```

## Behavior

### Step 1: Read the script

Read the source file in full. Identify all hardcoded values that are candidates for parameterization:

**Always parameterize:**
- Date ranges (start/end dates hardcoded as string literals)
- Project IDs and dataset names (BigQuery project/dataset strings)
- Output file paths hardcoded as string literals

**Parameterize if present:**
- ICD/CPT/LOINC code lists (when hardcoded inline rather than in a reference table)
- Cohort size limits (TOP N, LIMIT N)
- Threshold values (numeric cutoffs for lab values, age ranges)
- Study-specific identifiers (slugs, cohort names used as filter values)

**Do not parameterize:**
- SQL keywords and structure
- Column names and table names
- JOIN conditions (these are data logic, not parameters)
- Comments and headers

### Step 2: Propose parameterization

Present the proposed changes before writing anything:

```
Parameterization plan for extract_cohort_adapted.sql:

  {{ start_date }}        "2022-01-01"   (line 14: WHERE contact_date >= '2022-01-01')
  {{ end_date }}          "2024-12-31"   (line 14: WHERE contact_date <= '2024-12-31')
  {{ project_id }}        (not found — you'll need to fill this in)
  {{ dataset }}           (not found — you'll need to fill this in)

Output files:
  studies/IRB-2025-0047/scripts/extract_cohort_adapted.sql.j2   (Jinja2 template)
  studies/IRB-2025-0047/scripts/extract_cohort_adapted.yaml      (parameter defaults)

Proceed? (y/n)
```

Wait for confirmation. The user can adjust which values to parameterize before proceeding.

### Step 3: Generate Jinja2 template

Replace all identified hardcoded values with `{{ variable_name }}` placeholders. Use descriptive names (`start_date` not `param1`). Preserve all formatting, indentation, and comments from the original.

Add a note to the provenance header:

**SQL:**
```sql
-- Templatized: <YYYY-MM-DD>
-- Parameters: start_date, end_date, project_id, dataset (see extract_cohort_adapted.yaml)
```

**Python:**
```python
# Templatized: <YYYY-MM-DD>
# Parameters: see extract_cohort_adapted.yaml
```

### Step 4: Generate YAML parameter file

Write a YAML file with one key per placeholder. Use the original hardcoded value as the default. For placeholders with no found default, leave a comment indicating it must be filled in:

```yaml
# Parameters for extract_cohort_adapted.sql
# Generated: 2026-04-13
# Edit these values for each study run.

start_date: "2022-01-01"
end_date: "2024-12-31"
project_id: ""     # TODO: set your BigQuery project ID
dataset: ""        # TODO: set your BigQuery dataset name
output_path: "results/cohort_output.csv"
```

### Step 5: Write files

Write the Jinja2 template to the original filename (in-place rewrite). Exception: if the original file was NOT produced by `/translate` (i.e., it does not already contain `{{ }}` placeholders and is a plain script), write a `.j2` sibling alongside the original instead of overwriting it — so the user keeps the un-templatized original as a reference.

Write the YAML parameter file with the same base name as the source script and a `.yaml` extension.

Report what was written.

## Red flags — STOP

- Source file does not exist → "File not found: <path>"
- Script has no identifiable hardcoded parameters → "No parameterization candidates found. This script may already be clean, or it may use external config. Nothing to do."
