# R Style Guide

Follow the [tidyverse style guide](https://style.tidyverse.org/) for all R scripts.

**Key rules:**
- Naming: `snake_case` for variables and function names; `.` in names is discouraged
- Pipes: use `|>` (native pipe, R 4.1+) or `%>%` (magrittr) consistently within a project
- Spacing: spaces around all operators (`=`, `<-`, `+`, etc.) and after commas
- Assignment: use `<-` for assignment (not `=` at top level)
- Line length: 80 characters max
- Package loading: `library()` calls at the top of the script, not inline

**Team additions:**
- Prefer `dplyr` for data manipulation over base R equivalents
- BigQuery connections: use `bigrquery::bq_table_download()` or `DBI` + `bigrquery` backend
- Output: write CSV results with `readr::write_csv()`, not `write.csv()` (preserves UTF-8, no row names by default)

---
*Override this file to add team-specific rules or link to an internal R guide.*
