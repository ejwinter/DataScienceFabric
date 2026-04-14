<!-- Sources section uses markdown blocks (### headings). All other sections use YAML. -->
# Team Configurations

## Team

name: "[TEAM_NAME]"
members: []
target_architecture: ""   # set via /configure-architecture (e.g., sql-python)

## Ingest

default_fidelity: structured

## Conventions

database_connection: bigquery_adc   # gcloud application-default credentials
table_naming: snake_case
column_naming: snake_case
preferred_languages:
  sql: BigQuery Standard SQL
  python: "3.11+"
  r: "4.x"
comment_style: inline

## Sources

<!-- Add sources via /configure sources. Each ### block is one registered source. -->

## Refinement

mode: parallel-directories   # or: git

## Integration

teamfabric_enabled: false
# teamfabric_path: ../QHS-Fabric
