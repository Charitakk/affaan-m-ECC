---
name: safety-guard
description: Careful mode for risky work. Confirm before destructive commands (rm -rf, force push, reset --hard, DROP TABLE, Remove-Item -Recurse) and optionally keep edits inside one folder. Use on production systems, during migrations or deploys, in long autonomous runs, or when the user says "be careful" or "only touch X".
---

# Safety Guard

Adapted from the ECC repo (`skills/safety-guard`, MIT). The ECC version
describes PreToolUse hooks that the repo does not ship, so this version is an
honest behaviour skill: Claude follows these rules itself. For a hard block that
works even if Claude ignores a skill, use permission `deny` rules in
`settings.json` (see the end).

## When to Use

- Working on production systems, live data, or shared infrastructure.
- Migrations, deploys, data fixes, or bulk file operations.
- Long autonomous or auto-mode runs.
- The user says "be careful", "don't break anything", or "only touch folder X".

## How It Works

### Mode 1: Careful (default when this skill is active)

Before running any command that matches the list below, stop and tell the user
what it will do, what it affects, and a safer alternative. Run it only after
the user confirms in this conversation.

Watched commands:

- `rm -rf`, `rm -r` on `/`, `~`, `$HOME`, the project root, or a wildcard
- PowerShell: `Remove-Item -Recurse -Force`, `rd /s /q`, `del /s /q`, `Format-Volume`
- `git push --force` or `-f` (suggest `--force-with-lease`), `git reset --hard`,
  `git checkout .`, `git restore .`, `git clean -fd`, `git branch -D`
- Anything with `--no-verify`
- `DROP TABLE`, `DROP DATABASE`, `TRUNCATE`, `DELETE` without `WHERE`
- `docker system prune`, `docker volume rm`, `kubectl delete`, `terraform destroy`
- `chmod -R 777`, `icacls ... /grant Everyone:F`
- `npm publish`, `pip upload`/`twine upload`, any release or deploy command
- Registry edits (`reg delete`, `Remove-ItemProperty HKLM:`) and `Set-ExecutionPolicy`

Safer alternatives to offer: move to a backup folder instead of deleting,
`git stash` instead of reset, `--force-with-lease`, a `SELECT` first to count the
rows a `DELETE` would hit, `--dry-run` or `-WhatIf` flags.

### Mode 2: Freeze (only when the user names a folder)

When the user says "only edit `src/api`" (or similar), treat every Write or Edit
outside that folder as blocked. Reading anywhere is still fine. If a change
outside the folder seems necessary, stop and ask.

### Mode 3: Guard

Careful plus Freeze together. Use for autonomous runs on sensitive code.

### Turning it off

The user says "safety guard off" or "you can stop asking". Confirm in one line
and continue normally.

## Examples

**Cleanup request.** User: "Delete the old build folders."
Claude: "This would run `rm -rf dist build .next` in `C:/Users/you/app`, removing
three folders (about 400 MB). Safer: move them to `../_trash/` first. Go ahead with
the delete?"

**Freeze.** User: "Fix the login bug, only touch `src/auth`."
Claude edits files in `src/auth/` only. When the fix also needs a change in
`src/routes/index.ts`, Claude stops and asks.

**Force push.** Claude proposes `git push --force-with-lease` instead of
`git push --force`, and explains why.

## Hard blocks (optional, not installed)

A skill is guidance. To make Claude Code itself refuse some commands, add
`deny` rules to `%USERPROFILE%\.claude\settings.json` under `permissions`,
for example `"Bash(git push --force:*)"` or `"Bash(rm -rf:*)"`. Prefix matching
can be bypassed by reordering flags, so treat these as a seatbelt, not a guarantee.
