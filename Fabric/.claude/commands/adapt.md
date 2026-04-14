# /adapt

Takes an existing script and adapts it for new conditions. Produces an adapted script with a provenance header, written to the focused study's scripts/ directory.

## Usage

```
/adapt <file-path> [for <description>]
/adapt <file-path> for study <id>
```

## Behavior

1. **Read the source script** in full.
2. **Understand what needs to change** — infer from the description and/or the focused study's specs in `studies/<id>/specs/`. Ask if intent is unclear.
3. **Walk through proposed changes and surface utilities** — list what will change, check referenced-library sources, then ask for confirmation:

   a. List proposed changes:
   ```
   I'll adapt extract_cohort.sql for study cardiac-afib-2025. Proposed changes:
   - Update date range from 2020-2024 to 2022-2024 (study period from specs)
   - Add age exclusion (age < 18 at index date) — not in original
   - Keep ICD-10 I48.* filter unchanged
   ```

   b. **Check referenced-library sources** — Read `team_configurations.md` and identify any
   sources of type `referenced-library`. For each, read its `catalog/<name>.md` index.
   Scan index entries for utilities relevant to this adaptation (matching data source,
   table names, or operation type). If relevant utilities are found, include them in the
   pre-confirmation briefing:
   ```
   Supporting utilities available in repo-clarity-utils:
   - date_spine.sql — standard date spine; consider using instead of an inline CTE
   - loinc_lookup.sql — LOINC/RxNorm normalization; relevant if labs are involved
   ```
   Apply the source's `**Usage:**` guidance when deciding what to surface. If no relevant
   utilities found, omit this section silently.

   c. Ask once for confirmation: `Ready to generate? (y/n)`

4. **Wait for confirmation.**
5. **Generate the adapted script** with:
   - Provenance header (see fabric-core.md)
   - All proposed changes applied
   - Comments on significant changes inline
6. **Write to** `studies/<focused-study>/scripts/<filename>` — use the source filename unless a name conflict exists, in which case ask.
7. **Confirm** what was written and where.

## Output routing

- If a study is focused: write to `studies/<focused-study>/scripts/` without asking.
- If no study is focused: ask "Which study should I write this to?" before generating.

## Provenance header format

SQL:
```sql
-- Source: ../../fixtures/repo-cardiac/extract_cohort.sql
-- Adapted: 2026-04-11
-- Study: cardiac-afib-2025
-- Changes: Updated date range to 2022-2024; added age < 18 exclusion
```

Python:
```python
# Source: ../../fixtures/repo-cardiac/extract_labs.py
# Adapted: 2026-04-11
# Study: cardiac-afib-2025
# Changes: Parameterized project_id and dataset from connections.yaml
```

## Style guides

If `standards/style-guides/<language>.md` exists for the target language, apply it to the adapted output.

## PHI write-path check

Before writing, check if the adapted script writes output to a committed location (`reports/`, `qc/`, repo root). If so, warn: "This script writes to [path], which is committed. PHI outputs should go to results/ instead. Adjust the output path?"

## Refinement awareness

If a study is focused, resolve `current` to find the active round. Read the focused
study's `study.md`. If the `## Iteration Log` table has more than one row, surface:
"This study has been through <N> refinement rounds. Want context on what changed? (y/n)"
If yes: load `## Refinement Notes` from prior rounds and use them to inform the
adaptation — e.g., if refinement notes say "endpoint redefined to exclude NYHA class I",
flag any places in the script that encode the old endpoint.

## Red flags — STOP

- Source file does not exist → say so, stop
- User asks /adapt to run the script → refuse, point at the study's README for execution
- Proposed changes would alter the patient population scope in a way that could affect IRB compliance → flag before proceeding (see fabric-irb.md)
