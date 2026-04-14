# DataDeliveryFabric — Product Specification

> **Super spec.** This document captures the full architectural vision. It will be broken into implementable sub-specs for each major subsystem.

---

## 1. Product Overview

### What It Is

**DataDeliveryFabric** is a distributable Claude Code framework that accelerates data scientists' work by grounding AI assistance in their existing repositories of data extraction scripts. It is the product — analogous to TeamFabric. Teams deploy **instances** of the framework (e.g., QHSFabric) customized to their conventions, reporting standards, and workflows.

### Who It's For

Data scientists who work with institutional data systems — writing SQL, R, Python, and SAS scripts to extract, transform, and report on data for approved research studies. They are not software engineers. They need tools that speak in data and clinical terms, not code abstractions.

### Core Value Proposition

- **Find** relevant existing scripts across scattered repositories
- **Understand** inherited or undocumented scripts in plain language
- **Adapt** proven scripts for new studies instead of writing from scratch
- **Translate** scripts across languages and architectures
- **Warehouse** complex, validated scripts as reusable institutional assets
- **Report** in team-defined formats with consistent structure
- **Ingest** unstructured documents (protocols, specs, emails) and extract the technical signal that drives script generation
- **Maintain provenance** — every generated artifact traces back to its source

### Naming

| Term | Meaning |
|------|---------|
| DataDeliveryFabric | The product/framework (this repo). Analogous to TeamFabric. |
| Instance | A deployed copy for a specific team. Created by `/init`. |
| QHSFabric | The QHS team's instance — the first deployment target. |

---

## 2. Architecture

### Three-Layer Model

Follows the same three-layer separation as TeamFabric:

**Layer 1 — Framework (distributed, read-only during normal use)**
- Slash commands in `.claude/commands/`
- Skills in `.claude/skills/`
- Behavioral rules in `.claude/fabric-*.md` files
- Entity templates for studies, catalog entries, warehouse items, provenance headers
- Shipped by `/init`, updated by `/update` with checksum-based safe merging

**Layer 2 — Configuration (team-defined, meta mode to edit)**
- Singleton team settings in `team_configurations.md` (ingest, conventions, integration, team identity) — edited via `/configure` commands
- Library-style configs with multiple named entries: target architectures (`.claude/architectures/`), report templates (`.claude/report-templates/`), QC processes (`.claude/qc-processes/`)
- Persists across framework updates — never overwritten by `/update`

**Layer 3 — Operational Data (working memory, grows over time)**
- Catalog of indexed neighboring repositories
- Warehouse of curated, validated scripts
- Study directories with specs, scripts, and reports
- Provenance records

### Meta Mode Boundary

Borrowed from TeamFabric. Configuring report templates, defining target architectures, or editing team conventions is a structural act — explicit, confirmable, durable. A `/meta` command (or equivalent) gates access to Layer 2 edits. Normal day-to-day commands only read from configuration.

---

## 3. Distribution Model

### Repo Structure (DataDeliveryFabric)

```
DataDeliveryFabric/                   (this repo — the product)
├── Fabric/                            (distributable framework files)
│   ├── .claude/
│   │   ├── commands/                  (shipped slash commands)
│   │   ├── skills/                    (shipped skills)
│   │   └── ...
│   ├── template/                      (framework behavioral rules, CLAUDE.md template)
│   │   ├── CLAUDE.md
│   │   ├── fabric-core.md
│   │   ├── fabric-ingest.md
│   │   ├── fabric-irb.md
│   │   └── ...
│   ├── catalog/                       (catalog templates)
│   ├── warehouse/                     (warehouse templates/structure)
│   ├── studies/                       (study templates)
│   └── ...
├── Example/                           (reference instance — like TeamFabric's Example/)
├── CLAUDE.md                          (product-level instructions)
└── docs/                              (product documentation)
```

### Instance Structure (Deployed)

```
QHSFabric/                           (team instance — created by /init)
├── CLAUDE.md                          (team constitution: @imports only — stays lean; only core behavioral rules load eagerly)
├── team_configurations.md             (all singleton team settings — @imported by CLAUDE.md)
├── .claude/
│   ├── commands/                      (copied or symlinked from framework)
│   ├── skills/                        (copied or symlinked from framework)
│   ├── fabric-core.md               (framework behavioral rules)
│   ├── fabric-ingest.md
│   ├── fabric-irb.md
│   ├── fabric-source.md             (points back to DataDeliveryFabric repo)
│   ├── fabric-checksums.md          (SHA-256 hashes for safe updates)
│   ├── architectures/                 (target architectures — defaults shipped, team can add/modify)
│   │   ├── sql-python.md              (shipped default)
│   │   ├── sql-only.md                (shipped default)
│   │   └── ...                        (team adds: sas-standard.md, sql-dbt.md, etc.)
│   ├── report-templates/              (report templates — defaults shipped, team can add/modify)
│   │   ├── cohort-summary.md          (shipped default)
│   │   ├── irb-progress.md            (shipped default)
│   │   ├── data-dictionary.md         (shipped default)
│   │   └── ...                        (team adds: pi-deliverable.md, annual-review.md, etc.)
│   ├── qc-processes/                  (QC process definitions — defaults shipped, team can add/modify)
│   │   ├── default.md                 (shipped default — standard checks)
│   │   └── ...                        (team adds: strict.md, quick.md, etc.)
│   └── style-guides/                  (style guides per language/type — links or full rules; defaults shipped)
│       ├── python.md                  (shipped default — links to PEP 8 + team-relevant rules)
│       ├── sql.md                     (shipped default — links to a standard SQL style guide)
│       ├── r.md                       (shipped default — links to tidyverse style guide)
│       └── ...                        (team adds or overrides: team-python.md, sas.md, etc.)
├── catalog/                           (indexed knowledge of neighboring repos — committed, shared)
│   ├── repo-cardiac.md                (per-repo index file, one per registered source)
│   ├── repo-labs.md
│   └── ...                            (one file per registered repo, named to match)
├── warehouse/                         (curated reusable scripts)
│   ├── cardiac/
│   ├── labs/
│   ├── demographics/
│   └── ...                            (organized by data domain)
├── studies/                           (active and completed study work)
│   ├── <study-id>/
│   │   ├── study.md                   (study header — IRB#, status, links)
│   │   ├── specs/                     (technical specifications — preserved faithfully)
│   │   │   ├── cohort-definition.md
│   │   │   ├── data-elements.md
│   │   │   └── protocol-excerpt.txt
│   │   ├── scripts/                   (adapted/translated/generated scripts)
│   │   ├── qc/                        (quality control scripts for verifying results)
│   │   ├── sensitive/                 (gitignored — PHI inputs: patient ID lists, MRN mappings)
│   │   ├── results/                   (gitignored — raw outputs, may be large)
│   │   └── reports/                   (generated reports — summaries only, always committed)
│   └── ...
├── defined-environments/              (environment templates — committed, shared)
│   ├── python-poetry-standard/        (shipped default — Poetry + pyproject.toml)
│   │   ├── pyproject.toml
│   │   ├── poetry.lock
│   │   ├── connections.yaml
│   │   └── deploy.yaml
│   └── ...                            (team adds: r-stats/, sql-bigquery-prod/, etc.)
├── links/                             (IDE-browsable symlinks to registered source repos — gitignored except README)
│   ├── README.md                      (committed — explains the folder and how to repopulate symlinks)
│   ├── repo-cardiac -> ../repo-cardiac (symlink — gitignored, machine-local)
│   └── ...                            (one symlink per registered source repo)
├── staging/                           (drop zone for raw content awaiting ingest — gitignored)
│   └── README.md
├── .focus                             (current focus state — gitignored, local only)
└── .gitignore                         (ships with .focus, studies/*/results/, studies/*/sensitive/, studies/*/.venv/, studies/*/renv/, staging/, links/* excluded; links/README.md explicitly unignored)
```

### Sibling Directory Layout

```
~/projects/                            (or wherever the user keeps repos)
├── DataDeliveryFabric/               (the product — or just has it installed)
├── QHSFabric/                       (team instance — Claude Code working directory)
├── repo-cardiac/                      (existing script repository — read-only)
├── repo-labs/                         (existing script repository — read-only)
├── repo-legacy/                       (existing script repository — read-only)
├── TeamFabric/                        (the TeamFabric product — if present)
├── QHS-Fabric/                        (team's TeamFabric instance — if present)
└── ...
```

### Init and Update

**`/init`** — runs from the DataDeliveryFabric repo. Creates a new instance.

1. Scaffold the directory structure (commands, skills, config, templates)
2. Generate CLAUDE.md with `@imports` for enabled modules
3. **Discover and register neighboring repos** — scan `../` for existing script repositories, ask the user which ones to include as sources
4. **Create `links/` symlinks** — for each registered repo, create a symlink in `links/<repo-name>` pointing at the registered path. Lets team members browse source content in their IDE without leaving the instance directory.
5. Guided team setup: team name, members, initial conventions
6. Write checksums for all framework files
7. Optionally: detect a sibling TeamFabric instance and offer to enable integration

Commit-time safety (PHI, secrets, oversized files, notebook outputs) is handled by the `/commit` command — see §5. No hook install is required; `.gitignore` remains the baseline protection.

**`/update`** — runs from the DataDeliveryFabric repo targeting an existing instance.

- Same checksum-driven model as TeamFabric
- Framework files (commands, skills, behavioral rules) are candidates for update
- Team data never touched: CLAUDE.md custom sections, catalog, warehouse, studies, configuration
- Self-update check: if the update command itself changed, apply it first and re-run
- Reports what was updated, skipped, added, or removed

---

## 4. Source Repository Model

### Read-Only Neighbors

The framework reads from neighboring script repositories but **never writes back to them**. These repos are managed by other processes, possibly shared across teams, and the DataDeliveryFabric has no authority to modify them.

The framework discovers and indexes them. All new work product (adapted scripts, translations, reports) lives inside the instance.

### What Counts as a "Script"

Source repos contain more than just code files. The framework must handle:

- **Code files** — `.sql`, `.R`, `.py`, `.sas`, `.j2` — traditional scripts with parseable logic
- **Workflow documents** — `.txt`, `.md`, other text files that describe how multiple scripts connect, what order to run them, how outputs feed into inputs
- **Pipeline specs** — documents that tie scripts together into a multi-step process
- **Mixed artifacts** — README files, setup notes, researcher notes that encode institutional knowledge about how to use the scripts

When the framework encounters a non-code file, it should treat it as a **workflow artifact**: parse it for references to actual scripts, treat the document as connective tissue between components, and explain or adapt the whole workflow rather than just one file.

### Registration

During `/init`, the user identifies which neighboring directories are script repositories. The instance records these in its configuration. The `/catalog` command indexes them. New repos can be registered later via `/configure sources`.

### Path resolution order

When the framework needs to access a registered source repo, it resolves in this order:

1. `links/<repo-name>` — if a symlink exists and resolves, use it
2. The registered absolute or relative path in configuration
3. `../<repo-name>` — sibling directory fallback

This means `links/` is optional and machine-local. On a fresh clone where symlinks haven't been created yet, the framework falls back to configuration paths transparently. Running `/configure sources` or a dedicated `/init --relink` re-creates the `links/` symlinks from the registered paths.

### `links/` folder

A git-ignored folder of symlinks (or plain directories on systems that don't support symlinks) pointing at registered source repos. Its sole purpose is IDE browsability — a data scientist can open `links/repo-cardiac` in their file tree and navigate source scripts without switching directories.

`links/README.md` is committed and explains the folder. The symlinks themselves are gitignored and machine-local; each team member's `links/` reflects where their repos live on their own machine. The README tells new cloners to run `/configure sources` (or `/init --relink`) to repopulate them.

---

## 5. Commands — Operational

These are things users type directly. They read from configuration (Layer 2) and source repos, and write to the instance's operational directories (Layer 3).

> **Framework stance on execution:** DataDeliveryFabric authors, catalogs, adapts, validates, and prepares environments for studies. It does not run scripts — execution stays with the user and their existing workflow. `/deploy` is the setup-side boundary. Each source repo and study is expected to have a README describing how to run its scripts; the framework does not replicate that.

### `/focus-on`

Sets or displays the current session focus. Focus persists across sessions in a local `.focus` file that is gitignored — each user on the team can have their own focus without affecting others.

**Usage:**

```
/focus-on                       → display current focus (and all other active settings)
/focus-on IRB-2025-0047         → focus a study by bare ID
/focus-on study IRB-2025-0047   → same, with explicit type prefix
/focus-on clear                 → drop focus entirely
```

When a study is focused, commands that produce output (`/adapt`, `/new-extraction`, `/qc-review`, `/build-report`) write to that study's directories without asking. When no focus is set, those commands ask where output should go before proceeding.

**Focus targets (current):**

- **Study** — identified by study ID. DataDeliveryFabric matches the ID against known studies and confirms: "Focusing on study IRB-2025-0047 — Diabetes + CV Outcomes. Right?"

**Focus targets (future):** The focus system is designed to be extended. Additional focus types (e.g., warehouse curation mode, a specific source repo) may be added without changing the command shape.

**`.focus` file format:** A simple key-value file. Example:
```
type: study
id: IRB-2025-0047
set: 2025-10-14
```

### `/find-similar`

Scans all registered source repos AND the instance warehouse for scripts matching a description. Returns ranked results with summaries of what each does and how it could be adapted. Handles both code files and workflow documents.

### `/adapt`

Takes an existing script (by path or from `/find-similar` results) and adapts it for new conditions. Walks through what needs to change, confirms with the user, generates the adapted script with provenance comments. Output goes to the focused study's `scripts/` directory; if no focus is set, asks before writing.

### `/explain`

Produces a plain-English explanation of any artifact the user points at. The target can be a script, workflow document, warehouse item, catalog entry, study spec, `study.md`, or any other text artifact — the command adapts its output shape to what it's reading. Written for a data scientist, not a software engineer.

For scripts: covers what data it reads, from which sources/tables, what criteria it applies, what transformations it performs, and what comes out. For workflow documents: explains the full multi-step process and connections between components. For framework artifacts (study.md, specs, catalog entries): summarizes key fields and relationships in plain language.

**`--validate` flag** — appends a "Potential Issues" section to the explanation. For scripts: flags inconsistent criteria, joins that could cause duplication or loss, date filter mismatches, population scope changes (IRB relevance), and comparison against the original if adapted. `/promote` uses this flag internally as part of its readiness check.

**Status:** implemented (Iteration 3)

### `/new-extraction`

Guides the user through building a new extraction from scratch, grounded in existing patterns. Asks structured questions about the study, searches repos for scripts that pull from the same sources, proposes a structure using proven patterns, generates the script with provenance.

### `/translate`

**Status:** implemented

Translates a script into a target architecture. Target architectures are **team-defined** (see Configuration section) — not hardcoded. The command reads the architecture definition and follows it. Chains with `/templatize` if requested.

### `/templatize`

**Status:** implemented

Analyzes a script for hardcoded values that should become parameters. Generates a Jinja2 template plus a YAML parameter file with defaults from the original script.

### `/promote`

Promotes a script from a study's `scripts/` or `qc/` directory into the warehouse as a reusable institutional asset. Handled conversationally — the command walks through a short checklist before writing anything:

1. **Promotion readiness check** — reads the team's active target architecture definition, which specifies what "promotion ready" means for this team (e.g., must be translated to `sql-python`, must be templatized, must have a provenance header). Checks the script against those criteria and flags anything unmet, offering to address each gap before continuing.
2. **IRB number check** — confirms the study has an IRB number. If the study still uses a working slug, `/promote` surfaces this and suggests `/transition rename` first. Soft gate — warn-and-confirm, not a hard block. By convention, promotion happens after IRB approval, so warehouse provenance headers carry the stable IRB number rather than a pre-approval slug.
3. **Domain** — which warehouse domain does this belong to? (e.g., cardiac, labs, demographics, qc) Proposes one based on the script's content; user confirms or redirects.
4. **Confirmation** — summarizes what will be written where, then writes to `warehouse/<domain>/` with provenance metadata.

Not every script warrants promotion. The conversational flow is intentionally a moment of reflection — if the readiness check feels awkward to answer, the script probably isn't ready.

### `/catalog`

Manages the index of registered source repos and provides a view of the team's full inventory.

**Usage:**

```
/catalog                        → display the current catalog (what's indexed)
/catalog refresh                → re-index all registered repos
/catalog refresh <repo-name>    → re-index a specific repo
```

**Index files** — each registered source repo has a corresponding file in `catalog/` (e.g., `catalog/repo-cardiac.md`). These files are committed to the instance repo so the team shares a common index. A repo index contains:
- The repo's filesystem path (absolute or relative to the instance)
- The timestamp of the last full index
- Per-file entries: relative path, last-seen mtime, and a brief plain-English description of what the script or workflow document does

**Refresh behavior** — reading file content and generating descriptions is the expensive part. `/catalog refresh` reads each file, summarizes it, and writes the updated index entry with the current mtime. For large repos this may take time; the command reports progress per file and can be interrupted and resumed (already-indexed files with unchanged mtimes are skipped).

Source repos can be any directory on the filesystem — they do not need to be git repositories. The mtime of each file is the sole staleness signal.

**Display** — `/catalog` with no arguments shows the indexed contents organized by data domain, data source, and script type. This is the team's inventory of what they have and where it lives.

### `/build-report`

Generates a report from study results using a **report template**. The framework ships default templates; teams can customize them or create additional ones (see Configuration section). The command reads the active template definition and follows it. Output goes to the study's `reports/` directory.

**Reports are summaries, not dumps.** `/build-report` produces markdown that describes distributions, counts, and aggregate statistics. It references raw data files in `results/` by path but does not embed row-level data. This keeps committed artifacts small and reviewable. Raw data lives in `results/` (gitignored); the report lives in `reports/` (committed).

Usage: `/build-report [template-name]` — uses the named template. If omitted, uses the team's default.

### `/qc-review`

Examines a study's extraction results **field by field** and recommends statistical analyses appropriate to each field's data type, role, and domain. Uses a **QC process definition** (framework ships a default; teams customize or add more — see Configuration section).

The core job is **detecting distribution drift, bias, and anomalies** in result data. Results typically live in BigQuery tables, but the command also handles structured text output (CSV, JSON).

**Behavior:**

1. Reads the active QC process definition to determine which analysis categories apply
2. Reads the study's specs and scripts to understand:
   - What fields are in the result set and their expected types
   - What the extraction criteria were (to inform expected distributions)
   - Where results live (BigQuery table, CSV path, JSON file)
3. **Field-level analysis recommendation** — for each field in the result, recommends the appropriate QC analysis based on field type and role:

   **Categorical fields** (ICD codes, sex, race, department, status):
   - Frequency distribution and proportions
   - Comparison against expected population distributions
   - Detection of unexpected category values or codes
   - Chi-square tests for drift against baseline or prior extractions

   **Numeric/continuous fields** (age, lab values, measurements, counts):
   - Descriptive statistics (mean, median, SD, quartiles, min/max)
   - Distribution shape analysis (skewness, kurtosis)
   - Outlier detection (IQR-based, z-score)
   - KS tests or similar for drift against baseline distributions
   - Range validation against clinically plausible bounds

   **Date/temporal fields** (encounter dates, lab dates, diagnosis dates):
   - Temporal coverage verification against study period
   - Gap detection (missing months, unexpected drops)
   - Trend analysis for volume over time
   - Seasonality checks where relevant

   **Identifier fields** (MRN, patient ID, encounter ID):
   - Uniqueness validation (at the expected grain)
   - Cardinality checks (expected number of distinct patients/encounters)
   - Cross-reference counts between related tables

   **Free text / coded fields** (notes, descriptions):
   - Null/missing rate
   - Length distribution
   - Pattern validation where format is expected

4. Searches source repos and warehouse for existing QC scripts that match these analysis types
5. Generates QC scripts tailored to the specific fields, adapted from existing ones or built from the team's patterns
6. Output goes to the study's `qc/` directory with provenance. QC reports are summaries: pass/fail status and aggregate statistics, not row-level data. Any raw QC output (e.g., rows that failed a check) is written to `results/` rather than committed.

**Result source handling:**

- **BigQuery** (primary): generates SQL queries that can run directly against the result tables. Connection patterns follow the team's conventions.
- **CSV**: generates Python/R scripts that load the file and perform the same analyses.
- **JSON**: same as CSV, with appropriate parsing.

The QC process definition can specify which analyses are required vs. recommended for each field type, and what thresholds trigger a warning (e.g., "flag if any categorical field has >30% null rate" or "flag if date distribution has a gap >30 days").

**Usage:** `/qc-review [process-name]` — uses the named QC process. If omitted, uses the team's default.

QC scripts are first-class scripts — they can be warehoused, found by `/find-similar`, and adapted by `/adapt` just like extraction scripts. The warehouse can organize them under a `qc/` domain or tagged distinctly so `/qc-review` can find them efficiently.

### `/ingest`

Accepts raw documents — protocol PDFs, emails, spec files, meeting notes, `.txt`/`.md` files — and extracts **technical content** relevant to data extraction work. See the dedicated Ingest section below.

### `/transition`

Manages study lifecycle changes conversationally. Handles two categories:

**Rename:**
```
/transition rename diabetes-cv-outcomes to IRB-2025-0047
```
- Renames the study directory
- Updates the ID and IRB number fields in `study.md`
- Updates provenance headers in all scripts that reference the old ID
- Records the old slug as an alias in `study.md` so historical references remain traceable
- Proposes a TeamFabric status update if the study is linked

**Lifecycle transitions:**
```
/transition IRB-2025-0047 to qc
/transition IRB-2025-0047 to complete
/transition IRB-2025-0047 to archived
```
Updates the status field in `study.md` and triggers context-appropriate follow-up:

- **→ qc**: suggests running `/qc-review` if QC scripts haven't been generated yet
- **→ complete**: confirms reports have been generated; suggests `/build-report` if not
- **→ archived**: runs the archive flow —
  1. Reviews scripts in `scripts/` and `qc/` that haven't been promoted to the warehouse, surfacing each for a promotion decision
  2. Runs `/promote` conversationally for any candidates the user wants to keep
  3. Marks `study.md` status as `archived` with a timestamp
  4. Proposes a TeamFabric status update if the study is linked

The study directory is retained after archiving — archived studies remain searchable by `/find-similar` and visible in `/catalog`.

### `/commit`

Wraps `git commit` with safety checks appropriate for healthcare and data science work. Scans staged changes, surfaces findings, and requires explicit confirmation before anything flagged gets committed. The guiding principle is **warn-and-confirm, never silently block** — regex detection has false positives and the human judges.

**Checks run against staged content only:**

- **PHI patterns** — SSN, DOB, phone, email, and column headers like `mrn`, `patient_id`, `first_name`, `last_name`, `patient_name` appearing with row data
- **Secrets** — `.env`, `*.pem`, `*.key`, `credentials.json`, AWS key format, PEM private key blocks, high-entropy strings in `token=`/`api_key=`/`password=` assignments
- **Large files** — any staged file over 10MB not explicitly allowlisted
- **Notebook outputs** — `.ipynb` files with non-empty `outputs` or `execution_count` cells (suggests `nbstripout`)
- **Data file extensions** — staged `.csv`, `.parquet`, `.xlsx`, `.sav`, `.dta`, `.sas7bdat` are always flagged for human review

**Per-repo allowlist** at `.claude/commit-allowlist.yaml` lets teams register synthetic test values so they don't trigger warnings. The file is committed so the team shares one definition:

```yaml
test_patients:
  names:  ["Test Patient", "John Doe"]
  mrns:   ["TEST-0001"]
  ssns:   ["000-00-0000"]
  dobs:   ["1900-01-01"]
allowed_large_files:
  - "fixtures/reference_data.parquet"
skip_scan:
  - "tests/fixtures/**"
  - "data/synthetic/**"
disabled_checks: []
```

**Behavior:**

1. Reads `git status` and `git diff --cached`. Refuses to `git add -A` — files are staged by name.
2. Loads the allowlist if present.
3. Runs all checks against the staged diff and staged file list.
4. Reports findings grouped by severity with `file:line` references and a redacted snippet for PHI matches. Reports how many findings were suppressed by the allowlist so the user knows it's working.
5. Waits for explicit approval before committing. User can approve, ignore specific findings, or add values to the allowlist.
6. Drafts a commit message following the repo's existing style (reads `git log`) and commits via heredoc. Never `--no-verify`.

**Refuses:** committing `.env`/`*.pem`/credential files, `--no-verify` without a specific broken-hook reason, amending pushed commits without confirmation.

**Status:** implemented as a project skill at `.claude/skills/commit/SKILL.md`.

### `/deploy`

Materializes a ready-to-use Python, R, or SQL environment inside a study directory so a data scientist can run scripts without hand-building a venv, installing dependencies, or figuring out connection configs. Setup only — no execution.

Each study declares its environment in `study.md` via an `environment:` field pointing at a named subdirectory in `defined-environments/` (the instance's environment template library). `/deploy` copies those template files into `studies/<id>/env/`, installs declared dependencies via the detected package manager (auto-detected from manifest files, or overridden via `deploy.yaml`), copies non-secret connection configs (`connections.yaml`), and runs declared credential verification checks.

Studies without an `environment:` field are valid — `/deploy` exits cleanly with a short message. Environments are encouraged but not required; all other commands work without one.

See §12 Defined Environments for the full environment model, template resolution, study declaration, materialization, re-deploy behavior, and `deploy.yaml` format.

**Status:** designed, not yet implemented — see `docs/specs/2026-04-11-deploy-design.md`.

---

## 6. Commands — Meta / Configuration

These define how the team works. Gated by meta mode.

### `/configure architecture`

**Status:** implemented

Define or update a named target architecture. Architecture definitions are files in `.claude/architectures/` that describe: what the target structure looks like, what language each component should be in, how data logic vs. orchestration logic is separated, and any conventions to follow.

Example architectures: `sql-python` (SQL for data logic, thin Python wrapper), `sql-only`, `sql-dbt`, `sas-standard`, or team-specific custom architectures.

### `/configure report-template`

**Status:** implemented

Define or update a report template. The framework ships defaults; teams customize or add their own — same pattern as TeamFabric's request workflows. Templates live in `.claude/report-templates/` and describe: what sections a report must contain, what format to use, what summary statistics or tables are expected, and any institutional formatting requirements.

Shipped defaults might include: `cohort-summary`, `irb-progress`, `data-dictionary`. Teams add their own: `pi-deliverable`, `annual-review`, etc.

### `/configure qc-process`

**Status:** implemented

Define or update a QC process. The framework ships a `default` QC process; teams customize it or create additional ones for different study types. Process definitions live in `.claude/qc-processes/` and describe: what categories of checks to run, what thresholds are acceptable, what check scripts to look for, and what the QC output should include.

This follows the same pattern as TeamFabric's request workflow/rubric system — the process definition tells `/qc-review` what to check, and the team can have different processes for different situations (e.g., `standard` for routine extractions, `strict` for clinical trial data, `quick` for exploratory pulls).

### `/configure ingest`

Update the ingest settings section of `team_configurations.md`. Sets the team's default fidelity level and defines any custom fidelity levels beyond the shipped defaults (`structured`, `annotated`, `lossless`). The framework ships sensible defaults — most teams won't need to change anything here.

### `/configure conventions`

**Status:** implemented

Update the conventions section of `team_configurations.md`. Sets coding standards: database connection methods, table naming patterns, column naming, output formats, preferred languages per task type, comment and header conventions. The `pattern-library` skill reads from these alongside observed patterns in source repos.

### `/configure style-guide`

**Status:** implemented

Add or update a style guide. Style guides live in `.claude/style-guides/` and are named by language or type (e.g., `python.md`, `sql.md`, `r.md`). A style guide file can be as simple as a link to an off-the-shelf guide with a few team-specific additions, or a full inline rule set — the framework reads whatever is in the file.

The framework ships minimal defaults pointing at well-known external guides (PEP 8 for Python, tidyverse for R, a standard SQL style guide). Teams override these or add their own for languages and conventions not covered by defaults.

Style guides are read by `pattern-library` and applied by commands that generate or adapt scripts (`/adapt`, `/new-extraction`, `/translate`). The relevant guide is selected by matching the target file's extension to the guide name.

### `/configure sources`

Register or unregister neighboring script repositories. Update which directories the framework scans. When a repo is registered, also creates a symlink in `links/<repo-name>`. When a repo is unregistered, removes its symlink. Running `/configure sources --relink` recreates all `links/` symlinks from the current registered paths — useful after cloning on a new machine.

### `/configure integration`

Enable or configure optional integrations (e.g., TeamFabric integration). Set the sibling path, configure behavior.

### `/meta`

**Status:** implemented

Enter meta mode for direct editing of configuration files, similar to TeamFabric's `/meta` command.

---

## 7. Skills — Background Behaviors

These run automatically. Users don't invoke them directly.

### `repo-scanner`

Runs on session start. Does two things:

**1. Session greeting** — reads `.focus` and instance configuration, then surfaces a brief status to orient the user:

```
DataDeliveryFabric — QHSFabric
Focus:    study IRB-2025-0047 (Diabetes + CV Outcomes)
Sources:  3 repos registered (repo-cardiac, repo-labs, repo-legacy)
Catalog:  last indexed 2025-10-13
```

If no focus is set, the greeting notes it: `Focus: none — use /focus-on to set one.`

**2. Staleness check** — does a fast filesystem scan of all registered source repos. For each repo (which may be a regular folder, not necessarily a git repo), checks two things: (a) does the directory still exist? (b) do any files have newer mtimes than the catalog index records? No file content is read — this is purely a stat pass and completes quickly even for large repos. The full catalog index content (per-file descriptions, script summaries) is **not** loaded at session start — it is read on demand when `/find-similar` or `/catalog` is invoked.

Three possible outcomes per repo, shown in the session greeting:

- **✓** — directory exists, no files changed since last index
- **⚠ N files changed** — directory exists, N files are newer than the index; suggest `/catalog refresh`
- **✗ not found** — directory no longer exists at the registered path; warn and suggest `/configure sources` to update or remove it

Example greeting with a missing repo:

```
DataDeliveryFabric — QHSFabric
Focus:    study IRB-2025-0047 (Diabetes + CV Outcomes)
Sources:  3 repos registered
Catalog:  repo-cardiac ✓  repo-labs ✓  repo-legacy ✗ not found at ../repo-legacy
          Run /configure sources to update or remove it
```

The framework never auto-removes a registered repo or its catalog index file. The index is a committed artifact and auto-pruning it would silently discard the team's indexed knowledge. A human makes the call via `/configure sources`. Until then, the repo appears as `✗ not found` every session — intentionally noisy so the warning isn't ignored.

The catalog index files live in `catalog/` and **are committed to the instance repo** — so when one team member refreshes an index, everyone gets the updated index on next pull. Source repos can be any directory on the filesystem; they do not need to be git repositories.

### `pattern-library`

Learns the team's conventions from their existing code, the conventions section of `team_configurations.md`, and the applicable style guide in `.claude/style-guides/`:
- Database connection methods and credential handling
- Common table names and aliases
- Standard column naming and output formats
- Preferred languages/tools per task type
- Language-specific style rules (formatting, naming conventions, idioms)

Ensures generated scripts feel like the team wrote them and conform to their style standards.

### `irb-guardrails`

Active during all script generation and modification:
- Prompts for IRB protocol number on new extractions
- Flags when changes could affect patient population scope
- Warns if a script appears to access data outside stated study parameters
- Reminds about de-identification requirements when output includes PHI-adjacent fields
- **Flags PHI write paths** — if a generated or adapted script would write PHI to a committed location (`reports/`, `qc/`, repo root), warns and suggests routing the output to `studies/<id>/results/` (gitignored). PHI inputs live in `studies/<id>/sensitive/`; that is the canonical safe home.
- Points at `/commit` as the commit-time safety net — authoring-time guardrails here; commit-time detection there.

### `provenance-tracker`

Automatically adds comments to generated/adapted scripts documenting:
- Which existing script(s) it was derived from
- What was changed and why
- Date of adaptation
- Study/IRB context if provided

### `teamfabric-integration` (optional)

Enabled via `/configure integration`. When active:
- Knows the sibling path to the team's TeamFabric instance
- Can read TeamFabric requests for study context (pulling description, decisions, stakeholder notes)
- Can propose changes to TeamFabric entities (context log entries, status updates) — but **never commits**. Changes are staged in the TeamFabric repo for human review.
- When a study is linked to a TeamFabric request, DataDeliveryFabric can surface TeamFabric context during `/ingest`, `/adapt`, and `/new-extraction`

---

## 8. Ingest System

### Purpose

Accept unstructured documents and extract the **analysis-relevant information** that drives script generation and QC. This is fundamentally different from TeamFabric's ingest, which summarizes for team knowledge. DataDeliveryFabric ingest is focused on distilling the technical signal — the criteria, codes, fields, ranges, and logic that will become code — from surrounding prose.

### Fidelity Levels

Ingest supports multiple fidelity levels that control how much of the source document is preserved versus distilled. The framework ships defaults; teams can customize the levels or define new ones in `team_configurations.md` via `/configure ingest`.

**Shipped fidelity levels:**

- **`structured`** (default) — Extract and structure analysis-relevant content. A 10-page protocol becomes a focused spec: cohort criteria, data elements, date ranges, exclusion logic, table references. Surrounding narrative is discarded unless it informs the extraction.
- **`annotated`** — Extract and structure analysis-relevant content, but also preserve key contextual passages that provide rationale or clinical justification for the criteria. Useful when the "why" behind a criterion matters for downstream decisions.
- **`lossless`** — Preserve the full source document alongside the structured extraction. The source is kept in `specs/` as-is; the structured extraction is created alongside it. For regulatory requirements, complex protocols, or when the team needs to refer back to exact original language.

**Team-defined fidelity levels:**

Teams can define custom fidelity levels in `team_configurations.md` to match their workflow. A custom level specifies what categories of content to extract, what to preserve as context, and what to discard. Examples:

- A team working under strict regulatory oversight might define a `regulatory` level that preserves all language related to inclusion/exclusion criteria verbatim while summarizing everything else.
- A team doing rapid exploratory work might define a `minimal` level that extracts only cohort criteria and data elements, ignoring everything else.

Custom fidelity levels are configured via `/configure ingest`, which writes to the ingest section of `team_configurations.md`. The `/ingest` command accepts `--fidelity=<level>` to override the team's default for a specific ingestion.

### Dual Extraction Pattern

The same source documents that feed a TeamFabric instance also feed the DataDeliveryFabric instance. Each system applies its own extraction lens:

| System | Extracts | Focus |
|--------|----------|-------|
| TeamFabric | Decisions, assignments, status, stakeholder notes | Team coordination — summarized prose |
| DataDeliveryFabric | ICD codes, cohort criteria, data elements, field names, table references, date ranges | Analysis-relevant content — structured for script generation |

Neither system depends on the other's derived data. The source document is the single source of truth.

### Ingest Behavior

1. Accept input: a file path, staged files, or pasted content
2. Classify: does this belong to an existing study? Is this a new study?
3. **Extract analysis-relevant content**: identify clinical criteria, data elements, field requirements, table references, date ranges, exclusion logic, statistical thresholds, outcome definitions. Discard narrative prose that doesn't inform the extraction.
4. **Structure the extraction**: organize into a spec format — cohort definition, data elements, inclusion/exclusion criteria, temporal parameters, output requirements
5. **Validation step**: "I extracted these technical elements — are they specific enough to write a script from?" Flag ambiguous clinical criteria that need clarification (e.g., "reduced ejection fraction" — does this mean LVEF < 40%? What's the threshold?)
6. For existing study: update specs, flag which existing scripts may be affected (staleness)
7. For new study: scaffold the study directory, create `study.md`, place specs
8. Store structured specs in `studies/<study>/specs/` — either as a single markdown file for simple studies, or a `specs/` directory with organized spec documents for complex ones. If `--fidelity=lossless`, also store the original source document.

### Ingest Paths

Adapting TeamFabric's three-path model for technical content:

**Path 1 — Quick file (study hint provided)**
User: `/ingest study R-234: [content or file path]`
DataDeliveryFabric extracts technical content, appends to the study's specs, flags affected scripts.

**Path 2 — Direct ingest (no study hint)**
User: `/ingest [content or file path]`
DataDeliveryFabric classifies against existing studies. Proposes: "This looks like it belongs to [study]. Right?" or "This appears to be a new study."

**Path 3 — Staged batch**
User drops files into `staging/`, runs `/ingest staging`
DataDeliveryFabric reads all files, classifies each, produces a digest plan showing proposed actions. User reviews and approves before execution.

After successful ingestion, `/ingest staging` offers to remove the successfully processed files: "3 files ingested. Remove them from staging?" The user decides. Files that failed or were skipped are never offered for removal — they stay in staging until the user handles them manually. Staging can also be cleaned manually at any time; there is no automatic cleanup or TTL.

---

## 9. Warehouse

### Purpose

A curated library inside the instance for complex, validated scripts that have earned a place as reusable institutional assets. Not every adapted script goes here — only those that are:

- Too complex to keep regenerating from source repos
- Validated and refined across multiple studies
- Significant institutional knowledge worth preserving
- Useful as a starting point for future adaptations

### Behavior

- `/find-similar` searches the warehouse alongside source repos. Warehouse scripts carry stronger provenance weight since they've been through the team's process.
- The warehouse is organized by data domain (cardiac, labs, demographics, etc.) — mirroring how data scientists think about their work. QC scripts can live under a `qc/` domain or be co-located with the extraction scripts they validate.
- Each warehouse script carries provenance metadata: where it came from, what studies have used it, what validations it's passed.
- Scripts can be promoted from a study's `scripts/` or `qc/` directory to the warehouse via `/promote`.
- QC scripts are first-class warehouse citizens. `/qc-review` searches the warehouse for reusable QC patterns and adapts them for new studies.

---

## 10. Study Management

### Study Directory Structure

```
studies/<study-id>/
├── study.md                  (study header: IRB#, status, TeamFabric link, summary)
├── specs/                    (technical specifications — one file or many)
│   ├── cohort-definition.md  (who is included/excluded and how)
│   ├── data-elements.md      (what fields are needed)
│   └── protocol-excerpt.txt  (raw source material, preserved)
├── scripts/                  (work product — adapted, translated, generated)
│   ├── extract_cohort.sql
│   ├── extract_labs.py
│   └── run_extraction.py
├── qc/                       (quality control scripts for verifying results)
│   ├── check_row_counts.sql
│   ├── validate_date_ranges.sql
│   └── check_duplicates.py
├── env/                      (optional — frozen copy of environment manifest; see §12)
│   ├── pyproject.toml        (frozen at first deploy; re-deploy rebuilds from this)
│   ├── poetry.lock
│   └── connections.yaml
├── sensitive/                (gitignored — PHI inputs: patient ID lists, MRN mappings)
│   ├── cohort_ids.csv
│   └── mrn_xref.csv
├── results/                  (gitignored — raw query output, CSVs, local caches)
│   ├── extract_cohort_2025-10-14.csv
│   └── qc_run_2025-10-14/
└── reports/                  (committed — summaries only, always small)
    └── cohort_summary.md
```

For simpler studies, specs can be inline in `study.md` rather than in a separate directory.

### Artifact Size and What Gets Committed

Data science work produces large outputs — multi-megabyte CSVs, JSON dumps, query result sets. These **never get committed** to the instance repo. The separation is strict:

| Directory | What lives here | Committed? |
|-----------|----------------|------------|
| `specs/` | Markdown specifications distilled from source documents | ✓ |
| `scripts/` | Extraction scripts (source code) | ✓ |
| `qc/` | QC scripts (source code) | ✓ |
| `env/` | Frozen environment manifests (`pyproject.toml`, `poetry.lock`, `connections.yaml`, `deploy.yaml`) | ✓ manifests only |
| `env/.venv/` or `env/renv/` | Materialized package-manager byproducts (never committed) | ✗ gitignored |
| `sensitive/` | PHI inputs: patient ID lists, MRN crosswalks, cohort files | ✗ gitignored |
| `results/` | Raw query output, CSVs, local data caches | ✗ gitignored |
| `reports/` | Summary reports — markdown, small tables only | ✓ |

**The distinction between `sensitive/` and `results/`:** both are gitignored, but they serve different purposes. `sensitive/` holds PHI *inputs* — the cohort ID lists, MRN crosswalks, and patient reference files a data scientist needs at hand while working. `results/` holds *outputs* — the raw data a script produces when it runs. Separating them keeps provenance clear and makes it easy for `irb-guardrails` and `provenance-tracker` to reason about which scripts read PHI inputs.

**The rule for reports and QC output:** committed artifacts are *summaries*, not *dumps*. A cohort summary report describes distributions and counts; it does not embed row-level data. A QC report describes pass/fail status and aggregate statistics; it does not embed the failing rows. Both can reference paths in `results/` for anyone who needs to look at the raw data.

**Enforcement:**

1. **`.gitignore`** — shipped by `/init` with `studies/*/results/`, `studies/*/sensitive/`, and `staging/` excluded. This is the primary defense.
2. **Command behavior** — `/build-report` and `/qc-review` generate summary markdown by design. They reference raw data, they don't embed it.
3. **`/commit` safety checks** — the `/commit` command wraps `git commit` with checks for PHI patterns, secrets, large files (>10MB default), notebook output cells, and data-file extensions. See §5. Teams that don't adopt `/commit` still get `.gitignore` protection as the primary defense. Teams that use CI can additionally run checks as a second layer.

### PHI Safety

PHI protection is layered across authoring time, commit time, and baseline filesystem exclusion. Each layer catches different mistakes.

- **`sensitive/` is the canonical home for PHI inputs.** When a data scientist needs a cohort ID list, MRN crosswalk, or patient reference file on hand, it goes in `studies/<id>/sensitive/`. This directory is gitignored and `irb-guardrails` is aware of it as the safe location.
- **Generated scripts must never write PHI to committed paths.** `reports/`, `qc/`, and the repo root are committed. Any script that produces row-level patient data routes its output to `results/` instead. `irb-guardrails` flags violations at authoring time.
- **Scripts reading from `sensitive/` are flagged in provenance.** `provenance-tracker` notes the PHI input in the script's provenance header so reviewers immediately see which scripts depend on PHI inputs.
- **`/commit` is the commit-time safety net.** Authoring-time guardrails miss things. `/commit` scans staged diffs for PHI patterns, secrets, large files, and notebook outputs before the commit lands. It honors a per-repo `.claude/commit-allowlist.yaml` so teams can register synthetic test-patient values without triggering warnings.
- **`.gitignore` is the first line of defense.** Everything above is layered on top of baseline `.gitignore` exclusions shipped by `/init`. A team that disables every guardrail still has `.gitignore` preventing `results/`, `sensitive/`, and `staging/` from being committed.

### Study IDs

Studies use a two-tier ID system that matches the real research lifecycle:

- **Slug** — a short descriptive identifier used before IRB approval (e.g., `diabetes-cv-outcomes`). Assigned by the user when the study is created. Used as the directory name and referenced in provenance headers.
- **IRB number** — the official protocol number assigned at approval (e.g., `IRB-2025-0047`). Recorded in `study.md` when known. The study can be renamed to the IRB number via `/transition rename`.

When TeamFabric integration is enabled, the TeamFabric request ID (e.g., `R-234`) is stored as a link in `study.md` but is not the study's primary ID — the slug or IRB number is.

### Study Lifecycle

1. **Created** — via `/new-extraction` or `/ingest` when new study content arrives
2. **Active** — specs are being refined, scripts are being developed
3. **QC** — extraction scripts are written; `/qc-review` generates quality checks, results are verified
4. **Complete** — scripts and QC validated, reports generated
5. **Archived** — study is closed; `/transition archived` guides the archive process

Lifecycle state is stored in `study.md` and updated by `/transition`.

### TeamFabric Link

When TeamFabric integration is enabled, `study.md` records the linked TeamFabric request ID. The framework can pull context from the TeamFabric request and propose status updates back.

---

## 11. Configuration Model

All team-specific configuration lives in the instance and is protected from framework updates.

### Session context and lazy loading

`CLAUDE.md` eagerly loads only what every session needs: core behavioral rules (`fabric-core.md`, `fabric-irb.md`, etc.) and `team_configurations.md`. Everything else is **loaded on demand**:

| Asset | Loaded when |
|-------|-------------|
| Catalog index files (`catalog/repo-*.md`) | `/find-similar`, `/catalog` |
| Warehouse content | `/find-similar`, `/adapt`, `/promote` |
| Study specs and scripts | Commands targeting a specific study |
| Architecture definitions | `/translate`, `/promote` |
| Report templates | `/build-report` |
| QC process definitions | `/qc-review` |
| Style guides | `/adapt`, `/new-extraction`, `/translate` |

The session greeting and staleness check run on repo paths and timestamps only — no index content, no warehouse, no study files are pulled into context at startup.

### `team_configurations.md`

The single canonical home for all singleton team settings. Edited via `/configure` commands (gated by meta mode) — teams rarely need to edit it directly. `CLAUDE.md` contains a single `@import team_configurations.md` so the team's settings are always active. The framework ships a starter `team_configurations.md` with sensible defaults; most teams won't need to change much.

Sections within the file:

- **Ingest** — default fidelity level, any team-defined custom fidelity levels
- **Conventions** — database connection methods, table naming, column naming, output formats, preferred languages per task type, comment and header conventions
- **Integration** — TeamFabric instance path and settings if enabled
- **Team** — team name, members, any other identity settings written by `/init`

Library-style configs that can have multiple named entries (architectures, report templates, QC processes) live as individual files in their respective directories rather than in `team_configurations.md`.

### Target Architectures (`.claude/architectures/`)

Each file defines a named architecture that `/translate` can target. A definition includes:
- What the target file structure looks like
- What language each component should be in
- How data logic is separated from orchestration logic
- Conventions to follow (naming, formatting, imports)
- Examples of well-structured output
- **Promotion criteria** — what a script must satisfy before `/promote` will consider it warehouse-ready for this architecture. Examples: must be translated to this architecture, must be templatized with a YAML parameter file, must have a provenance header, must pass `/explain --validate` with no errors. Teams define what the bar is; `/promote` reads it and checks against it conversationally.

The framework ships a default `sql-python.md` architecture. Teams can modify it or add their own (`sql-only.md`, `sql-dbt.md`, `sas-standard.md`, custom architectures).

### Report Templates (`.claude/report-templates/`)

Same pattern as TeamFabric's request workflows: **ship defaults, teams customize or add their own.** Each file defines a named report format that `/build-report` can produce. A definition includes:

- Required sections and their purpose
- Expected summary statistics or tables
- Formatting requirements (markdown, HTML, institutional templates)
- Example output

**Shipped defaults:** `cohort-summary.md` (standard cohort description), `irb-progress.md` (IRB progress report format), `data-dictionary.md` (data element documentation).

**Team-created:** Teams add their own to match institutional standards — `pi-deliverable.md`, `annual-review.md`, or whatever formats their stakeholders expect.

### QC Processes (`.claude/qc-processes/`)

Same pattern: **ship a default, teams customize or add their own.** Each file defines a named QC process that `/qc-review` follows. The core focus is **distribution analysis and drift detection** — verifying that field-level data distributions are plausible and stable. A definition includes:

- **Field-type analysis mappings** — which statistical analyses to apply per field type:
  - Categorical: frequency distributions, expected proportion comparisons, chi-square drift tests
  - Numeric/continuous: descriptive stats, outlier detection, KS drift tests, clinically plausible range checks
  - Temporal: coverage verification, gap detection, volume trends
  - Identifier: uniqueness, cardinality, cross-reference counts
  - Free text: null rates, length distributions, pattern validation
- **Required vs. recommended** — which analyses are mandatory and which are suggested
- **Thresholds** — what triggers a warning (e.g., ">30% null rate", "KS p-value < 0.05 vs. baseline", "gap > 30 days in temporal coverage")
- **Baseline comparisons** — whether to compare against prior extractions, expected population distributions, or clinically established ranges
- **Result source handling** — how to connect to results in BigQuery (primary), CSV, or JSON
- **Output format** — what the QC report should look like (pass/fail summary, field-by-field diagnostics, visualization recommendations)

**Shipped default:** `default.md` — standard field-level distribution checks applicable to most extractions. Covers all field types with sensible thresholds.

**Team-created:** Teams add processes for different rigor levels or study types:

- `strict.md` — clinical trial data requiring comprehensive validation, tighter thresholds, mandatory drift comparisons against baseline
- `quick.md` — exploratory pulls needing only basic sanity checks (null rates, row counts, date coverage)
- `longitudinal.md` — time-series data with temporal consistency checks, trend analysis, seasonality detection

This mirrors TeamFabric's request workflow/rubric system: the process definition is a file that tells the command what to do, and teams can have as many as they need.

### Style Guides (`.claude/style-guides/`)

Named markdown files, one per language or script type. Each file is either a link to an off-the-shelf style guide with optional team-specific annotations, or a full inline rule set — the framework reads whatever is in the file and applies it when generating or adapting scripts of the matching type.

**File naming:** guides are matched to scripts by extension — `python.md` applies to `.py` files, `sql.md` to `.sql`, `r.md` to `.R`/`.Rmd`, etc. A guide named `default.md` applies to any file without a more specific match.

**Shipped defaults:** minimal files pointing at well-known external guides:
- `python.md` — PEP 8 (with a note to add team-specific additions)
- `sql.md` — a standard SQL style guide link
- `r.md` — tidyverse style guide link

**Team-created:** teams override shipped defaults or add guides for additional languages (`sas.md`, `bash.md`, etc.). A team-specific guide can embed rules inline, link to an internal wiki, or combine both. Since these are markdown files checked into the repo, they travel with the instance and are shared across the team automatically.

Applied by: `pattern-library` skill, `/adapt`, `/new-extraction`, `/translate`. Loaded on demand — not at session start.

### Conventions

Team coding standards live in the `conventions` section of `team_configurations.md`. The `pattern-library` skill reads from these as the authoritative source alongside observed patterns in source repos and style guides. Edited via `/configure conventions`.

---

## 12. Defined Environments

### Purpose

Each study can declare an environment — a named set of dependencies and connection configs that `/deploy` materializes into the study directory before the user runs scripts. Environments lower the cost of per-study isolation so teams can move away from shared cluster environments study-by-study without a big-bang migration.

Environments are **encouraged but not required**. A study with no `environment:` field in `study.md` is valid, and all commands work without one. `/deploy` is a no-op on it.

### `defined-environments/` folder

Lives at the instance repo root. Committed. Teams add named subdirectories; the framework ships one default.

```
defined-environments/
├── python-poetry-standard/     ← shipped default
│   ├── pyproject.toml          (detected automatically — runs poetry install)
│   ├── poetry.lock             (recommended for reproducibility)
│   ├── connections.yaml        (non-secret BigQuery / warehouse params)
│   └── deploy.yaml             (optional — credential checks, bootstrap overrides)
├── r-stats/
│   ├── renv.lock               (detected automatically — runs renv::restore())
│   └── connections.yaml
└── sql-bigquery-prod/
    └── connections.yaml        (no install step — pure SQL access)
```

The shipped default (`python-poetry-standard/`) uses Poetry as the package manager and is intentionally minimal — a working starting point that teams copy and extend. It doubles as the documentation example and v1 test fixture.

### Study declaration

Each study declares its environment in `study.md`:

```yaml
environment: python-poetry-standard
```

Three valid states:

1. **Not declared** — no `environment:` field. Study works; `/deploy` is a no-op.
2. **Inherit a template** — `environment: <template-name>`. The named template in `defined-environments/` is the base. Can be inherited as-is, or with an overlay (files in `studies/<id>/env/` that override template files one-for-one).
3. **Standalone** — `environment: standalone`. `studies/<id>/env/` must exist with a full manifest; no template is consulted.

### Materialization and frozen manifests

On first deploy, `/deploy` copies template files into `studies/<id>/env/`, applies any overlay (study version wins on filename conflict), runs the package manager from `studies/<id>/` so `.venv/` or `renv/library/` materializes inside the study, then runs credential checks.

After the first deploy, the **study owns a frozen copy** of its manifest. Template upgrades never reach a previously deployed study unless the user explicitly opts in via template-resync. This is the core reproducibility guarantee.

**Committed vs. gitignored:**
- Committed: `studies/<id>/env/pyproject.toml`, `poetry.lock`, `connections.yaml`, `deploy.yaml`
- Gitignored: `studies/*/.venv/`, `studies/*/renv/library/`, `studies/*/env/__pycache__/`

### Re-deploy

When run on a study with an existing `env/`, `/deploy` prompts:
- **(R)ebuild** (default) — reinstall from the study's frozen manifest. Safe; reproducible.
- **(T)emplate-resync** — refresh template-owned files from `defined-environments/<name>/`, show a diff, then reinstall. Overlay files are preserved.
- **(C)ancel**.

Non-interactive: `--rebuild` and `--resync` flags bypass the prompt.

### `connections.yaml`

Holds non-secret connection parameters (BigQuery project IDs, dataset names, warehouse URLs). Copied into the study during materialization. Nothing secret lives here — credentials stay in the user's existing store (gcloud ADC, `.pgpass`, Vault, etc.).

### `deploy.yaml`

Optional override file in an environment definition. Controls package-manager detection, custom bootstrap commands, and credential verification checks:

```yaml
detect: auto
bootstrap:
  - poetry install

credential_checks:
  - name: gcloud ADC
    command: gcloud auth application-default print-access-token
    required: true
```

`/deploy` runs each check for exit code only — it never echoes stdout (which may contain tokens). If a `required: true` check fails, the install completes but `/deploy` returns non-zero and flags the failure prominently.

### Known limitations

- **v1 assumes shared-filesystem or single-machine execution.** If a team runs scripts on an HPC cluster without a shared filesystem, materialized envs in `studies/<id>/.venv/` won't be reachable from the execution host. The cross-filesystem cluster case is a future optional HPC module.
- **`/deploy --init` interactive template wizard** is deferred to v1.1.
- **Multi-language environments** (Python + R in one study) are supported — `/deploy` runs both package managers in sequence when both manifests are detected.
- **Overlay is file-level, not additive.** A study's file in `env/` overrides the template's file entirely — no TOML merging. Deliberate tradeoff: explicit over convenient.

---

## 13. TeamFabric Integration (Optional)

### Architecture

An optional skill (`teamfabric-integration`) that can be enabled and configured via `/configure integration`. Not required — the DataDeliveryFabric works fully standalone.

### Sibling Directory Discovery

The TeamFabric instance is expected as a sibling directory. During `/configure integration` or during `/init`, the framework scans for TeamFabric instances in `../` and offers to link them.

### Read Capabilities

When enabled, the DataDeliveryFabric can:
- Read TeamFabric requests to pull study context (description, decisions, stakeholder notes, context log)
- Reference TeamFabric staging for documents that have already been dropped there
- Surface TeamFabric context during `/ingest`, `/adapt`, and `/new-extraction`

### Write Capabilities

The DataDeliveryFabric can propose changes to TeamFabric entities:
- Append context log entries (e.g., "Data extraction script completed for this study")
- Update status or properties on linked requests

**But it never commits.** Changes are made in the TeamFabric working directory and require human review from the TeamFabric repo before committing. The DataDeliveryFabric modifies files; the human decides whether to commit them.

### Independence

Even with TeamFabric integration enabled, the two systems maintain independent data stores. DataDeliveryFabric's technical specs are never derived from TeamFabric's summaries — both read the same source documents with different extraction lenses. If TeamFabric is unavailable or the integration is disabled, the DataDeliveryFabric operates normally with no degradation.

---

## 14. Sub-Spec Breakdown

This super spec should be broken into the following implementable sub-specs, roughly in dependency order:

### Phase 1 — Foundation

1. **Distribution scaffold** — `Fabric/` directory structure, `/init` command, `/update` command, checksum system, `/commit` safety-check command (PHI / secrets / size / notebook outputs), `/deploy` environment-materialization command
2. **CLAUDE.md, team_configurations.md, behavioral rules** — `fabric-core.md`, `@import` pattern, shipped defaults, module system
3. **Source repo registration** — discovery, registration, `.claude/fabric-source.md` configuration
4. **Focus and session greeting** — `/focus-on` command, `.focus` file, session-start greeting

### Phase 2 — Core Capabilities

5. **Catalog and repo-scanner skill** — indexing neighboring repos, mtime-based staleness checks, handling code files and workflow documents, `/catalog` command
6. **Find and explain** — `/find-similar` and `/explain-script` commands, search across repos and warehouse
7. **Adapt and provenance** — `/adapt` command, `provenance-tracker` skill, output to focused study directories

### Phase 3 — Generation and Translation

8. **New extraction workflow** — `/new-extraction` command, `irb-guardrails` skill, study scaffolding
9. **Translate and templatize** — `/translate` command, `/templatize` command, team-defined architectures
10. **Pattern library skill** — learning conventions from code and `team_configurations.md`

### Phase 4 — Ingest and Studies

11. **Ingest system** — `/ingest` command, three-path model, technical extraction, spec management, fidelity levels
12. **Study management** — study lifecycle, directory structure (including `results/`), spec organization, study IDs
13. **Transition system** — `/transition` command covering rename and lifecycle state changes, archive ceremony
14. **Warehouse and promotion** — `/promote` command, organization by domain, architecture-driven readiness criteria

### Phase 5 — QC, Reporting, and Configuration

15. **QC system** — `/qc-review` command, QC script discovery and generation, summary-only outputs
16. **Report system** — `/build-report` command, team-defined report templates, summary-only outputs
17. **Meta commands** — `/meta`, `/configure architecture`, `/configure report-template`, `/configure qc-process`, `/configure ingest`, `/configure conventions`, `/configure sources`
18. **Validate** — `/validate` command (decide: standalone vs. merged into adapt/new-extraction)

### Phase 6 — Integration

19. **TeamFabric integration skill** — sibling discovery, read capabilities, write-without-commit, configuration

### Phase 7 — Polish

20. **Example instance** — reference deployment showing all features in use (consider moving earlier to validate the design)
21. **Product documentation** — setup guide, command reference, configuration guide

---

## Appendix A — Day-to-Day Scenarios

### Scenario: Toby gets a request for a new diabetes + cardiovascular outcomes study

1. Toby opens Claude Code in the `QHSFabric` folder
2. Types: `/ingest` and pastes the protocol excerpt from the PI's email
3. DataDeliveryFabric extracts: ICD codes, date ranges, cohort criteria, required data elements
4. DataDeliveryFabric asks: "Is this a new study or part of an existing one?" → New study
5. DataDeliveryFabric scaffolds `studies/diabetes-cv-outcomes/` with specs (IRB number not yet assigned — uses working slug)
6. Toby types: `/focus-on diabetes-cv-outcomes` to set focus for the session
7. Types: `/deploy` — DataDeliveryFabric materializes the `python-poetry-standard` environment in the study directory, copies connection configs, verifies gcloud ADC
8. Types: `/find-similar diabetes cardiovascular outcomes longitudinal`
9. Gets back 4 relevant scripts from across the repos and 1 from the warehouse
10. Types: `/adapt warehouse/cardiac/extract_cv_outcomes.sql for this study`
11. Claude walks through the changes, pulling join patterns from source repos
12. Toby reviews, tweaks a date range, confirms
13. New script lands in `studies/diabetes-cv-outcomes/scripts/` with provenance
14. Types: `/explain studies/diabetes-cv-outcomes/scripts/extract_cohort.sql --validate` to double-check the logic
15. Types: `/build-report cohort-summary` to generate a formatted summary
16. Done in 20 minutes instead of 2 hours

### Scenario: IRB approval arrives — study gets its official ID

1. IRB approves the study; Toby gets protocol number IRB-2025-0047
2. Types: `/transition rename diabetes-cv-outcomes to IRB-2025-0047`
3. DataDeliveryFabric renames the study directory, updates `study.md`, patches provenance headers in all scripts, records the old slug as an alias
4. Session focus updates automatically: `Focus: study IRB-2025-0047 (Diabetes + CV Outcomes)`

### Scenario: Tony inherits a script from a colleague who left

1. Tony opens Claude Code, types: `/explain ../repo-legacy/mystery_extract_v7_FINAL.sql`
2. Gets a clear breakdown of what it does, what tables it hits, what criteria it uses
3. Now understands it enough to modify for a new study
4. Types: `/adapt ../repo-legacy/mystery_extract_v7_FINAL.sql for pediatric population age 0-17`
5. Claude adapts it, notes what changed, preserves the original logic where applicable
6. Tony reviews the adapted script — it's clean, well-documented, and trustworthy
7. Decides this is valuable enough to keep: types `/promote`
8. `/promote` checks readiness criteria, confirms the study has its IRB number, asks for a warehouse domain, writes to `warehouse/demographics/` with provenance

### Scenario: QC review before delivering results

1. Toby finishes the extraction scripts for a diabetes study
2. Types: `/transition IRB-2025-0047 to qc`
3. DataDeliveryFabric updates the study status, suggests running `/qc-review`
4. Toby types: `/qc-review`
5. DataDeliveryFabric reads the study specs and extraction scripts
6. Finds 2 existing QC scripts in the warehouse: `check_icd_distribution.sql` and `validate_lab_ranges.py`
7. Recommends 4 QC checks: row count validation, date range verification, duplicate detection, and A1C value range sanity
8. Adapts the warehouse QC scripts and generates 2 new ones specific to this study
9. All 4 land in `studies/IRB-2025-0047/qc/` with provenance
10. Toby runs them, catches a duplicate join issue, fixes the extraction script
11. Promotes the new duplicate detection script to the warehouse — it's broadly reusable

### Scenario: Study completion and archive

1. Results are verified, report is delivered; Toby types: `/transition IRB-2025-0047 to complete`
2. DataDeliveryFabric confirms reports have been generated, updates status in `study.md`
3. Later, types: `/transition IRB-2025-0047 to archived`
4. DataDeliveryFabric reviews unpromoted scripts, walks through promotion decisions for anything worth keeping
5. Marks the study archived with a timestamp — it remains searchable by `/find-similar`

### Scenario: Team lead defines reporting standards

1. Lead enters `/meta` mode
2. Types: `/configure report-template irb-progress`
3. Defines: required sections (cohort summary, data completeness, extraction log, timeline), formatting rules, expected tables
4. This template is now available to all users via `/build-report irb-progress`
5. Every study's IRB progress reports follow the same structure

### Scenario: Ingesting a complex multi-step pipeline document

1. User encounters a `.md` file in a legacy repo that describes a 5-step extraction process
2. Types: `/ingest ../repo-legacy/pipeline_setup.md`
3. DataDeliveryFabric parses it as a workflow document, identifies references to 5 scripts
4. Extracts: execution order, data dependencies between steps, parameter requirements
5. Creates a study spec that captures the full pipeline, not just individual scripts
6. Types: `/explain studies/<id>/specs/pipeline_setup.md` to get a plain-English walkthrough of the full workflow

### Scenario: Same document feeds both TeamFabric and DataDeliveryFabric

1. PI sends an email with study requirements and a timeline
2. User drops it in TeamFabric staging → TeamFabric extracts: "New study request from Dr. Smith, needs AFib data, deadline Q3, assigned to Toby"
3. User runs `/ingest` in DataDeliveryFabric on the same email → DataDeliveryFabric extracts: "ICD-10 I48.*, LVEF threshold ≥50%, labs needed: BMP, CBC, date range 2020-2024, exclude Type 1 DM"
4. Each system gets what it needs from the same source — no coupling, no data leakage between systems
