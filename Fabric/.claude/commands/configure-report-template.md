# /configure-report-template

Define or update a report template. Templates live in `standards/report-templates/` and tell `/build-report` what sections to include, what statistics to compute, and what formatting to follow.

## Usage

```
/configure-report-template
/configure-report-template <name>
```

## Behavior

### Step 1: Determine name and mode

If `<name>` given: check if `standards/report-templates/<name>.md` exists.
- Exists → "Template `<name>` already exists. Edit it or create a new one? (edit/new)"
- Doesn't exist → proceed to creation.

If no name given: list existing templates. Ask: "Edit an existing template or create a new one? [list / new]"

### Step 2: Gather definition

Ask one at a time:

1. "What should this template be called? (e.g., `pi-deliverable`, `annual-review`, `irb-progress`)"
2. "What is this report for? Who is the audience?"
3. "What sections must the report contain? List them in order."
4. "For each section — what statistics, tables, or content should it include?"
5. "Any formatting requirements? (markdown only, specific headers, table format, institutional template)"
6. "Should this be the team's default template? (y/n)"

### Step 3: Confirm and write

```
Ready to write `standards/report-templates/<name>.md`:

  Name: <name>
  Audience: <audience>
  Sections: <ordered list>
  Format: <formatting rules>

Write this template? (y/n)
```

Write to `standards/report-templates/<name>.md`. The file should follow the format of `cohort-summary.md` — sections with clear headings, expected content described per section, formatting notes at the top.

If the user said yes to default: update `team_configurations.md` to add/update `default_report_template: <name>` under `## Team`.

Report: "Template `<name>` written to `standards/report-templates/<name>.md`."

### Edit mode

Read current file → ask what to change → apply → show diff summary → confirm → write.

## Red flags — STOP

- Name contains spaces → "Template names must be `kebab-case` with no spaces."
- Sections list is empty → "A template with no sections isn't useful. Add at least one section."
