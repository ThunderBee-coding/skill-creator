# Skill Quality Checklist

Use this checklist before activating any new skill.

## Structure
- [ ] `_meta.json` exists with all required fields (ownerId, slug, version, publishedAt)
- [ ] `SKILL.md` exists with frontmatter (`---` block)
- [ ] `scripts/` exists (if skill uses scripts)
- [ ] All `.sh` scripts are executable (`chmod +x`)

## SKILL.md Quality
- [ ] `name` frontmatter matches directory slug
- [ ] `description` frontmatter is specific — describes exact trigger conditions ("Use when user wants to X")
- [ ] `description` is NOT generic ("Use for everything" is bad)
- [ ] `{baseDir}` used as prefix in all script invocations
- [ ] Setup section lists all required env vars
- [ ] Every script command is documented with example flags
- [ ] Edge cases and limitations are documented
- [ ] No `TODO:` markers left in the file

## Script Quality
- [ ] Shebang line present (`#!/usr/bin/env bash`)
- [ ] `set -e` for fail-fast behavior
- [ ] Required env vars validated with `:?` syntax at top
- [ ] `--help` / `usage()` function implemented
- [ ] Meaningful error messages to stderr (`>&2`)
- [ ] Subcommands use `case` statement
- [ ] JSON output for structured data (use `python3 -c "import json; print(...)"` or `jq`)

## Activation
- [ ] Skill registered in `openclaw.json` under `skills.entries`
- [ ] Tested at least one command works end-to-end
- [ ] Container restarted if env vars were added

## Common Mistakes to Avoid

| Mistake | Fix |
|---------|-----|
| Using absolute paths in scripts | Use `{baseDir}` prefix |
| Generic `description` frontmatter | Describe the specific use case |
| Missing env var validation | Add `:?` syntax check at script top |
| Scripts not executable | `chmod +x scripts/*.sh` |
| Missing `set -e` | Script may silently continue after errors |
| `TODO:` left in SKILL.md | Fill in all placeholder content |
| Skill not in openclaw.json | Add `"my-skill": { "enabled": true }` |
