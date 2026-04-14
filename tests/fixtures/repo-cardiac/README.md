# repo-cardiac

Cardiac data extraction scripts for QHS research studies.

## Scripts

- `extract_cohort.sql` — Extracts AFib patient cohort from Clarity. Run in BigQuery console or via bq CLI.
- `extract_labs.py` — Pulls BMP/CBC labs for a cohort. Requires cohort CSV in `sensitive/` with a `pat_mrn_id` column.

## Running

```bash
# SQL: paste extract_cohort.sql into BigQuery console or run:
bq query --nouse_legacy_sql < extract_cohort.sql

# Python:
source .venv/bin/activate
python extract_labs.py
```
