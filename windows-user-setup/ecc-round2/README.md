# ECC picks, round 2

Six more pieces from the everything-claude-code fork (commit fbe84e92), picked for a Windows 11 + cloud
Claude Code setup. Each one installs on its own. The visual proposal page explains each item.

| # | Item | Type | Goes to | Notes |
|---|------|------|---------|-------|
| 1 | Statusline | script (4 JS + VERSION) | `~/.claude/ecc-statusline/` | Also needs a `statusLine` block in settings.json (see below) |
| 2 | Context7 | MCP plugin | Claude Code plugins | Not in this folder: run the two `/plugin` commands below |
| 3 | config-gc | skill | `~/.claude/skills/config-gc/` | Adapted: Windows section (Node/PowerShell instead of jq) |
| 4 | /aside | command | `~/.claude/commands/aside.md` | Unchanged |
| 5 | /learn | command | `~/.claude/commands/learn.md` | Unchanged |
| 6 | living-docs-governance | skill | `~/.claude/skills/living-docs-governance/` | Unchanged |

## Install

```powershell
.\install-ecc-round2.ps1                          # dry run: shows what would happen
.\install-ecc-round2.ps1 -Items aside,learn -Apply  # install chosen items
```

The script backs up anything it replaces to `~/.claude/backups/ecc-round2-<stamp>/` and never edits
settings.json, hooks or MCP config.

### Statusline settings (item 1)

```json
"statusLine": { "type": "command", "command": "node ~/.claude/ecc-statusline/scripts/hooks/ecc-statusline.js" },
"env": { "ECC_STATUSLINE_USAGE": "1" }
```

Forward slashes and `~` are required: Claude Code runs statusline commands through Git Bash on Windows.
Leave out `ECC_STATUSLINE_USAGE` for the one-line compact view. `ECC_BAR_GLYPHS=ascii` switches to ASCII bars.

### Context7 (item 2)

Inside Claude Code:

```text
/plugin marketplace add upstash/context7
/plugin install context7@context7-marketplace
```

Restart, run `/mcp`, pick Context7, sign in. This makes the installed documentation-lookup skill work.

## Tested

- Statusline: ran standalone from this folder on sample input (compact and usage modes, and empty input). Works with Node only.
- Install script: not run in real PowerShell (no pwsh in the cloud container).

## Left out this round

skill-stocktake (bash + jq scripts), token-saving env settings (separate decision), contexts/ modes (thin),
/prune and /evolve (need continuous-learning-v2).

ECC is MIT licensed; see LICENSE-ECC.
