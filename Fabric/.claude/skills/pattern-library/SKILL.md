# pattern-library

Distills team coding conventions into a compact internal summary for use during script generation. Invoked by `/new-extraction` and `/adapt` before generating code.

## When to load

Load this skill when generating a new script or making substantial changes to an existing one. Not needed for minor edits or read-only operations.

## Input sources

Read in this order. Stop when you have enough signal; do not read all sources if the summary is already clear.

1. **`exemplars.md`** (instance root) — read all entries. `label: good` entries show patterns to follow; `label: poor` entries show patterns to avoid. The `teaches:` and `prevents:` fields carry the reasoning. If `exemplars.md` does not exist, skip.

2. **`team_configurations.md` conventions section** — read the `## Conventions` block for database connection method, naming conventions, preferred languages.

3. **`standards/style-guides/<language>.md`** — read the style guide for the language being generated (sql.md, python.md, r.md). If the file does not exist for that language, skip.

4. **`warehouse/` scripts** — scan for scripts in the relevant domain. Read up to 3 recently modified scripts as pattern examples. Do not read all warehouse scripts — sample for convention signal only.

5. **Source repos with `Patterns: include`** — for each repo where `catalog/<repo-name>.md` header contains `**Patterns:** include`, read up to 2 representative scripts from that repo.

## Output

Produce a compact internal summary. Do not display it to the user. Use it to inform code generation. Format:

```
Connection: <how this team connects — e.g., BigQuery ADC via google.cloud.bigquery>
Aliases: <common table aliases — e.g., pat for patient, enc for encounter>
Dates: <date functions and filter patterns — e.g., DATE() casts, BETWEEN for ranges>
Naming: <conventions — e.g., snake_case fields, _cohort suffix for cohort CTEs>
Output: <how scripts route output — e.g., results/ for CSVs, SELECT for SQL>
Avoid: <anti-patterns from poor exemplars, one line each>
```

## Apply to generated code

Use this summary as a style contract when generating scripts. Every convention in the summary is a concrete code choice — apply it directly. The goal is output that looks like the team wrote it, not generic AI-generated code.
