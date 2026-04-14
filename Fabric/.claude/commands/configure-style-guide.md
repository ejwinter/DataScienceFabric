# /configure-style-guide

Add or update a language style guide. Style guides live in `standards/style-guides/` and are applied by `/adapt`, `/new-extraction`, and `/translate` when generating or modifying scripts.

Style guides are matched to scripts by file extension: `python.md` → `.py`, `sql.md` → `.sql`, `r.md` → `.R`/`.Rmd`. A guide named `default.md` applies to any extension without a more specific match.

## Usage

```
/configure-style-guide
/configure-style-guide <language>
```

## Behavior

### Step 1: Determine language and mode

If `<language>` given: check if `standards/style-guides/<language>.md` exists.
- Exists → "Style guide for `<language>` already exists. Edit it or replace it? (edit/replace)"
- Doesn't exist → proceed to creation.

If no language given: list existing guides. Ask: "Edit an existing guide or add a new one? [list / new]"

### Step 2: Gather definition

Ask:

1. "What language or file type is this guide for? (This becomes the filename — e.g., `python`, `sql`, `sas`, `bash`)"
2. "Is there an off-the-shelf style guide to reference as the base? (Provide a URL or name, or say 'none')"
3. "Any team-specific rules to add on top of the base guide? List them, or say 'none'."
4. "Any team-specific rules that *override* the base guide? (e.g., 'We use 2 spaces, not 4')"

### Step 3: Confirm and write

```
Ready to write `standards/style-guides/<language>.md`:

  Language: <language>
  Base guide: <URL or name, or "none">
  Team additions: <list or "none">
  Team overrides: <list or "none">

Write this style guide? (y/n)
```

Write to `standards/style-guides/<language>.md` following the format of the shipped defaults (a brief header, key rules, team additions section). If a base guide URL was provided, link to it prominently.

Report: "Style guide for `<language>` written to `standards/style-guides/<language>.md`."

### Edit mode

Read current → ask what to change → apply → confirm → write.

## Notes

- Style guides are read on demand — changes take effect immediately in the current session.
- Shipped defaults (`python.md`, `sql.md`, `r.md`) can be overridden by simply running this command for the same language.

## Red flags — STOP

- Language name contains spaces or `.md` suffix → strip extension, use `kebab-case`.
