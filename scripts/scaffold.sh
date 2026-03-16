#!/usr/bin/env bash
# scaffold.sh — Create a new OpenClaw skill skeleton
# Usage: scaffold.sh --slug my-skill --description "What this skill does" [--owner OWNER_ID]
set -e

SKILLS_BASE="${SKILLS_BASE:-/docker/openclaw-jiqg/data/.openclaw/workspace/skills}"
DEFAULT_OWNER="kn72wm5yx3gh6hrpyy6ajwkkj180cnxv"

usage() {
  echo "Usage: scaffold.sh --slug SLUG --description \"DESCRIPTION\" [--owner OWNER_ID]"
  echo ""
  echo "Options:"
  echo "  --slug        Skill directory name (e.g. my-weather-skill)"
  echo "  --description Short description for frontmatter"
  echo "  --owner       Owner ID (default: ${DEFAULT_OWNER})"
  echo "  --help        Show this help"
  echo ""
  echo "Example:"
  echo "  scaffold.sh --slug weather-check --description \"Check current weather and forecasts\""
  exit 0
}

SLUG=""
DESCRIPTION=""
OWNER="$DEFAULT_OWNER"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --slug)        SLUG="$2";        shift 2 ;;
    --description) DESCRIPTION="$2"; shift 2 ;;
    --owner)       OWNER="$2";       shift 2 ;;
    --help|-h)     usage ;;
    *) echo "Unknown option: $1" >&2; usage ;;
  esac
done

if [ -z "$SLUG" ] || [ -z "$DESCRIPTION" ]; then
  echo "Error: --slug and --description are required" >&2
  usage
fi

TARGET="${SKILLS_BASE}/${SLUG}"

if [ -d "$TARGET" ]; then
  echo "Error: Skill '${SLUG}' already exists at ${TARGET}" >&2
  exit 1
fi

# Create directory structure
mkdir -p "${TARGET}/scripts"
mkdir -p "${TARGET}/references"

TIMESTAMP=$(date +%s)000

# _meta.json
cat > "${TARGET}/_meta.json" << EOF
{
  "ownerId": "${OWNER}",
  "slug": "${SLUG}",
  "version": "1.0.0",
  "publishedAt": ${TIMESTAMP}
}
EOF

# SKILL.md
cat > "${TARGET}/SKILL.md" << EOF
---
name: ${SLUG}
description: ${DESCRIPTION}. Use when the user wants to [TODO: describe specific trigger conditions].
version: 1.0.0
---

# $(echo "$SLUG" | sed 's/-/ /g' | awk '{for(i=1;i<=NF;i++) $i=toupper(substr($i,1,1)) substr($i,2); print}')

TODO: Brief intro paragraph describing what this skill does and when it's useful.

## Setup

TODO: List required environment variables and how to obtain them.

\`\`\`bash
# Add to ~/.openclaw/.env or pass via environment
export MY_API_KEY="your-key-here"
\`\`\`

## Commands

### Main Action

\`\`\`bash
bash {baseDir}/scripts/main.sh --option value
\`\`\`

### List Items

\`\`\`bash
bash {baseDir}/scripts/main.sh list --count 10
\`\`\`

## Notes

- TODO: Add important caveats, limitations, or edge cases
- Always use \`{baseDir}\` prefix for script paths
EOF

# main.sh script
cat > "${TARGET}/scripts/main.sh" << 'SCRIPTEOF'
#!/usr/bin/env bash
# main.sh — Main script for this skill
# Replace with actual implementation
set -e

# Load .openclaw/.env if available
[ -f "${HOME}/.openclaw/.env" ] && source "${HOME}/.openclaw/.env"

# Validate required env vars
: "${MY_API_KEY:?Error: MY_API_KEY environment variable is not set}"

usage() {
  echo "Usage: main.sh <command> [options]"
  echo ""
  echo "Commands:"
  echo "  list        List items"
  echo "  get --id ID Get item by ID"
  echo "  --help      Show this help"
  exit 0
}

do_list() {
  local count=10
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --count) count="$2"; shift 2 ;;
      *) echo "Unknown option: $1" >&2; exit 1 ;;
    esac
  done
  echo "TODO: implement list (count=${count})"
}

do_get() {
  local id=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --id) id="$2"; shift 2 ;;
      *) echo "Unknown option: $1" >&2; exit 1 ;;
    esac
  done
  [ -z "$id" ] && { echo "Error: --id required" >&2; exit 1; }
  echo "TODO: implement get (id=${id})"
}

case "${1:-}" in
  list)     shift; do_list "$@" ;;
  get)      shift; do_get "$@" ;;
  --help|-h) usage ;;
  "") usage ;;
  *) echo "Unknown command: $1" >&2; usage ;;
esac
SCRIPTEOF

chmod +x "${TARGET}/scripts/main.sh"

# references/api-reference.md
cat > "${TARGET}/references/api-reference.md" << EOF
# API Reference for ${SLUG}

TODO: Document the external API or service this skill integrates with.

## Endpoints

### GET /api/v1/items

Parameters:
- \`limit\` (int): Max results (default: 10)
- \`offset\` (int): Pagination offset

Response:
\`\`\`json
{
  "items": [],
  "total": 0
}
\`\`\`
EOF

echo ""
echo "✓ Skill '${SLUG}' created at: ${TARGET}"
echo ""
echo "Next steps:"
echo "  1. Edit SKILL.md — update description and commands"
echo "  2. Edit scripts/main.sh — implement actual logic"
echo "  3. Add to openclaw.json skills.entries:"
echo "     \"${SLUG}\": { \"enabled\": true }"
echo ""
echo "Validate with:"
echo "  bash ${SKILLS_BASE}/skill-creator/scripts/validate.sh ${TARGET}"
