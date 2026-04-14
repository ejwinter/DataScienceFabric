# Cohort Summary Report Template

Used by `/build-report` when no template is specified. This is a starting point — edit or replace it in `.claude/report-templates/cohort-summary.md` to match your team's reporting standards.

## Sections to generate

### 1. Study header
- Study ID and IRB number (from `study.md`)
- Report generation date
- Study status

### 2. Cohort Summary
- Total patient count (from results)
- Study period (from specs)
- Demographics table: sex breakdown (N and %), median age

### 3. Key Findings
- Summary statistics polished from QC output in `qc/`
- If no QC scripts have been run: note it and recommend `/qc-review`

### 4. Data Outputs
- Table of files in `results/` with one-line descriptions (derived from extraction scripts)
- BigQuery tables if extraction scripts write to them (project.dataset.table format)

### 5. File Access
- For each delivered CSV/JSON: file path and instructions for access
- For each BigQuery table: project, dataset, table name, and how to query it

### 6. Notes
- High null rates or outliers flagged by QC
- Date coverage gaps
- Population scope notes from study specs
- Any ambiguities flagged during ingestion (from specs/)
