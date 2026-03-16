---
name: skill-creator
description: Create high-quality OpenClaw skills from scratch. Use when the user asks to build a new skill, create a custom tool, add an automation, or extend OpenClaw capabilities. Provides scaffolding, templates, and best practices for skill authoring.
---

# Skill Creator

Build production-quality OpenClaw skills with proper structure, clear documentation, and robust scripts.

## Skill Anatomy

Every skill lives in `{workspace}/skills/{slug}/` and contains:

```
{slug}/
├── _meta.json       # Required: ownership + version metadata
├── SKILL.md         # Required: AI instructions + frontmatter trigger
├── scripts/         # Optional: bash/node/python scripts
│   └── main.sh
└── references/      # Optional: reference docs loaded on demand
    └── api-reference.md
```

## Step 1 – Scaffold the Skill

```bash
bash {baseDir}/scripts/scaffold.sh --slug my-skill --description "What this skill does"
```

This creates the directory structure and fills in `_meta.json` with the correct timestamp.

## Step 2 – Write SKILL.md

The SKILL.md frontmatter controls when the AI activates the skill:

```markdown
---
name: my-skill
description: One-sentence description used for skill matching. Be specific about WHEN to use it.
version: 1.0.0
---

# Skill Title

Brief intro paragraph.

## Setup

Environment variables, API keys, dependencies.

## Commands

### Action Name
bash
{baseDir}/scripts/main.sh --option value

### Another Action
bash
{baseDir}/scripts/helper.sh --flag

## Notes

Edge cases, limitations, important caveats.
```

**Critical rules for SKILL.md:**
- `description` in frontmatter is the activation trigger — be specific ("Use when user wants to X, Y, Z")
- Always use `{baseDir}` as the script path prefix (OpenClaw resolves this at runtime)
- Document ALL flags and options your scripts accept
- Include setup section with env vars first

## Step 3 – Write Scripts

Scripts can be bash, Node.js, or Python. Design principles:

```bash
#!/usr/bin/env bash
# Always: set -e for fail-fast, check required env vars at top
set -e

REQUIRED_VAR="${MY_API_KEY:?Error: MY_API_KEY not set}"

# Structured output — use JSON for machine-readable, plain text for human-readable
case "$1" in
  list)   do_list ;;
  create) do_create ;;
  *)      usage ;;
esac
```

**Script best practices:**
- Fail early: validate env vars at top with `:?` syntax
- Use `case` statements for subcommands (not long if-else chains)
- Output JSON when data will be processed, plain text for display
- Include `--help` / `usage` function in every script
- Handle errors with meaningful messages (`echo "Error: ..." >&2; exit 1`)

## Step 4 – Write _meta.json

```json
{
  "ownerId": "kn72wm5yx3gh6hrpyy6ajwkkj180cnxv",
  "slug": "my-skill",
  "version": "1.0.0",
  "publishedAt": 1773619200000
}
```

Use current Unix timestamp × 1000 for `publishedAt`.

## Step 5 – Register in openclaw.json

Add to the `skills.entries` section:

```json
{
  "skills": {
    "entries": {
      "my-skill": {
        "enabled": true
      }
    }
  }
}
```

Config path: `/docker/openclaw-jiqg/data/.openclaw/openclaw.json`

## Step 6 – Validate

```bash
bash {baseDir}/scripts/validate.sh /path/to/skill-dir
```

## Reference Templates

- Full script template: `{baseDir}/references/script-template.md`
- Complete SKILL.md examples: `{baseDir}/references/skill-examples.md`
- Best practices checklist: `{baseDir}/references/checklist.md`

## Quick Reference: Skill Quality Checklist

- [ ] `description` frontmatter is specific and actionable
- [ ] `{baseDir}` used in all script paths
- [ ] All env vars documented in Setup section
- [ ] Scripts have `--help` / usage output
- [ ] Scripts validate env vars before using them
- [ ] Scripts output structured data (JSON) when useful
- [ ] References added for complex APIs or configurations
- [ ] Skill registered in `openclaw.json`

## Environment Variables Pattern

Skills can read from `~/.openclaw/.env`:

```bash
# In script, load .env if it exists:
[ -f "${HOME}/.openclaw/.env" ] && source "${HOME}/.openclaw/.env"
# Or: pass via docker exec -e MY_VAR=value
```

## Cron Integration

Add recurring triggers from within a skill:

```bash
clawdbot cron add \
  --name "my-skill daily check" \
  --cron "0 9 * * *" \
  --session isolated \
  --message "Run my-skill and report results" \
  --deliver \
  --channel telegram
```
