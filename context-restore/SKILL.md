---
name: context-restore
version: 1.1.0
description: |
  (Deprecated — use /handoff.) Saving and restoring working context is now unified under
  the single /handoff skill. This alias remains so existing /context-restore muscle memory
  keeps working; it simply routes to /handoff restore.
  Use when asked to "resume", "restore context", "where was I", or "pick up where I left
  off" — all of which now run /handoff restore. (gstack)
allowed-tools:
  - Bash
  - Read
  - Glob
  - Grep
  - AskUserQuestion
triggers:
  - resume where i left off
  - restore context
  - where was i
  - pick up where i left off
  - context restore
---
<!-- AUTO-GENERATED from SKILL.md.tmpl — do not edit directly -->
<!-- Regenerate: bun run gen:skill-docs -->

# /context-restore — Deprecated (use /handoff)

Context save/restore is now one skill: **/handoff**. This alias is kept so `/context-restore`
still works; it routes to the equivalent `/handoff` mode.

**Invoke `/handoff` via the Skill tool, then stop:**

- `/context-restore` → run **`/handoff restore`** (loads the most recent saved context across all
  branches; also surfaces a committed `HANDOFF.md` if one exists).
- `/context-restore <title-fragment|number>` → run **`/handoff restore <title-fragment|number>`**.

Tell the user once that `/context-restore` has merged into `/handoff`, then carry out the request via
`/handoff restore`. Do not duplicate the restore logic here — `/handoff` owns it.
