# /configure-conventions

Update the conventions section of `team_configurations.md`. Conventions define team coding standards — naming patterns, preferred languages, comment style, and output formats. The `pattern-library` skill reads these alongside observed source repo patterns.

## Usage

```
/configure-conventions
```

## Behavior

### Step 1: Read current conventions

Read `team_configurations.md`. Find and display the `## Conventions` section:

```
Current conventions in team_configurations.md:

  database_connection: bigquery_adc
  table_naming: snake_case
  column_naming: snake_case
  preferred_languages:
    sql: BigQuery Standard SQL
    python: "3.11+"
    r: "4.x"
  comment_style: inline

What would you like to change? (or 'cancel' to exit)
```

### Step 2: Apply changes

Wait for the user's answer. Apply the requested changes to the YAML structure. Changes can include:
- Updating an existing field value
- Adding a new field
- Removing a field
- Adding or updating an entry in `preferred_languages`

### Step 3: Confirm and write

Show the updated section:

```
Updated conventions:

  database_connection: bigquery_adc
  table_naming: snake_case
  column_naming: snake_case
  preferred_languages:
    sql: BigQuery Standard SQL
    python: "3.11+"
    r: "4.x"
    sas: "SAS 9.4"       ← added
  comment_style: block   ← changed

Write these changes to team_configurations.md? (y/n)
```

On confirmation: read the full `team_configurations.md`, replace the `## Conventions` section content with the updated YAML, write the file back. Preserve all other sections unchanged.

Warn if the file doesn't have a `## Conventions` section: "No Conventions section found in `team_configurations.md`. Add one? (y/n)" — if yes, append it.

Report: "Conventions updated in `team_configurations.md`."

## Notes

- Changes affect `pattern-library`, `/adapt`, `/new-extraction`, and `/translate` — all of which read conventions to guide code generation.
- `team_configurations.md` is a YAML file. Maintain valid YAML syntax when editing.

## Red flags — STOP

- Resulting YAML would be invalid → do not write; report the syntax issue and ask the user to clarify.
