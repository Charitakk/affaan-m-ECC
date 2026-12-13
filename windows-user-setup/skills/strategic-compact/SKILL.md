---
name: strategic-compact
description: Decide when to run /compact at logical task boundaries instead of waiting for auto-compaction. Use in long sessions, when switching task phases (research, plan, build, test), or when a [StrategicCompact] reminder appears.
---

# Strategic Compact

Adapted from the ECC repo (`skills/strategic-compact`, MIT). Trimmed for a
user-level install on Windows 11; the optional reminder hook is described at the end.

## When to Use

- A long session is getting close to its context limit.
- A multi-phase task is moving from one phase to the next (research, plan, build, test).
- You are switching to an unrelated task in the same session.
- A milestone is done and new work is starting.
- Answers are getting slower or less coherent (context pressure).
- A `[StrategicCompact]` reminder shows up from the optional hook.

## How It Works

Auto-compaction fires at an arbitrary point, often mid-task, and can drop the
details you still need. Compacting yourself at a natural boundary keeps what matters.

### Decision guide

| Phase transition | Compact? | Why |
|------------------|----------|-----|
| Research to planning | Yes | Research is bulky; the plan is the distilled output |
| Planning to implementation | Yes | Once the plan is written to a file, free the space for code |
| Implementation to testing | Maybe | Keep if tests touch recent code; compact if the focus changes |
| Debugging to next feature | Yes | Debug traces pollute unrelated work |
| Mid-implementation | No | Losing file paths, names and partial state is costly |
| After a failed approach | Yes | Clear the dead-end reasoning before the next attempt |

### What survives compaction

| Survives | Lost |
|----------|------|
| CLAUDE.md files and rules | Intermediate reasoning |
| Files on disk (plans, notes) | Contents of files read earlier |
| Auto-memory and memory files | Multi-step conversation detail |
| Git state (commits, branches) | Tool call history |
| | Preferences stated only in chat |

**Do not count on a todo or task list surviving.** Some Claude Code versions and
models do not have those tools at all. Write the plan to a file (for example
`PLAN.md` or `docs/plan.md`) before compacting. A file survives on every version.

### Steps

1. Check the decision guide. If you are mid-implementation, do not compact.
2. Write anything you still need to a file: the plan, open questions, file paths,
   decisions, and preferences the user stated in chat.
3. Suggest the compaction to the user with a focus message, for example
   `/compact Keep the auth plan in PLAN.md; next step is the middleware`.
   Only the user can run `/compact`; you suggest it.
4. After compaction, re-read the plan file before continuing.

## Examples

**Research done, about to build.**
"Research is finished and the plan is in `PLAN.md`. This is a good point to run
`/compact Implement step 1 of PLAN.md next` so the build starts with a clean context."

**Halfway through a refactor, reminder fires.**
Ignore it for now. Finish the current change set, commit, then suggest compacting.

**Dead end.**
"The caching approach failed. I've noted why in `NOTES.md`. Compacting now clears
that reasoning before we try the queue-based approach."

## Keeping context lean (background)

- CLAUDE.md files are loaded every session. Keep them short.
- Each loaded skill adds roughly 1 to 5K tokens. Avoid overlapping skills.
- Do not keep the same rules in both `~/.claude/rules/` and a project's `.claude/rules/`.
- Large file reads and tool results are the fastest way to fill the window.

## Optional: reminder hook (Windows 11)

ECC ships a small Node.js hook, `suggest-compact.js`, that runs before each
Edit or Write and adds a `[StrategicCompact]` note when:

- the real context size passes about 160K tokens (200K window) or 250K (1M window),
  then again every 60K more; or
- the session passes 50 tool calls, then every 25 more.

It never blocks a tool call and always exits 0. It needs Node.js 18+.

On Windows, Claude Code runs hook commands through Git Bash, so use forward
slashes and `$HOME` in the command. Backslash paths get mangled. Add to
`%USERPROFILE%\.claude\settings.json` (merge with any existing `hooks` block):

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          { "type": "command", "command": "node \"$HOME/.claude/scripts/hooks/suggest-compact.js\"" }
        ]
      }
    ]
  }
}
```

Settings via environment variables (optional):

- `COMPACT_THRESHOLD`: tool calls before the first note (default 50).
- `COMPACT_CONTEXT_THRESHOLD`: context tokens before the first note; `0` turns this signal off.
- `COMPACT_CONTEXT_INTERVAL`: extra tokens before it repeats (default 60000).
- `ECC_CONTEXT_WINDOW_TOKENS`: set the real window size if auto-detection guesses wrong.

Do not add this hook if the full ECC plugin is installed: the plugin already
registers it, and two copies would run twice.
