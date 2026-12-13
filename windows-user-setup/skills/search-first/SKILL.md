---
name: search-first
description: Research before writing code. Check the repo, package registries, MCP servers, installed skills and GitHub for an existing solution, then adopt, extend or build. Use when starting a feature, adding a dependency or integration, or about to write a utility that may already exist.
---

# Search First: research before you code

Adapted from the ECC repo (`skills/search-first`, MIT). Uses tools every Claude
Code install has, and works on Windows 11.

## When to Use

- Starting a feature that likely has existing solutions.
- Adding a dependency or integration.
- The user asks to "add X" and you are about to write code.
- Before creating a new utility, helper or abstraction.

## How It Works

### Step 0: Check which search channels you have

Only check the channels that matter for the task. If one is missing, say so in
the result. Never report "nothing found" for a channel you could not search.

| Channel | How to check | If missing |
|---------|--------------|------------|
| This repo | Grep and Glob tools | (always available) |
| Package registry | `npm view <pkg>`, `python -m pip index versions <pkg>` | Use web search and official docs |
| GitHub | `gh --version`, then `gh search repos` or `gh search code` | Use web search |
| MCP servers | Your tool list; `claude mcp list` | Use official docs or web search |
| Installed skills | `ls "$HOME/.claude/skills"` and the project's `.claude/skills` | Say no local skills were found |
| Web and docs | WebSearch and WebFetch tools | Rely on registry metadata only |

### Step 1: Define the need

Write one or two lines: what functionality, which language or framework, and
any constraints (license, size, no network, Windows support).

### Step 2: Search

Quick mode, for small needs:

1. Does it already exist in this repo? Grep the relevant modules and tests.
2. Is it a common problem? Search npm or PyPI.
3. Is there an MCP server or a tool you already have for it?
4. Is there an installed skill for it?
5. Is there a maintained GitHub project or template?

Full mode, for non-trivial needs: run the searches above in parallel, or hand
them to a general-purpose subagent with this prompt (only if the user allows
subagents):

```
Research existing tools for: [DESCRIPTION]
Language/framework: [LANG]
Constraints: [ANY]
Search: npm/PyPI, MCP servers, Claude Code skills, GitHub
Return: a short comparison table and one recommendation
```

### Step 3: Evaluate

Score each candidate on: fit, maintenance (recent releases, open issues),
adoption, docs, license (MIT or Apache preferred), dependency weight, and
Windows support.

### Step 4: Decide

| Signal | Action |
|--------|--------|
| Exact match, maintained, permissive license | **Adopt**: install and use it directly |
| Partial match, good foundation | **Extend**: install it and write a thin wrapper |
| Several weak matches | **Compose**: combine two or three small packages |
| Nothing suitable | **Build**: write custom code, informed by what you found |

State the decision and the reason before writing code.

### Step 5: Implement

Install the package, configure the MCP server, or write the smallest custom
code that does the job.

## Examples

**Dead-link checking for Markdown.**
Need: find broken links in `.md` files. Search npm "markdown link check".
Found `markdown-link-check` and `textlint-rule-no-dead-link`. Decision: adopt
`markdown-link-check`; no custom code.

**HTTP client with retries.**
Need: retries and timeouts. Found `got` (Node) and `httpx` with a retry
transport (Python). Decision: adopt with retry config; no wrapper class.

**Config validation.**
Need: validate JSON config against a schema. Found `ajv-cli`. Decision: adopt
plus extend: install it and write one schema file.

## Anti-patterns

- Writing a utility without checking whether one exists.
- Ignoring MCP servers or tools that already do the job.
- Reporting "nothing found" when a search channel was unavailable.
- Wrapping a library so heavily it loses its benefits.
- Installing a large package for one small feature.
