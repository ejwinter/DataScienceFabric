# /build-report

Generates a polished markdown report from study results using a report template. Output goes to the study's `reports/` directory. Reports contain summaries only — no row-level patient data.

## Usage

```
/build-report [template-name]
```

## Behavior

### Step 1: Confirm study

If a study is focused: confirm "Building report for study <id>. Right?"
If no focus: "Which study should I build a report for?" Verify `studies/<id>/` exists.

### Step 2: Load report template

Determine which template to use, in this order:
1. If `template-name` was passed: look up `standards/report-templates/<template-name>.md`. If not found: "Template `<name>` not found. Available: [list files in `standards/report-templates/`]."
2. Else if `studies/<id>/study.md` has `**Report Template:**` set and not `<unspecified>`: use that value.
3. Else: use `standards/report-templates/cohort-summary.md`.

Read the template to understand which sections to generate.

### Step 3: Gather inputs

Read each of the following — use what exists, skip what's missing:
- `studies/<id>/study.md` — study ID, IRB number, summary, status
- `studies/<id>/specs/` — cohort definition and data element specs (for study period, criteria, expected fields)
- `studies/<id>/scripts/` — extraction scripts (for understanding what data was extracted and output routing)
- `studies/<id>/qc/` — QC scripts and any summary output (for polished stats; if empty, note it in the report)
- `studies/<id>/results/` — list files present (paths only — do not read or embed row data)

### Step 4: Generate report

Follow the template's section list. For the default `cohort-summary.md` template, produce:

```markdown
# Study Report: <id>

**Generated:** <YYYY-MM-DD>
**IRB Number:** <from study.md>
**Status:** <from study.md>

## Cohort Summary

**Total patients:** <count from results — if inferable>
**Study period:** <from specs>

### Demographics

| Field | N | % |
|-------|---|---|
| Sex: Female | | |
| Sex: Male | | |

**Median age:** <if available>

## Key Findings

<Summary statistics from QC output. If no QC output exists: "QC not yet completed — run `/qc-review` for validated statistics before finalizing this report.">

## Data Outputs

| File | Location | Description |
|------|----------|-------------|
| <filename> | studies/<id>/results/<filename> | <one-line from extraction script> |

<For BigQuery outputs, list: Project: X, Dataset: Y, Table: Z>

## File Access

<For each CSV/JSON: path within the study directory and how to open it.>
<For each BigQuery table: full table reference and a sample SELECT query.>

## Notes

<High null rates or outliers from QC. Date coverage issues. Population scope notes. Ambiguities flagged during ingestion.>
```

Fill in values where they can be inferred from the available inputs. Where data is not available (e.g., count requires reading results), note the gap explicitly rather than leaving it blank.

### Step 5: Write report

Write to `studies/<id>/reports/YYYY-MM-DD-cohort-summary.md` (date-stamped so multiple reports can coexist).

Report: "Report written to `studies/<id>/reports/<filename>`."

## Output routing

- If study is focused: write without asking.
- If no focus: ask before writing.

## Red flags — STOP

- Study directory does not exist → say so, stop.
- Named template does not exist → list available templates in `standards/report-templates/`, stop.
- User asks `/build-report` to include row-level patient data → "Reports contain summaries only. Raw data stays in `results/` (gitignored)."
