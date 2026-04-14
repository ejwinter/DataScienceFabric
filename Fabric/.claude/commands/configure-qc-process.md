# /configure-qc-process

Define or update a QC process definition. Process definitions live in `standards/qc-processes/` and tell `/qc-review` what checks to perform, what thresholds to apply, and what the output should include.

## Usage

```
/configure-qc-process
/configure-qc-process <name>
```

## Behavior

### Step 1: Determine name and mode

If `<name>` given: check if `standards/qc-processes/<name>.md` exists.
- Exists → "Process `<name>` already exists. Edit it or create a new one? (edit/new)"
- Doesn't exist → proceed.

If no name: list existing processes. Ask: "Edit an existing process or create a new one? [list / new]"

### Step 2: Gather definition

Ask one at a time:

1. "What should this process be called? (e.g., `strict`, `quick`, `longitudinal`)"
2. "Describe the use case — when should this process be used instead of `default`?"
3. "For **categorical fields** — which analyses are required vs. recommended? (frequency distributions, chi-square drift, expected proportion comparisons)"
4. "For **numeric/continuous fields** — required vs. recommended? (descriptive stats, outlier detection, KS drift tests, range validation)"
5. "For **temporal fields** — required vs. recommended? (coverage verification, gap detection, volume trends)"
6. "What thresholds trigger warnings? (e.g., null rate > 30%, KS p-value < 0.05)"
7. "Should drift comparisons be made against a baseline? If so, what baseline?"
8. "What should the QC output look like? (pass/fail summary, field-by-field diagnostics, visualization recommendations)"

### Step 3: Confirm and write

```
Ready to write `standards/qc-processes/<name>.md`:

  Name: <name>
  Use case: <when to use>
  Categorical: <required / recommended checks>
  Numeric: <required / recommended checks>
  Temporal: <required / recommended checks>
  Thresholds: <list>
  Baseline: <comparison approach>
  Output: <format>

Write this QC process? (y/n)
```

Write to `standards/qc-processes/<name>.md` following the format of `default.md`.

Report: "Process `<name>` written to `standards/qc-processes/<name>.md`."

### Edit mode

Read current → ask what to change → apply → confirm → write.

## Red flags — STOP

- Name contains spaces → "Process names must be `kebab-case`."
- No checks defined for any field type → "A QC process with no checks defined won't do anything. Add checks for at least one field type."
