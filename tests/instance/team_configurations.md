<!-- Sources section uses markdown blocks (### headings). All other sections use YAML. -->
# Team Configurations

## Team

name: "QHSFabric Test Instance"
members: []
target_architecture: sql-python

## Ingest

default_fidelity: structured

## Conventions

database_connection: bigquery_adc
table_naming: snake_case
column_naming: snake_case
preferred_languages:
  sql: BigQuery Standard SQL
  python: "3.11+"
  r: "4.x"
comment_style: inline

## Sources

### repo-cardiac
**Path:** ../../fixtures/repo-cardiac
**Type:** catalog

**Description:**
Cardiac outcomes scripts covering PAT_ENC-based cohort builds, CLARITY_ADT joins,
and CV medication histories.

**Usage:**
Primary source for cardiac and vascular endpoint studies. Scripts are well-maintained.
Prefer newer scripts — older ones predate the 2023 ADT schema migration.

---

### repo-clarity-utils
**Path:** ../../fixtures/repo-clarity-utils
**Type:** referenced-library

**Description:**
Shared SQL utilities: date spine construction, LOINC/RxNorm lookups, and common
Clarity join patterns called by scripts across other catalogs.

**Usage:**
Surface relevant utilities as supporting context in /adapt and /explain. Do not treat
as primary /find-similar hits — these are building blocks, not study scripts.

---

### clarity-data-dictionary
**Path:** ../../fixtures/clarity-data-dictionary
**Type:** datasource-docs

**Description:**
Internal markdown documentation of QHS Clarity tables and column meanings.

**Usage:**
Consult when a script references an unfamiliar table or column. Surface relevant table
docs when the user asks about data sources or access requirements. Never adapt content
from here — read-only reference only.

---

## Refinement

mode: parallel-directories

## Integration

teamfabric_enabled: false
