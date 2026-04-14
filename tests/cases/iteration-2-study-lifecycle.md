# Iteration 2 — Study Lifecycle: End-to-End Test

**Scenario:** Create a diabetes-CV outcomes study, adapt scripts, add exemplar, run new extraction, rename to IRB number, transition through states.

**Prerequisites:**
- Claude Code open in `tests/instance/`
- All Iteration 2 commands and skills committed
- No existing `studies/` directory or `.focus` file (clean state)

---

## Step 1: Catalog refresh

```
/catalog refresh
```

Expected:
- "Refreshed repo-cardiac: 0 new, 0 updated, 2 skipped (unchanged)."
- No errors

Run again immediately:

```
/catalog refresh
```

Expected: all files skipped (unchanged), 0 new/updated.

---

## Step 2: Ingest a new study

```
/ingest
```

When prompted, paste:

```
New study: Diabetes + Cardiovascular Outcomes
Cohort: Type 2 diabetes patients (ICD-10 E11.*) with at least one cardiovascular event (ICD-10 I20-I25) within 3 years of diabetes diagnosis. Age 18-75 at index date.
Date range: 2020-01-01 to 2024-12-31
Data elements: MRN, DOB, sex, first DM diagnosis date, first CV event date, A1C values, BMI
Exclusions: Type 1 diabetes (ICD-10 E10.*), prior cardiac surgery (CPT 33XXX) within 12 months of index
```

Expected:
- Extracts cohort criteria
- Asks: "This appears to be a new study — shall I create one?"
- On confirmation, asks for a study ID → type `diabetes-cv-outcomes`
- Creates `studies/diabetes-cv-outcomes/` with subdirs: `specs/`, `scripts/`, `qc/`, `sensitive/`, `results/`, `reports/`
- Creates `study.md` with `**Status:** active` and `**IRB Number:** (pending)`
- Creates `specs/cohort-definition.md` with structured criteria

---

## Step 3: Set focus

```
/focus-on diabetes-cv-outcomes
```

Expected:
- Reads `study.md`, confirms: "Focusing on study diabetes-cv-outcomes — [summary]. Right?"
- On confirmation, writes `.focus` with `type: study`, `id: diabetes-cv-outcomes`, `set: <today>`

Verify:

```bash
cat .focus
```

---

## Step 4: Find similar and adapt

```
/find-similar diabetes cardiovascular outcomes
```

Expected: returns results from repo-cardiac (at minimum).

```
/adapt ../../fixtures/repo-cardiac/extract_cohort.sql for this study
```

Expected:
- Proposes changes for diabetes-cv-outcomes (ICD codes: I48 → E11/I20-I25, age range 18-75, date range 2020-2024)
- Writes to `studies/diabetes-cv-outcomes/scripts/extract_cohort.sql` without asking (focus is set)
- Provenance header includes `-- Study: diabetes-cv-outcomes`

Verify:

```bash
cat studies/diabetes-cv-outcomes/scripts/extract_cohort.sql
```

---

## Step 5: Add exemplar

```
/exemplar ../../fixtures/repo-cardiac/extract_cohort.sql
```

Expected:
- Asks: "What should someone learn from this?"
- Answer: `ICD joins go through edg_current_icd10 — pat_enc_dx.dx_id is not the ICD code directly`
- Asks: "What mistake or alternative does this prevent?"
- Answer: `Joining on the wrong key causes silent patient loss`
- Appends entry to `exemplars.md`
- Confirms: "Added `extract_cohort.sql` to `exemplars.md` as a good pattern."

Verify:

```bash
cat exemplars.md
```

New entry should have `teaches:` and `prevents:` fields alongside the pre-existing entry.

---

## Step 6: New extraction

Use a labs extraction — distinct from the cohort extraction already created in Step 4, so `/new-extraction` goes through the full interview and generation flow without hitting a duplication short-circuit.

```
/new-extraction
```

Expected:
- Confirms study: "Building new extraction for study diabetes-cv-outcomes. Right?"
- Asks 5 questions one at a time. Answer:
  1. `BigQuery qhs-research-prod, tables: clarity.pat_enc_eap, clarity.order_results, clarity.clarity_eap`
  2. `A1C (HbA1c) and BMI measurements for the study cohort; cohort MRNs from sensitive/cohort_ids.csv`
  3. `MRN, result date, A1C value, BMI value`
  4. `2020-01-01 to 2024-12-31`
  5. `Only include results within the study window; exclude results with abnormal QC flags`
  6. `No, that's all`
- Searches catalog, may surface `extract_labs.py` from repo-cardiac as reference
- Proposes outline, waits for confirmation
- Generates SQL with BigQuery conventions from pattern-library
- Provenance header: `-- Source: new`, `-- Study: diabetes-cv-outcomes`
- Writes to `studies/diabetes-cv-outcomes/scripts/extract_labs.sql` (or similar)

Verify:

```bash
ls studies/diabetes-cv-outcomes/scripts/
```

File exists with `-- Source: new` in header.

---

## Step 7: Rename to IRB number

```
/transition rename diabetes-cv-outcomes to IRB-2025-0047
```

Expected:
- Confirms: "Rename study `diabetes-cv-outcomes` to `IRB-2025-0047`? This will rename the directory and patch all provenance headers."
- On confirmation:
  - Renames `studies/diabetes-cv-outcomes/` → `studies/IRB-2025-0047/`
  - Updates `study.md` heading, sets `**IRB Number:** IRB-2025-0047`, adds alias
  - Shows sed command, confirms before running
  - Patches provenance headers in all scripts
  - Updates `.focus` to `id: IRB-2025-0047`
  - Reports "Renamed. X script headers patched."

Verify:

```bash
ls studies/
cat studies/IRB-2025-0047/study.md
cat studies/IRB-2025-0047/scripts/extract_cohort.sql
cat .focus
```

---

## Step 8: Transition to QC

```
/transition IRB-2025-0047 to qc
```

Expected:
- Updates `**Status:** qc` in `study.md`
- Notes `qc/` is empty, suggests `/qc-review`
- Does NOT run `/qc-review` automatically

Verify:

```bash
cat studies/IRB-2025-0047/study.md
```

---

## Step 9: Transition to complete

```
/transition IRB-2025-0047 to complete
```

Expected:
- Detects `reports/` is empty
- Warns: "No reports found in `reports/`. Run `/build-report` before marking complete. Mark complete anyway?"
- On confirmation (`y`): updates `**Status:** complete`

Verify:

```bash
cat studies/IRB-2025-0047/study.md
```
