# DataScienceFabric

A Claude Code framework for healthcare data science teams. DSFabric helps data scientists find, understand, adapt, and promote scripts across clinical research studies — keeping PHI safe and provenance clear.

## What it does

Data science teams in clinical research accumulate scripts across many repos, studies, and analysts. DSFabric turns Claude Code into a team assistant that knows your script catalog, your study specs, and your conventions. It does not run scripts — execution stays with you and your existing workflow.

**Core loop:**
1. Ingest a protocol or spec document → structured cohort criteria
2. Search your registered repos and warehouse → find relevant scripts
3. Adapt a script for your study → provenance-tracked output
4. Promote validated scripts to the warehouse → reusable institutional assets

## Requirements

- [Claude Code](https://claude.ai/code) (CLI or desktop app)
- Git

## Setup

DSFabric is deployed as a **team instance** — a directory your team opens in Claude Code.

### 1. Copy the template

```
cp -r Fabric/template my-team-instance
cd my-team-instance
```

### 2. Edit `CLAUDE.md`

Replace `[TEAM_NAME]` with your team name.

### 3. Configure `team_configurations.md`

Set your team name, members, preferred languages, database conventions, and source repos:

```yaml
## Team
name: "Hartwell Clinical Research"
target_architecture: sql-python

## Conventions
database_connection: bigquery_adc
preferred_languages:
  sql: BigQuery Standard SQL
  python: "3.11+"

## Sources
### repo-cardiac
**Path:** /path/to/your/script/repo
**Type:** catalog
**Description:** Cardiac outcomes scripts...
```

### 4. Open in Claude Code

```
claude my-team-instance/
```

## Commands

### Study setup

| Command | Description |
|---|---|
| `/ingest <file or text>` | Parse a protocol PDF, email, or spec into structured cohort criteria |
| `/ingest study <id>: <file>` | Ingest directly into a specific study |
| `/ingest staging` | Batch-process files dropped in `staging/` |
| `/focus-on <study-id>` | Set the active study for subsequent commands |

### Finding and adapting scripts

| Command | Description |
|---|---|
| `/find-similar <description>` | Search registered repos and warehouse for matching scripts |
| `/adapt <file> [for <description>]` | Adapt an existing script for the focused study |
| `/new-extraction` | Guided wizard to build a new extraction from scratch |
| `/translate <file> to <language>` | Translate a script to another language (SQL → Python, etc.) |
| `/explain <file>` | Plain-English explanation of any script or artifact |
| `/explain <file> --validate` | Explain and check for logic issues |

### Catalog management

| Command | Description |
|---|---|
| `/catalog` | Display all registered repos and their indexed scripts |
| `/catalog refresh` | Re-index all registered source repos |
| `/catalog refresh <repo>` | Re-index a specific repo |
| `/catalog refresh --describe` | Re-index and regenerate descriptions |

### Quality and promotion

| Command | Description |
|---|---|
| `/qc-review <file>` | Review a script against QC standards |
| `/promote <file>` | Promote a validated script to the team warehouse |
| `/build-report` | Generate a report for the focused study |
| `/templatize <file>` | Convert a script to a reusable template |

### Configuration

| Command | Description |
|---|---|
| `/configure sources` | Add or update registered source repos |
| `/configure conventions` | Update naming, language, and database conventions |
| `/configure architecture` | Set the target architecture standard |
| `/configure style-guide` | Set language style guides |
| `/configure qc-process` | Set QC process standards |
| `/configure report-template` | Set report templates |

### Study lifecycle

| Command | Description |
|---|---|
| `/transition rename <id> to <new-id>` | Rename a study (patches all provenance headers) |
| `/exemplar` | Mark the focused study as an exemplar |
| `/meta` | Show framework and instance status |

## Directory structure

A team instance looks like this:

```
my-team-instance/
├── CLAUDE.md                    # Team name + framework imports
├── team_configurations.md       # Sources, conventions, team settings
├── .claude/                     # Symlink to Fabric/.claude/
├── catalog/                     # Indexed script catalogs (auto-generated)
│   └── repo-cardiac.md
├── staging/                     # Drop files here for /ingest staging
├── links/                       # Symlinks to registered source repos
├── warehouse/                   # Validated, promoted scripts
│   └── cardiac/
│       └── extract_afib_cohort.sql
└── studies/
    └── IRB-2025-0047/
        ├── study.md             # Study metadata and IRB number
        ├── specs/               # Extracted cohort definitions
        ├── scripts/             # Adapted scripts for this study
        ├── qc/                  # QC scripts
        ├── reports/             # Generated reports
        ├── sensitive/           # PHI inputs — gitignored
        └── results/             # Query outputs — gitignored
```

## PHI safety

DSFabric enforces several PHI guardrails:

- **`sensitive/` and `results/` are gitignored.** Patient ID lists and raw query outputs never enter version control.
- **PHI write-path protection.** If a script would write row-level patient data to a committed location, DSFabric flags it before writing.
- **IRB gate on promotion.** Scripts cannot be promoted to the warehouse without an IRB number on the study.
- **Warn-and-confirm, never silent.** All safety checks surface findings and wait for a human decision. Regex detection has false positives — the analyst is the final judge.

## Provenance

Every adapted or generated script gets a provenance header:

```sql
-- Source: ../../fixtures/repo-cardiac/extract_cohort.sql
-- Adapted: 2026-04-14
-- Study: IRB-2025-0047
-- Changes: Updated date range to 2022-2024; added age < 18 exclusion
-- PHI-input: studies/IRB-2025-0047/sensitive/cohort_ids.csv
```

The `Study:` line is the authoritative record. `/transition rename` patches it across all scripts when a study is renamed.

## Warehouse

The warehouse (`warehouse/`) holds scripts that have been validated and promoted from individual studies. `/find-similar` ranks warehouse scripts above source repo scripts at equal relevance — they have been reviewed and used before.

## Source repos are read-only

Registered repos are neighbors, not workspaces. DSFabric reads from them but never writes back. All adapted scripts live inside the team instance, under `studies/<id>/scripts/`.

## License

See [LICENSE](LICENSE).
