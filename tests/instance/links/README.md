# links/

IDE-browsable source repos. Machine-local and gitignored — clone as needed.

## Registered repos

| Name | Source |
|------|--------|
| repo-cardiac | `../../fixtures/repo-cardiac` (built-in test fixture, no clone needed) |
| repo-my-first-data-project | https://github.com/bramvdklinkenberg/my_first_data_project |
| repo-ohdsi-hades | https://github.com/OHDSI/Hades |
| repo-sas-ai-examples | https://github.com/sassoftware/sas-trustworthy-ai-examples |

## Setup

Clone repos directly into this directory:

```bash
cd tests/instance/links

git clone https://github.com/bramvdklinkenberg/my_first_data_project repo-my-first-data-project
git clone https://github.com/OHDSI/Hades repo-ohdsi-hades
git clone https://github.com/sassoftware/sas-trustworthy-ai-examples repo-sas-ai-examples
```

After cloning, run `/catalog refresh <repo-name>` in Claude Code to build the index.

## Notes

- `repo-cardiac` resolves via `../../fixtures/repo-cardiac` — no clone needed.
- After cloning, run `/configure sources --relink` (Iteration 4) to keep symlinks in sync if you prefer symlinks over direct clones.
