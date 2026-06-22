#!/usr/bin/env bash
# Migration: v1.1.4.0 — Unify context save/restore under /handoff
#
# What changed: /context-save and /context-restore merged into a single /handoff
# skill (modes: save / quick / restore / list). The context-* skills remain as
# thin redirect aliases, so existing /context-save and /context-restore commands
# keep working — but a new /handoff skill dir now also exists.
#
# What this does: removes any DANGLING skill symlinks left in ~/.claude/skills/
# from earlier layouts so Claude Code doesn't trip over broken links during the
# transition. It does NOT touch saved context data: /handoff quick reuses the same
# ~/.gstack/projects/<slug>/checkpoints/ path, so every previously-saved checkpoint
# stays loadable. New skills (/handoff) are picked up automatically by ./setup.
#
# Affected: users upgrading from a version that had /context-save or /context-restore.
# Idempotent and non-fatal — safe to run multiple times; a clean install is a no-op.
set -euo pipefail

SKILLS_DIR="$HOME/.claude/skills"

[ -d "$SKILLS_DIR" ] || exit 0

removed=0
for name in context-save gstack-context-save context-restore gstack-context-restore; do
  entry="$SKILLS_DIR/$name"
  # Only remove symlinks (or symlinked SKILL.md inside a dir) that are now DANGLING.
  # Valid links (alias stubs still in place) are left untouched; ./setup maintains them.
  if [ -L "$entry" ] && [ ! -e "$entry" ]; then
    rm -f "$entry" 2>/dev/null && removed=$((removed + 1)) || true
  elif [ -d "$entry" ] && [ -L "$entry/SKILL.md" ] && [ ! -e "$entry/SKILL.md" ]; then
    rm -f "$entry/SKILL.md" 2>/dev/null || true
    rmdir "$entry" 2>/dev/null && removed=$((removed + 1)) || true
  fi
done

if [ "$removed" -gt 0 ]; then
  echo "  [v1.1.4.0] Cleaned $removed dangling context-save/restore skill link(s); use /handoff going forward."
fi

exit 0
