<!-- Sources section uses markdown blocks (### headings). All other sections use YAML. -->
# Team Configurations

## Team

name: "Hartwell Clinical Research"
members:
  - name: "Sarah Chen"
    role: "Lead Data Scientist"
  - name: "Marcus Webb"
    role: "Data Scientist"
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
**Path:** ../../tests/fixtures/repo-cardiac
**Type:** catalog

**Description:**
Cardiac outcomes scripts covering PAT_ENC-based cohort builds, CLARITY_ADT joins,
and CV medication histories.

**Usage:**
Primary source for cardiac and vascular endpoint studies. Scripts are well-maintained.
Prefer newer scripts — older ones predate the 2023 ADT schema migration.

---

## Refinement

mode: parallel-directories

## Integration

teamfabric_enabled: false
