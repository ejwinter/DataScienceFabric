# /qc-review

Examines a study's extraction results and either generates concrete QC scripts (results mode) or produces a speculative preview (speculative mode). Uses a QC process definition to determine which analyses apply.

## Usage

```
/qc-review [process-name]
```

## Behavior

### Step 1: Confirm study

If a study is focused (`.focus` exists): read the `id:` field, confirm: "Running QC review for study <id>. Right?"
If no focus: "Which study should I run QC for?" Verify `studies/<id>/` exists.

### Step 2: Load QC process

Determine which process to use, in this order:
1. If `process-name` was passed: look up `standards/qc-processes/<process-name>.md`. If not found: "QC process `<name>` not found. Available: [list files in `standards/qc-processes/`]."
2. Else if `studies/<id>/study.md` has `**QC Process:**` set and not `<unspecified>`: use that value.
3. Else: use `standards/qc-processes/default.md`.

Read the process definition to understand required vs. recommended checks and warning thresholds.

### Step 3: Detect mode

Check `studies/<id>/results/` for CSV or JSON files. Also check the study's extraction scripts for BigQuery table names referenced in output sections.

- **CSV or JSON files found in `results/`** → results mode
- **BigQuery table name identified in extraction scripts** → results mode (note: actual data read requires running the referenced queries; generate SQL QC queries instead)
- **Neither** → speculative mode

If both CSV/JSON files and a BigQuery table reference are found, prefer local CSV/JSON (results mode with file read).

If speculative mode: "No results found in `studies/<id>/results/`. Running in speculative mode — I'll preview what QC would look like based on the extraction scripts. No files will be written."

### Step 4 (results mode): Profile the data

For local CSV/JSON files: read them to determine column names, inferred types, sample values, and null counts.

For BigQuery: read extraction script output sections to identify table names and column definitions. Note that actual profiling requires running queries against those tables.

### Step 5: Generate field-level QC plan

For each field, apply the relevant analysis from the QC process definition:

**Categorical fields** (string, low cardinality — ICD codes, sex, race, status):
- Frequency distribution and proportions
- Unexpected value detection
- Chi-square drift test against baseline (recommended — only if a prior baseline exists in `results/`)

**Numeric / continuous fields** (numbers, counts, measurements):
- Descriptive statistics: count, mean, median, SD, min, max, quartiles
- IQR outlier detection: Q1 − 1.5×IQR and Q3 + 1.5×IQR bounds
- Z-score outlier detection: |z| > 3
- Range validation against process-defined clinical bounds

**Date / temporal fields** (dates, timestamps):
- Coverage: min date, max date, % within study period
- Gap detection: months with zero records when adjacent months have records
- Monthly trend: record counts by month

**Identifier fields** (MRN, patient ID, encounter ID):
- Count vs. count distinct (uniqueness)
- Total distinct count (cardinality)

**Free text / other fields:**
- Null/missing rate
- Length distribution: min, max, median

### Step 6: Search for existing QC scripts

Search `catalog/` entries and `warehouse/` for existing QC scripts that match these field types or data domain. Look for catalog entries or warehouse scripts whose name or description contains 'qc', 'quality', or any of the detected field names or data domain terms (e.g., 'cardiac', 'labs'). Surface any matches: "Found existing QC script for lab value outlier detection — adapting it as a base."

### Step 7 (results mode): Write QC scripts

Write QC scripts to `studies/<id>/qc/`. Follow team language conventions (BigQuery SQL for table-based results, Python for CSV/JSON — check `team_configurations.md`).

Each script gets a provenance header:
```sql
-- Source: new (qc-review)
-- Adapted: <YYYY-MM-DD>
-- Study: <id>
-- Changes: new — QC analysis for <field or domain>
```

QC scripts produce aggregate statistics, counts, and pass/fail flags. Raw failing rows (if any) go to `results/`, not `qc/`.

Report: "Wrote N QC script(s) to `studies/<id>/qc/`."

### Step 7 (speculative mode): Print preview

```
Speculative QC preview for study <id>
(No results found — this shows what QC would look like once results are available.)

Expected fields (from extraction script):
- <field_name> (<inferred type>) → <recommended checks from process definition>
- ...

QC process: <process name>
Required checks: <list>
Recommended checks: <list>

Run `/qc-review` again after placing results in `studies/<id>/results/` to generate actual QC scripts.
```

## Output routing

- Results mode: writes QC scripts to `studies/<id>/qc/`. If no focus set, ask first.
- Speculative mode: prints to chat only. No files written.

## Red flags — STOP

- Study directory does not exist → say so, stop.
- Named QC process file does not exist → list available processes, stop.
- User asks `/qc-review` to run the QC scripts → "DSFabric doesn't run scripts. Run the QC scripts directly or see the study README."
