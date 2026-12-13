# ECC skills for Windows 11: strategic-compact, verification-loop, search-first

Three skills adapted from the ECC repo (MIT, see `LICENSE-ECC`) for a
user-level install in `%USERPROFILE%\.claude\skills\`. Nothing here has been
installed on your PC yet.

## What each skill does

| Skill | What it does | When Claude uses it |
|-------|--------------|---------------------|
| `strategic-compact` | Tells Claude when to suggest `/compact` (at phase boundaries, never mid-task) and to save the plan to a file first | Long sessions, phase changes, or when the optional hook's reminder appears |
| `verification-loop` | Runs build, type check, lint, tests with coverage, a secret scan and a diff review, then prints a PASS/FAIL report | After a feature or refactor, before a commit or PR, or with `/verification-loop` |
| `search-first` | Before writing code, checks the repo, npm/PyPI, MCP servers, installed skills and GitHub, then picks adopt, extend or build | Starting a feature, adding a dependency, or about to write a helper |

## What changed from the ECC originals

- **All three:** removed ECC-only references (plugin install paths, a
  `/verify` command and `researcher` agent you won't have, third-party MCP
  plugs and social links). Added the "When to Use / How It Works / Examples"
  layout and tighter descriptions so they trigger reliably.
- **strategic-compact:** dropped an unverifiable claim about a specific
  Claude Code version; kept the advice to write plans to a file because todo
  lists may not exist. Rewrote the hook setup for Windows (see below).
- **verification-loop:** package-manager neutral (detects npm, pnpm, yarn, bun
  from the lock file); skipped phases report SKIPPED instead of PASS; the
  secret scan excludes `node_modules`, `.git`, build and venv folders and looks
  for private keys too; replaced `git diff HEAD~1` (fails on a repo's first
  commit) with `git status` and staged/unstaged stats; added PowerShell notes.
- **search-first:** uses built-in Grep/Glob instead of requiring `rg`, uses a
  general-purpose subagent only when you allow subagents, adds Windows support
  as an evaluation criterion, and uses `markdown-link-check` in the first example.

## Windows notes

- Claude Code's Bash tool and hook commands run in **Git Bash** on Windows,
  so the `bash` snippets in the skills work as written.
- In hook commands use **forward slashes and `$HOME`**. Backslash paths like
  `C:\Users\...` get mangled by Git Bash.
- The optional hook needs **Node.js 18+** on PATH (`node --version`).
- Don't install these if you later install the full ECC plugin: the plugin
  ships the same skills and hook, and duplicates run twice.

## Install (PowerShell)

Download and unzip `ecc-skills.zip`, open PowerShell in the unzipped folder, then:

```powershell
$dest = "$env:USERPROFILE\.claude\skills"
New-Item -ItemType Directory -Force $dest | Out-Null
Copy-Item -Recurse -Force .\skills\* $dest
Get-ChildItem $dest
```

Restart Claude Code, then type `/` and check that the three skills are listed.

### Optional: compaction reminder hook

```powershell
$scripts = "$env:USERPROFILE\.claude\scripts"
New-Item -ItemType Directory -Force $scripts | Out-Null
Copy-Item -Recurse -Force .\hook\scripts\* $scripts
```

Then merge this into `%USERPROFILE%\.claude\settings.json` (keep any existing
hooks; add the entry to an existing `PreToolUse` list if you have one):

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

The hook was tested standalone in a Linux container: it prints a
`[StrategicCompact]` note at the context and tool-call thresholds and always
exits 0. It has not yet been run on your Windows machine.

## Uninstall

```powershell
Remove-Item -Recurse "$env:USERPROFILE\.claude\skills\strategic-compact",
  "$env:USERPROFILE\.claude\skills\verification-loop",
  "$env:USERPROFILE\.claude\skills\search-first"
```

For the hook, remove the `suggest-compact` entry from `settings.json` and delete
`%USERPROFILE%\.claude\scripts\hooks\suggest-compact.js`.

---

# Extras (second batch, 2026-12-13)

Windows-adapted copies are in `extras/`. Installed to the laptop on 2026-12-13
together with a wider pick (see "What's on the laptop" below).

| File | Goes to | What it does | Changes from ECC |
|------|---------|--------------|------------------|
| `skills/safety-guard` | `.claude\skills\` | Confirms before destructive commands; can keep edits inside one folder | Rewritten: the ECC version describes hooks the repo doesn't ship. Now a behaviour skill with Windows/PowerShell commands added, plus a note on `settings.json` deny rules |
| `skills/mcp-dependency-review` | `.claude\skills\` | Flags MCP servers that pull unpinned packages (`@latest`, ranges, untagged Docker) without running them | Added where Claude Code keeps user MCP config on Windows; dropped an external link |
| `skills/codebase-onboarding` | `.claude\skills\` | Maps an unfamiliar repo and drafts a starter CLAUDE.md | Added Windows notes; asks before writing CLAUDE.md |
| `commands/save-session.md` | `.claude\commands\` | Saves where you left off to `.claude\session-data\` | Removed reference to an ECC script; PowerShell folder command; no secrets in session files |
| `commands/resume-session.md` | `.claude\commands\` | Loads the latest saved session and briefs you | Windows path notes |
| `agents/silent-failure-hunter.md` | `.claude\agents\` | Finds swallowed errors and hiding fallbacks | Trigger description, grep patterns, read-only |
| `agents/refactor-cleaner.md` | `.claude\agents\` | Removes dead code in small tested batches | No longer "proactive"; commits only when asked; Python `vulture` added |

Skipped on purpose: continuous-learning (deprecated; its replacement needs
hooks and background scripts), and the rule files that auto-call agents you
don't have (`agents.md`, `development-workflow.md`, `hooks.md`).

## What's on the laptop (C:\Users\<you>\.claude)

- skills: strategic-compact, verification-loop, search-first, context-budget,
  codebase-onboarding, documentation-lookup, safety-guard, mcp-dependency-review
- commands: /checkpoint, /save-session, /resume-session, /security-scan
- agents: security-reviewer, silent-failure-hunter, refactor-cleaner, architect
- rules\ecc\: code-review, coding-style, git-workflow, patterns, performance,
  security, testing (strict defaults: 80% coverage, small functions; edit or
  delete files there if they get in the way)
- Not changed: settings.json, hooks, MCP servers.

Notes: documentation-lookup needs the Context7 MCP server to be useful.
/security-scan runs `npx ecc-agentshield` (downloads an npm package; Claude Code
asks first).
