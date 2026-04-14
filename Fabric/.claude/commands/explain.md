# /explain

Produces a plain-English explanation of any artifact the user points at. Read-only — no files written.

## Usage

```
/explain <target>
/explain <target> --validate
```

## Behavior

### Step 1: Resolve the target

Check that the file exists and is readable text. Handle stop conditions:
- Path is a directory → "Please specify a file, not a directory."
- File does not exist → "File not found: <target>"
- File is binary (non-text) → "Cannot explain a binary file."
- File is empty → "File is empty."

If the file is very large (>~2000 lines), warn once: "This file is large — the explanation will be a high-level summary." Then proceed.

### Step 2: Detect artifact type

Determine the output shape based on the target path:

| Path pattern | Shape |
|---|---|
| Under `.claude/commands/` | Framework artifact |
| Under `.claude/skills/` | Framework artifact |
| Filename matches `fabric-*.md` | Framework artifact |
| Under `studies/`, or filename is `study.md` | Study artifact |
| Under `catalog/` | Catalog entry — resolve to script (see below) |
| Under `warehouse/` | Script |
| All other text files | Script |

### Step 3: Catalog entry resolution

If the artifact is under `catalog/`: read the catalog file, identify the entry point script (the most prominent script listed — usually first or labeled as primary), and explain that script using the script shape. Then continue from Step 4 as normal. If the entry point is ambiguous, ask: "Which script should I explain? [list scripts from the catalog entry]"

### Step 4: Check exemplars.md (script shape only)

Before producing a script explanation, check `exemplars.md` (at the instance root, same level as `.claude/`) for an entry whose `path:` matches the target file path or filename. If found, note the label and text — include it in the Exemplar note section.

**Datasource-docs context:** Before generating the explanation, read `team_configurations.md`
and identify any sources of type `datasource-docs`. If the script references tables or
columns that appear in a datasource-docs source's catalog index, load the relevant entries
and incorporate schema context into the explanation (e.g., "this joins on `PAT_ENC_CSN_ID`,
which is the encounter serial number defined in the Clarity data dictionary as...").
Apply the source's `**Usage:**` guidance to decide when and how prominently to surface
this context.

### Step 5: Produce the explanation

Use the appropriate shape. Omit sections that are empty — do not write "N/A" or empty bullets.

**Script shape:**

```
**TL;DR:** <one paragraph, max ~4 sentences — what this does>

**Sources**
- <data sources — tables, files, APIs — with labeled domain context where recognizable>

**Criteria / filters**
- <inclusion, exclusion, date ranges, code lists>
- <clinical codes get parenthetical labels: ICD-10 I48.* (Atrial fibrillation)>

**Transformations**
- <joins, aggregations, derivations, reshaping — high level, not line-by-line>

**Output**
- <what the script produces: table, file, return value, side effects>

**External references (not read)**
- <imports, source() calls, ref() macros, %run targets>

**Exemplar note**
- This file was flagged as [good/poor] — [teaches/prevents text from exemplars.md]
```

**Study artifact shape** (for files under `studies/` or named `study.md`):

```
**TL;DR:** <one paragraph — what this artifact captures and why it matters>

**Key fields / sections**
- <summary of the most important structured information>

**Relationships**
- <references to other artifacts, studies, repos, or scripts>

**Notes**
- <anything notable: missing fields, stale references, unusual patterns>
```

**Framework artifact shape** (for files under `.claude/commands/`, `.claude/skills/`, or `fabric-*.md`):

```
**What it does:** <one paragraph>

**When to use it:** <triggers and use cases>

**Usage:** <invocation syntax>

**What it produces:** <outputs, side effects>

**Related commands / skills:** <any referenced commands or skills>
```

### Section rules

- The first section (TL;DR or What it does) is **always present**.
- All other sections are **omitted when empty** — no filler.
- Interpretation must be **labeled**: "appears to be", "likely", "commonly used for". Never assert study intent. Never invent schema details. Never present inference as fact.
- **One file boundary.** Never follow imports, `ref()`, `source()`, or `%run` targets. List them in External references and suggest re-invoking `/explain` on those paths.

### Step 6: `--validate` section

If `--validate` was passed, append after the main explanation:

```
**Potential Issues**
- <issue> [severity: warning | error]
```

**For scripts, check for:**
- Inconsistent inclusion/exclusion criteria within the file
- Joins that could cause row duplication or unintended patient loss
- Date filter mismatches (e.g., enrollment window vs. event capture window)
- Population scope changes relative to stated IRB parameters
- Divergences from the source script identified in the provenance header (`Source:` line)

**For study artifacts, check for:**
- Missing required fields in `study.md` (IRB Number still `(pending)`, missing Status, missing Summary)
- Stale cross-references (spec references a script path that doesn't exist)
- Inconsistencies between related sections

**For framework artifacts, check for:**
- Obvious behavioral gaps (a condition mentioned with no handling defined)
- Missing cases that would cause silent failure or unexpected behavior
- Internal inconsistencies in the command logic

If no issues are found: print `No issues found.` — do not omit the section.

## Refinement awareness (Study artifacts)

If the target is a study artifact (study.md, script under studies/), check the study's
`## Iteration Log`. If it has more than one row, note it:
"This study has been refined <N> times. Refinement notes are in prior round `study.md`
files if you'd like that context."

## Red flags — STOP

- Path is a directory → "Please specify a file, not a directory."
- File does not exist → "File not found: <target>"
- File is binary → "Cannot explain a binary file."
- File is empty → "File is empty."
- User asks to follow an import into another file → "I keep to one file at a time. Run `/explain <referenced-path>` to explore that file."
