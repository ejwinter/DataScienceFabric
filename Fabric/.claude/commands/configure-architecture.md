# /configure-architecture

Define or update a named target architecture. Architecture definitions are files in `standards/architectures/` that tell `/translate` how to restructure a script and tell `/promote` what "promotion ready" means.

## Usage

```
/configure-architecture
/configure-architecture <name>
```

## Behavior

### Step 1: Determine name and mode

If `<name>` was given: check if `standards/architectures/<name>.md` exists.
- If it exists: "Architecture `<name>` already exists. Edit it or create a new one? (edit/new)"
- If it doesn't exist: proceed to creation.

If no name given: list existing architectures (files in `standards/architectures/`). Ask: "Edit an existing architecture or create a new one? [list names / new]"

### Step 2: Gather definition (creation mode)

Ask these questions one at a time. Wait for each answer.

1. "What should this architecture be called? (e.g., `sql-python`, `sql-dbt`, `sas-standard`)"
2. "Describe it in one sentence — what problem does it solve?"
3. "What files does a translated script produce? List each file type and what it contains."
4. "What language(s) does each component use?"
5. "How is data logic separated from orchestration logic?"
6. "What are the promotion criteria — what must be true before `/promote` considers a script warehouse-ready for this architecture?"

After all answers: "Anything else to add to the definition? (conventions, naming rules, examples?)"

### Step 3: Confirm and write

Present a summary:

```
Ready to write `standards/architectures/<name>.md`:

  Name: <name>
  Description: <description>
  Target structure: <files and their roles>
  Languages: <what uses what>
  Separation rule: <data logic vs. orchestration rule>
  Promotion criteria: <list>

Write this architecture definition? (y/n)
```

On confirmation, write to `standards/architectures/<name>.md` using the format of the shipped `sql-python.md` as a template. Include all sections: Name, Description, Target Structure, Language Standards, Data Logic Separation Rules, Conventions, Promotion Criteria.

Report: "Architecture `<name>` written to `standards/architectures/<name>.md`."

### Step 4: Set as default (optional)

"Set `<name>` as the team's default target architecture in `team_configurations.md`? (y/n)"

If yes: read `team_configurations.md`, update or add the `target_architecture: <name>` field under the `## Team` section, write the file back. Report: "Updated `target_architecture` in `team_configurations.md`."

### Edit mode

If editing an existing architecture:
1. Read the current file.
2. Ask: "What do you want to change?" Wait for the answer.
3. Apply the requested changes.
4. Show a diff summary: "Changes: [what changed]. Write? (y/n)"
5. Write on confirmation.

## Red flags — STOP

- Name contains spaces or special characters → "Architecture names must be `kebab-case` with no spaces (e.g., `sql-python`, `sas-standard`)."
- Promotion criteria are empty → warn: "Promotion criteria are empty — `/promote` will have nothing to check against. Add at least one criterion?"
