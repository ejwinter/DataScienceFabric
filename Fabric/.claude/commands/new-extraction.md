# /new-extraction

Guided wizard for building a new extraction script from scratch. Use when there is no existing script to adapt from — for adapting an existing script, use `/adapt` instead.

## Usage

```
/new-extraction
```

## Behavior

### Step 1: Confirm study

If a study is focused (`.focus` exists), read the `id:` field from `.focus` to get the study ID. Confirm: "Building new extraction for study <id>. Right?"

If no study is focused: "Which study is this extraction for?" Wait for the user to name one. Verify `studies/<id>/` exists. If not found, offer to create it or list available studies.

Check if the study is archived — if `study.md` shows `**Status:** archived`, warn: "Study <id> is archived. Continue anyway?"

Check `studies/<id>/study.md` for `**IRB Number:**`. If it shows `(pending)`, ask: "This study doesn't have an IRB number yet. Do you have one? (Enter it now or press Enter to continue with the working slug.)" If provided, write it to `study.md` before proceeding.

### Step 2: Load pattern-library

Load the `pattern-library` skill to read team conventions before generating any code.

### Step 3: Gather requirements

Ask these questions one at a time. Wait for each answer before asking the next.

1. "What data source or tables will this pull from?"
2. "What are the cohort criteria? (ICD/CPT codes, diagnoses, procedures, lab thresholds)"
3. "What output fields do you need?"
4. "What date range?"
5. "Any exclusion criteria?"

After all five: "Anything else I should know about this extraction?"

**After gathering requirements — load source context:**
- Read `team_configurations.md` for `referenced-library` sources. Scan their catalog
  indexes for utilities matching the data source or operation type named in the answers.
  Surface relevant utilities: "This utility already exists in repo-clarity-utils —
  consider using it: date_spine.sql — standard date spine construction."
- Read `team_configurations.md` for `datasource-docs` sources. If the named data source
  or tables appear in a datasource-docs index, load relevant entries and incorporate
  schema context into the structure proposal (Step 5). Apply each source's `**Usage:**`
  guidance for when and how to surface this context.

### Step 4: Find similar scripts

Run `/find-similar` using data source and cohort terms from the answers. Surface any matches: "Similar scripts found — I'll use these as structural reference: [list with paths]." If none found, note that and continue.

### Step 5: Propose structure

Before generating code, propose an outline:

```
Here's what I'd build:

Language: <SQL / Python / R — based on data source and team conventions>
Structure:
  1. <CTE or section name> — <what it does>
  2. <CTE or section name> — <what it does>
  ...

Output: <how the script routes its output>

Does this match what you need?
```

Wait for confirmation. If the user adjusts the outline, revise and re-confirm before generating.

### Step 6: Generate

Generate the script applying conventions from `pattern-library`.

**Provenance header (SQL):**
```sql
-- Source: new
-- Adapted: <YYYY-MM-DD>
-- Study: <study-id>
-- Changes: new — <one-line description of purpose>
```

**Provenance header (Python/R):**
```python
# Source: new
# Adapted: <YYYY-MM-DD>
# Study: <study-id>
# Changes: new — <one-line description of purpose>
```

If the script reads from `sensitive/`, add to the provenance header:
```sql
-- PHI-input: studies/<id>/sensitive/<expected-filename>
```

Check `fabric-irb.md` rules before finalizing — flag PHI write-path issues or scope concerns.

### Step 7: Write

Write to `studies/<id>/scripts/<filename>`. Use a descriptive filename based on what the script does (e.g., `extract_diabetes_cohort.sql`). Confirm what was written and where.

## Red flags — STOP

- User asks `/new-extraction` to run the script → refuse: "DSFabric doesn't run scripts. See the study's README for execution instructions."
- Cohort criteria are ambiguous (e.g., "reduced ejection fraction" without a numeric threshold) → flag: "<criterion> is unspecified — clarify before generating?"
- Study is archived and user confirms continuing → proceed but note in provenance: `# Note: generated for archived study <id>`
