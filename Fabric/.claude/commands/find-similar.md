# /find-similar

Scans all registered source repos AND the warehouse for scripts matching a description. Returns ranked results with summaries.

## Usage

```
/find-similar <description>
/find-similar <description> --repo <repo-name>
/find-similar <description> --warehouse-only
```

## Behavior

1. **Load source manifests** from the `## Sources` section of `team_configurations.md`:
   - Identify `catalog`-type sources — these are the primary search targets.
   - Exclude `referenced-library` and `datasource-docs` sources from primary search results.
   - Load the `**Usage:**` prose for each `catalog`-type source — apply as ranking and presentation guidance.
   - Load catalog index files (`catalog/*.md`) for each `catalog`-type source.
   - Load warehouse index if `warehouse/` exists.
2. **Search** — match the description against:
   - Script summaries in catalog index files
   - Script content (for repos with no index yet, skip and note: "repo-X not indexed — run /catalog refresh")
   - Warehouse script metadata
3. **Rank** results by relevance. Warehouse scripts rank higher than source repo scripts at equal relevance (they have been validated and promoted).
4. **Return** up to 10 results, each with:
   - File path
   - One-sentence summary of what the script does
   - Why it's relevant to the query
   - Whether it's from a source repo or the warehouse

## Output format

```
Found 4 results for "atrial fibrillation cohort extraction":

1. [warehouse] warehouse/cardiac/extract_afib_cohort.sql
   Extracts AFib patients (I48.*) with demographics. Validated across 3 studies.
   Relevant: exact ICD code match, demographic fields

2. [repo-cardiac] links/repo-cardiac/extract_cohort.sql
   Cardiac cohort extraction with AFib diagnosis filter and lab joins.
   Relevant: ICD-10 I48.*, date range filtering, similar output shape

3. [repo-legacy] links/repo-legacy/afib_patients_v3.sql
   Legacy AFib extraction, pre-2020 date handling.
   Relevant: same cohort criteria, older date logic may need updating

4. [repo-cardiac] links/repo-cardiac/extract_labs.py
   Lab extraction for cardiac cohorts — BMP and CBC panels.
   Relevant: BMP/CBC panels match your data element requirements
```

## Source type filtering

Only `catalog`-type sources appear in `/find-similar` results. Sources registered as
`referenced-library` or `datasource-docs` are intentionally excluded — they are not
study script sources. If all registered sources are non-catalog types, say:
"No catalog-type sources registered. Add a catalog source via `/configure sources`."

## Refinement awareness

If a study is focused, read its `study.md` (resolving `current` if round directories exist).
If the `## Iteration Log` table has more than one row, note it before displaying results:
"This study has been through <N> refinement rounds. Want context on what changed? (y/n)"
If yes: read the `## Refinement Notes` sections from all prior rounds' `study.md` files
and incorporate that context into how you frame the search and results.
If no: proceed normally.

## Catalog index format

Note: /find-similar synthesizes user-facing summaries from these terse entries — the output format above shows what the user sees, not raw catalog text.

Each `catalog/<name>.md` file contains one line per script, terse and agent-optimized:

```markdown
# repo-<name>

**Path:** ../repo-cardiac
**Last indexed:** 2026-04-12T00:00:00

## Scripts

extract_cohort.sql — ICD-10 I48.* AFib cohort 2020-2024; clarity.patient/pat_enc_dx/edg_current_icd10; out: MRN,DOB,sex,first_afib_date
extract_labs.py — BMP+CBC panels for cohort; src: BigQuery qhs-research-prod; in: sensitive/cohort_ids.csv; out: results/labs_extract.csv
```

## /catalog refresh (subset — index building)

When the user runs `/find-similar` and a repo has no catalog index or the index is stale, surface a reminder. The full `/catalog` command (Iteration 2) manages indexing; this command only reads.

## Red flags — STOP

- No repos registered → say so, point at /configure sources
- All registered repos are ✗ not found → say so, point at /configure sources
