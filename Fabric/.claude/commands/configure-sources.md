# /configure sources

Register, edit, or remove source repositories. Updates the `## Sources` section of
`team_configurations.md` and manages `links/` symlinks.

## Usage

```
/configure sources
/configure sources --relink
```

## Behavior

### `--relink` flag

Recreate all `links/` symlinks from the registered sources in `team_configurations.md`.
For each `###` source block, read **Path:** and attempt to create `links/<name>` pointing to that path.
- If the path exists: create or update the symlink.
- If the path does not exist: skip the symlink and warn: "Path not found for <name> — skipping. Update the path via `/configure sources` (edit)."
Report: "Relinked N of M sources." (or "Relinked N of M sources — K skipped, paths not found." if any failed)

### Interactive mode (no flags)

#### Step 1: Show current sources

Read `team_configurations.md`. List all `###` source blocks with name, path, and type.
If no sources registered: "No sources registered yet."

```
Registered sources:
  1. repo-cardiac  (catalog)  ../../fixtures/repo-cardiac
  2. repo-clarity-utils  (referenced-library)  ../../fixtures/repo-clarity-utils
  3. clarity-data-dictionary  (datasource-docs)  ../../fixtures/clarity-data-dictionary

Options: (A)dd  (E)dit  (R)emove  (Q)uit
```

#### Step 2: Add a source

Ask each field in sequence, waiting for each answer:

1. "Path to the source directory?" (absolute or relative to the instance root)
2. "Source name? (used as the `###` heading and for `links/<name>`)" — suggest the directory basename
3. "Type? (catalog / referenced-library / datasource-docs / other — default: catalog)"
4. "Description: What does this source contain?" (free-form prose, 1–3 sentences)
5. "Usage guidance: How should commands treat content from this source?" (free-form prose)

After all five answers, show the block that will be written:

```
I'll add this source to team_configurations.md:

### repo-labs
**Path:** ../../fixtures/repo-labs
**Type:** catalog

**Description:**
Lab extraction scripts for BMP, CBC, and metabolic panels across Clarity and BigQuery.

**Usage:**
Primary source for studies requiring lab data. Prefer scripts from the `bigquery/`
subdirectory — Clarity lab scripts predate the 2022 BigQuery migration.

---

Write this? (y/n)
```

On confirmation:
1. Append the block to the `## Sources` section in `team_configurations.md` before `## Refinement`.
2. Create `links/<name>` symlink pointing at the registered path.
   - If the path does not exist: "Path not found — adding source anyway. Update the path when the directory is available."
   - If `links/` directory does not exist: create it.
3. Report: "Source `<name>` registered. Symlink created at links/<name>."

#### Step 3: Edit a source

Ask which source to edit (by number or name). Show current field values one at a time,
asking "Keep as-is? (press Enter) or type a new value:" for each field.

After all fields, show the full updated block and confirm before writing.
Replace the existing `###` block in `team_configurations.md` in place — preserve all
other content in the file.

After writing, reconcile the `links/` symlink:
- If the name changed: remove `links/<old-name>`, create `links/<new-name>` pointing at the new path.
- If only the path changed: remove `links/<name>` and recreate it pointing at the new path.
- If the new path does not exist: warn "Path not found — symlink not created. Update the path when the directory is available."
Report: "Source `<name>` updated."

#### Step 4: Remove a source

Ask which source to remove (by number or name). Confirm:
"Remove `<name>` from sources and delete links/<name> symlink? (y/n)"

On confirmation:
1. Remove the `###` block from `team_configurations.md`.
2. Remove `links/<name>` symlink if it exists.
3. Note: the `catalog/<name>.md` index file is NOT deleted — historical index is kept.
   If the user wants to remove it: "catalog/<name>.md still exists. Delete it? (y/n)"
4. Report: "Source `<name>` removed."

## Red flags — STOP

- User provides a relative path that resolves outside the instance directory → warn:
  "This path resolves outside the instance directory. That's allowed but unusual — confirm?"
- Resulting `team_configurations.md` would have duplicate `###` heading names → stop:
  "A source named `<name>` already exists. Use a different name or edit the existing entry."
- `links/` is a file rather than a directory → stop: "links/ exists as a file, not a directory.
  Remove it manually before registering sources."
