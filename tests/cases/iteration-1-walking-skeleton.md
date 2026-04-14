# Iteration 1 — Walking Skeleton: End-to-End Test

**Scenario:** New AFib study — ingest a protocol, find similar scripts, adapt one.

**Prerequisites:**
- Claude Code open in `tests/instance/`
- `.claude` symlink resolves to `../../Fabric/.claude/`
- `catalog/repo-cardiac.md` present

---

## Step 1: Verify session greeting

Open Claude Code in `tests/instance/`. Expected greeting:

```
DataDeliveryFabric — TestFabric
Focus:    none — use /focus-on to set one
Sources:  1 repo registered
Catalog:  repo-cardiac ✓
```

If greeting doesn't appear: check that `.claude` symlink resolves and `CLAUDE.md` @imports are loading.

---

## Step 2: Ingest a protocol

```
/ingest Patients with new-onset atrial fibrillation (ICD-10 I48.0, I48.1, I48.2) diagnosed 2022-2024. Need demographics (MRN, DOB, sex), all AFib encounter dates, and BMP/CBC labs. Exclude patients under 18 and those with prior cardiac surgery.
```

Expected:
- Creates `studies/afib-2022/` (or prompts for study ID)
- Writes structured spec to `studies/afib-2022/specs/cohort-definition.md`

---

## Step 3: Find similar scripts

```
/find-similar atrial fibrillation cohort with labs
```

Expected:
- Returns `extract_cohort.sql` and `extract_labs.py` from repo-cardiac
- Includes summaries and relevance notes for each

---

## Step 4: Adapt a script

```
/adapt ../../fixtures/repo-cardiac/extract_cohort.sql for this study
```

Expected:
- Proposes changes based on study specs
- Waits for confirmation before writing
- Writes adapted script to `studies/<id>/scripts/extract_cohort.sql` with provenance header

---

## Step 5: Verify output

```bash
cat studies/afib-2022/scripts/extract_cohort.sql
```

Check:
- Provenance header present (`-- Source:`, `-- Study:`)
- Date range updated to 2022–2024
- Age exclusion (under 18) added
- No writes to `../../fixtures/repo-cardiac/`
