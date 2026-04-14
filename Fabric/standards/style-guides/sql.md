# SQL Style Guide

Follow the [SQL Style Guide by Simon Holywell](https://www.sqlstyle.guide/) as the base standard.

**Key rules:**
- Keywords: UPPERCASE (`SELECT`, `FROM`, `WHERE`, `JOIN`, `GROUP BY`)
- Identifiers: `snake_case` for table aliases, column names, and CTE names
- Indentation: 4 spaces; align clauses with the keyword they belong to
- CTEs: preferred over subqueries; each CTE has a clear, descriptive name
- Aliases: always use `AS` keyword; table aliases should be short but meaningful (not single-letter)
- Line breaks: each column on its own line in SELECT; each JOIN condition on its own line
- Comments: inline `--` for field-level notes; block `/* */` for CTE-level documentation

**BigQuery specifics:**
- Use Standard SQL (not Legacy SQL)
- Qualify all column references with table alias when joining (`enc.patient_id` not `patient_id`)
- Prefer `SAFE_DIVIDE()` over `/` for ratio calculations
- Date arithmetic: use `DATE_ADD()` / `DATE_DIFF()` not `INTERVAL` arithmetic directly on timestamps

---
*Override this file to add team-specific rules or link to an internal SQL guide.*
