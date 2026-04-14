# /meta

Enters meta mode — a session-level signal that you're doing structural configuration work rather than day-to-day data science tasks. Meta mode unlocks direct editing of team configuration files.

## Usage

```
/meta
```

## Behavior

Print the following:

```
Meta mode active.

You can now edit team configuration files. These changes affect how the framework behaves for everyone on the team — commit them when you're done.

Available configuration commands:
  /configure-architecture      Define or update a target architecture
  /configure-report-template   Define or update a report template
  /configure-qc-process        Define or update a QC process definition
  /configure-style-guide       Add or update a language style guide
  /configure-conventions       Update team coding conventions

Files you can edit directly in meta mode:
  team_configurations.md               — team settings, conventions, sources
  standards/architectures/<name>.md      — architecture definitions
  standards/report-templates/<name>.md   — report template definitions
  standards/qc-processes/<name>.md       — QC process definitions
  standards/style-guides/<name>.md       — style guide files

Day-to-day commands (like /adapt, /translate, /find-similar) read these files but never write to them — only meta mode does.

When you're done, commit your changes with /commit.
```

No further action. Meta mode is established for this session.

## Notes

- Meta mode has no technical lock — any configure command can be run at any time and will ask for confirmation. `/meta` is a session announcement that sets the context, not a hard gate.
- The configure commands surface a confirmation step before writing. You do not need to run `/meta` first — but it's good practice for structural work.
