# /catalog

Displays and refreshes the index of registered source repos.

## Usage

```
/catalog                              → display current catalog
/catalog refresh                      → re-index all registered repos
/catalog refresh <repo-name>          → re-index a specific repo
/catalog refresh --describe           → re-index and regenerate descriptions (expensive)
```

## Display

Read all `catalog/*.md` files. To determine each source's type, cross-reference the source name against the `## Sources` blocks in `team_configurations.md` — use the `**Type:**` field from there. Fall back to `catalog` type if the source is not found in `team_configurations.md`. Group and display by source type:

````
Script catalogs (catalog):
  repo-cardiac  ../../fixtures/repo-cardiac  [last indexed: 2026-04-12]
    extract_cohort.sql — ICD-10 I48.* AFib cohort ...
    ...

Referenced libraries (referenced-library):
  repo-clarity-utils  ../../fixtures/repo-clarity-utils  [last indexed: 2026-04-12]
    date_spine.sql — ...

Reference docs (datasource-docs):
  clarity-data-dictionary  ../../fixtures/clarity-data-dictionary  [last indexed: 2026-04-12]
    pat_enc.md — ...
````

If no catalog files exist: "No catalog entries found. Run `/catalog refresh` to index registered repos."

## Refresh

1. Read `team_configurations.md`. Parse the `## Sources` section: each `###` subsection is one registered source. Extract:
   - Name: the `###` heading text
   - Path: value of `**Path:**` line
   - Type: value of `**Type:**` line (default: `catalog` if absent) (from `team_configurations.md` — not to be confused with the per-repo `**Type:**` config in `catalog/<name>.md` headers, which controls indexing behavior)
   - Description and Usage: prose blocks following the labeled headings
   Only process sources of type `catalog` and `referenced-library` as script inventories through the main loop (step 2a–2f). Sources of type `datasource-docs` are indexed as a reference corpus through a separate path (step 2g) — record them separately in the catalog entry with a `**Source-type:** datasource-docs` header line (distinct from the per-repo indexing `**Type:**` field).
2. For each target repo (all, or the named one):
   a. If `catalog/<repo-name>.md` does not exist, create it with empty Scripts section.
   b. Read `**Path:**` from the catalog entry header.
   c. Read optional config from the header: `**Type:**`, `**Depth:**`, `**Exclude:**`, `**Patterns:**`.
   d. List files in the repo directory. Apply `Depth:` (max directory levels) and `Exclude:` (glob patterns to skip) if set.
   e. For each file:
      - Compare file mtime to `**Last indexed:**` timestamp.
      - If mtime is older or equal: skip (count as "skipped").
      - If mtime is newer or file is new: update the entry.
        - Without `--describe`: write/update the filename line, carry forward existing description if present.
        - With `--describe`: read file content, generate a terse one-line description.
   f. Near-duplicate clustering: if `**Type:** working-directory` is set and the same filename appears in multiple subdirectories, group into one entry:
      ```
      extract_cohort.sql (7 copies, newest: cardiac-2024/)
      ```
   g. For `datasource-docs` sources: create `catalog/<name>.md` with a `**Source-type:** datasource-docs` header line if it doesn't exist (this field is distinct from the per-repo indexing `**Type:**` field in step 2c — do not confuse them). Index document files (any readable text file) the same way as script files — one line per file with filename and a brief description. Skip near-duplicate clustering (step 2f does not apply). These entries are used by `/explain` and `/adapt` for schema context lookups, not as script inventories.
3. Update `**Last indexed:**` to the current timestamp.
4. Report per repo: "Refreshed <repo>: X new, Y updated, Z skipped (unchanged)."

## Catalog entry format

One line per script. Terse. Agent-optimized. Facets separated by semicolons. Drop filler verbs ("extracts", "pulls", "reads"). Only include `in:`/`out:` when I/O paths are non-obvious.

```
filename.sql — <what>; src: <tables/systems>; in: <input paths>; out: <output paths>
```

Example:
```
extract_cohort.sql — ICD-10 I48.* AFib cohort 2020-2024; clarity.patient/pat_enc_dx/edg_current_icd10; out: MRN,DOB,sex,first_afib_date
extract_labs.py — BMP+CBC panels for cohort; src: BigQuery qhs-research-prod; in: sensitive/cohort_ids.csv; out: results/labs_extract.csv
```

## Per-repo config (optional, in catalog entry header)

```markdown
**Type:** working-directory      (or: curated-repo — default if omitted)
**Depth:** 1                     (max directory levels to index; omit for unlimited)
**Exclude:** studies/*, *.bak   (comma-separated glob patterns to skip)
**Patterns:** include            (opt-in for pattern-library; default: excluded)
```

## Red flags — STOP

- Repo path does not exist → mark as `✗ not found` in the catalog entry, do not delete the entry, do not stop the full refresh (continue with other repos)
- No repos registered in `team_configurations.md` → say: "No repos registered. Add repos to `team_configurations.md` under the `## Sources` section as `###` blocks, or run `/configure sources`."
