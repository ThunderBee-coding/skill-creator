#!/usr/bin/env bash
# validate.sh — Validate an OpenClaw skill directory
# Usage: validate.sh /path/to/skill-directory
set -e

SKILL_DIR="${1:?Usage: validate.sh /path/to/skill-directory}"

if [ ! -d "$SKILL_DIR" ]; then
  echo "Error: Directory not found: $SKILL_DIR" >&2
  exit 1
fi

ERRORS=0
WARNINGS=0
SLUG=$(basename "$SKILL_DIR")

check_pass() { echo "  ✓ $1"; }
check_fail() { echo "  ✗ $1"; ERRORS=$((ERRORS + 1)); }
check_warn() { echo "  ⚠ $1"; WARNINGS=$((WARNINGS + 1)); }

echo "Validating skill: ${SLUG}"
echo "─────────────────────────────────────────"

# Required files
echo ""
echo "[Structure]"
[ -f "${SKILL_DIR}/_meta.json" ]    && check_pass "_meta.json exists"    || check_fail "_meta.json missing"
[ -f "${SKILL_DIR}/SKILL.md" ]      && check_pass "SKILL.md exists"      || check_fail "SKILL.md missing"
[ -d "${SKILL_DIR}/scripts" ]       && check_pass "scripts/ exists"      || check_warn "scripts/ missing (OK if skill is doc-only)"

# _meta.json validation
echo ""
echo "[_meta.json]"
if [ -f "${SKILL_DIR}/_meta.json" ]; then
  python3 - <<PYEOF
import json, sys
with open("${SKILL_DIR}/_meta.json") as f:
    try:
        d = json.load(f)
    except json.JSONDecodeError as e:
        print(f"  ✗ Invalid JSON: {e}")
        sys.exit(1)

required = ["ownerId", "slug", "version", "publishedAt"]
for k in required:
    if k in d:
        print(f"  ✓ {k}: {d[k]}")
    else:
        print(f"  ✗ Missing field: {k}")

if d.get("slug") != "${SLUG}":
    print(f"  ⚠ slug '{d.get('slug')}' does not match directory name '${SLUG}'")
PYEOF
fi

# SKILL.md frontmatter validation
echo ""
echo "[SKILL.md]"
if [ -f "${SKILL_DIR}/SKILL.md" ]; then
  python3 - <<PYEOF
import re, sys

with open("${SKILL_DIR}/SKILL.md") as f:
    content = f.read()

# Check frontmatter
fm_match = re.match(r'^---\n(.*?)\n---', content, re.DOTALL)
if not fm_match:
    print("  ✗ Missing frontmatter (--- block at top)")
    sys.exit(1)
print("  ✓ Frontmatter block found")

fm = fm_match.group(1)

# Check required frontmatter fields
for field in ["name", "description"]:
    if re.search(rf'^{field}:', fm, re.MULTILINE):
        val = re.search(rf'^{field}:\s*(.+)$', fm, re.MULTILINE)
        print(f"  ✓ {field}: {val.group(1) if val else '(empty)'}")
    else:
        print(f"  ✗ Missing frontmatter field: {field}")

# Check {baseDir} usage in script paths
if "{baseDir}" in content:
    print("  ✓ Uses {baseDir} for script paths")
else:
    scripts_mentioned = "scripts/" in content
    if scripts_mentioned:
        print("  ⚠ References scripts/ but does not use {baseDir} prefix")

# Check TODO markers
todo_count = content.count("TODO:")
if todo_count > 0:
    print(f"  ⚠ {todo_count} TODO marker(s) still present — skill may be incomplete")
else:
    print("  ✓ No TODO markers")

# Check minimum length
words = len(content.split())
if words < 100:
    print(f"  ⚠ SKILL.md is short ({words} words) — consider adding more detail")
else:
    print(f"  ✓ Content length: {words} words")
PYEOF
fi

# Script checks
echo ""
echo "[Scripts]"
if [ -d "${SKILL_DIR}/scripts" ]; then
  script_count=$(find "${SKILL_DIR}/scripts" -type f | wc -l)
  if [ "$script_count" -eq 0 ]; then
    check_warn "scripts/ is empty"
  else
    check_pass "${script_count} script(s) found"
    find "${SKILL_DIR}/scripts" -type f -name "*.sh" | while read -r script; do
      if head -1 "$script" | grep -q "^#!"; then
        echo "  ✓ $(basename $script): has shebang"
      else
        echo "  ⚠ $(basename $script): missing shebang line"
      fi
      if [ -x "$script" ]; then
        echo "  ✓ $(basename $script): is executable"
      else
        echo "  ⚠ $(basename $script): not executable (run: chmod +x $script)"
      fi
    done
  fi
fi

# Summary
echo ""
echo "─────────────────────────────────────────"
if [ "$ERRORS" -eq 0 ] && [ "$WARNINGS" -eq 0 ]; then
  echo "✓ All checks passed — skill is valid"
elif [ "$ERRORS" -eq 0 ]; then
  echo "✓ Valid with ${WARNINGS} warning(s)"
else
  echo "✗ ${ERRORS} error(s), ${WARNINGS} warning(s) — fix errors before activating"
  exit 1
fi
