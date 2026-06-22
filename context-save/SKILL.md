---
name: context-save
version: 1.1.0
description: |
  (Deprecated — use /handoff.) Saving and restoring working context is now unified under
  the single /handoff skill. This alias remains so existing /context-save muscle memory
  keeps working; it simply routes to /handoff.
  Use when asked to "save progress", "save state", "context save", or "save my work" —
  all of which now run /handoff quick (a fast ephemeral checkpoint). (gstack)
allowed-tools:
  - Bash
  - Read
  - Write
  - Glob
  - Grep
  - AskUserQuestion
triggers:
  - save progress
  - save state
  - save my work
  - context save
---
<!-- AUTO-GENERATED from SKILL.md.tmpl — do not edit directly -->
<!-- Regenerate: bun run gen:skill-docs -->

# /context-save — Deprecated (use /handoff)

Context save/restore is now one skill: **/handoff**. This alias is kept so `/context-save`
still works; it routes to the equivalent `/handoff` mode.

**Invoke `/handoff` via the Skill tool with the matching mode, then stop:**

- `/context-save` or `/context-save <title>` → run **`/handoff quick [title]`** (fast ephemeral
  checkpoint — same on-disk location, so nothing is lost).
- `/context-save list [--all]` → run **`/handoff list [--all]`**.
- For a thorough, committed handoff document, use **`/handoff`** (its default `save` mode writes a
  grounded `HANDOFF.md`).

Tell the user once that `/context-save` has merged into `/handoff`, then carry out the request via
`/handoff`. Do not duplicate the save logic here — `/handoff` owns it.
