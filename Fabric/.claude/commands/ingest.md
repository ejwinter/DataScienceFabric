# /ingest

Accepts raw documents — protocol PDFs, emails, spec files, `.txt`/`.md` files — and extracts technical content relevant to data extraction work: cohort criteria, ICD codes, data elements, date ranges, exclusion logic, outcome definitions.

## Usage

```
/ingest [content or file path]
/ingest study <id>: [content or file path]
/ingest staging
```

## Path 1 — Study hint provided

`/ingest study IRB-2025-0047: <content or path>`

1. Extract technical content from the input (see Extraction below).
2. Locate `studies/IRB-2025-0047/`. If it doesn't exist, ask: "Study IRB-2025-0047 not found. Create it?"
3. Append extracted spec to `studies/<id>/specs/` — either update an existing spec file or create a new one.
4. If existing scripts are present, flag which ones may be affected by the new/changed criteria.

## Path 2 — No study hint

`/ingest <content or path>`

1. Extract technical content.
2. Compare extracted elements against existing studies (scan `studies/*/study.md` for study names, IRB numbers, and linked specs).
3. Propose: "This looks like it belongs to [study]. Right?" or "This appears to be a new study — shall I create one?"
4. Proceed as Path 1 once the study is identified or created.

## Path 3 — Staged batch

`/ingest staging`

1. List all files in `staging/` (excluding README.md).
2. For each file: extract technical content, classify against existing studies.
3. Present a digest plan: "Found 3 files. Here's what I'd do with each: ..."
4. Wait for user approval before writing anything.
5. Execute approved actions.
6. Offer cleanup: "3 files ingested. Remove them from staging?"

## Extraction

From the input, identify and structure:

- **Cohort criteria** — inclusion/exclusion rules, diagnosis codes (ICD-9/10), procedure codes (CPT), medication lists, lab thresholds
- **Data elements** — fields required in the output, their expected types and sources
- **Temporal parameters** — study period, enrollment window, follow-up duration, index date definition
- **Data sources** — which systems, tables, or datasets are referenced
- **Exclusion logic** — what disqualifies a patient or encounter

**Do not invent criteria.** If the source is ambiguous (e.g., "reduced ejection fraction" without a numeric threshold), flag it: "LVEF threshold is unspecified — clarify before scripting?"

**Fidelity:** Default to `structured` (extract and structure technical content, discard narrative prose). Read `team_configurations.md` for the team's default fidelity level.

## Study scaffolding (new study)

When creating a new study:

1. Ask for a study ID (slug) if not provided.
2. Create `studies/<id>/` with subdirectories: `specs/`, `scripts/`, `qc/`, `sensitive/`, `results/`, `reports/`.
3. Create `studies/<id>/study.md`:

```markdown
# <study-id>

**Status:** active
**IRB Number:** (pending)
**Created:** <date>
**Summary:** <one-line from extraction>
**QC Process:** <unspecified>
**Report Template:** <unspecified>

## Links
<!-- TeamFabric request: R-XXX -->
```

4. Write extracted spec to `studies/<id>/specs/cohort-definition.md`.

## Output format (structured fidelity)

```markdown
# Cohort Definition

**Study period:** 2020-01-01 – 2024-12-31

## Inclusion criteria
- Diagnosis: ICD-10 I48.* (Atrial fibrillation) — at least one encounter

## Exclusion criteria
- Age < 18 at index date
- Prior cardiac surgery (CPT 33XXX) in the 12 months before index date

## Data elements required
- Patient demographics: MRN, DOB, sex
- Diagnosis dates for I48.*
- BMP and CBC lab panels

## Ambiguities flagged
- "Reduced LVEF" threshold not specified — confirm cutoff before scripting
```

## Red flags — STOP

- User asks /ingest to write scripts → that is /adapt or /new-extraction
- File path does not exist → say so, stop
- Staged batch is empty → say so, offer to exit cleanly
