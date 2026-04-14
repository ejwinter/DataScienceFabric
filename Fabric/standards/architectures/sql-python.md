# Architecture: sql-python

**Name:** sql-python
**Description:** SQL for data logic; thin Python wrapper for orchestration and output routing.

## Target Structure

A script translated to this architecture produces two files:

1. **`<name>.sql`** — contains all data logic: cohort criteria, joins, filters, aggregations. No Python. No hardcoded paths. Parameterized with Jinja2 `{{ variable }}` placeholders for values that change per study (date ranges, project IDs, cohort criteria).

2. **`<name>.py`** — thin Python orchestration wrapper that:
   - Loads parameters from `<name>.yaml` (or accepts them as CLI arguments)
   - Renders the Jinja2 template in `<name>.sql`
   - Executes the rendered SQL against BigQuery (or another configured backend)
   - Writes results to the output path specified in parameters

**No data logic belongs in the Python file.** The Python file's only job is: load params → render SQL → run → write output.

## Language Standards

- **SQL:** BigQuery Standard SQL. Follow `.claude/style-guides/sql.md`.
- **Python:** 3.11+. Follow `.claude/style-guides/python.md`. Use `google-cloud-bigquery` + `jinja2`.

## Data Logic Separation Rules

- All `WHERE`, `JOIN`, `GROUP BY`, and `HAVING` logic lives in `.sql`
- Date ranges, cohort criteria, and ICD/CPT code lists are Jinja2 parameters in `.sql`
- The Python file contains no SQL strings except the call to `jinja2.Template.render()`
- The Python file contains no cohort logic

## Conventions

- Parameters file: `<name>.yaml` — YAML, one key per Jinja2 placeholder
- SQL template: `<name>.sql` — valid SQL when all `{{ }}` placeholders are filled
- Python wrapper: `<name>.py` — reads `<name>.yaml`, renders `<name>.sql`, executes, saves result
- Naming: use the same base name for all three files (e.g., `extract_cohort.sql`, `extract_cohort.py`, `extract_cohort.yaml`)

## Promotion Criteria

A script is promotion-ready for this architecture when ALL of the following are true:

1. Both `.sql` and `.py` files exist with the same base name
2. The `.sql` file uses Jinja2 placeholders for all study-specific values (date ranges, project IDs, cohort criteria) — no hardcoded values
3. A `.yaml` parameter file exists with defaults for all Jinja2 placeholders
4. Both files have a valid provenance header
5. The Python file contains no data logic (no SQL `WHERE`/`JOIN` conditions)
6. The Python file loads parameters from the YAML file — no hardcoded parameter values

## Example Output Structure

```
studies/IRB-2025-0047/scripts/
├── extract_cohort.sql       # data logic with {{ start_date }}, {{ end_date }}, etc.
├── extract_cohort.py        # thin wrapper: load yaml → render sql → run → write
└── extract_cohort.yaml      # start_date: "2020-01-01", end_date: "2024-12-31", ...
```

## Example SQL Template (fragment)

```sql
-- Source: warehouse/cardiac/extract_cohort.sql
-- Adapted: {{ adapted_date }}
-- Study: {{ study_id }}
-- Changes: Translated to sql-python architecture; parameterized date range and project

SELECT
    enc.pat_enc_csn_id,
    enc.pat_id,
    enc.contact_date
FROM
    `{{ project_id }}.{{ dataset }}.pat_enc` AS enc
WHERE
    enc.contact_date BETWEEN '{{ start_date }}' AND '{{ end_date }}'
```

## Example Python Wrapper (fragment)

```python
# Source: warehouse/cardiac/extract_cohort.sql
# Adapted: 2026-04-13
# Study: IRB-2025-0047
# Changes: Translated to sql-python architecture

import yaml
from jinja2 import Template
from google.cloud import bigquery
from pathlib import Path

def main():
    params = yaml.safe_load(Path("extract_cohort.yaml").read_text())
    sql_template = Path("extract_cohort.sql").read_text()
    sql = Template(sql_template).render(**params)
    client = bigquery.Client()
    results = client.query(sql).to_dataframe()
    output_path = Path(params["output_path"])
    output_path.parent.mkdir(parents=True, exist_ok=True)
    results.to_csv(output_path, index=False)
    print(f"Written {len(results)} rows to {output_path}")

if __name__ == "__main__":
    main()
```
