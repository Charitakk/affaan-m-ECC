---
name: verification-loop
description: Run a six-phase check of finished work (build, types, lint, tests with coverage, secret scan, diff review) and report PASS or FAIL. Use after a feature or refactor, before a commit or PR, or when asked to verify.
---

# Verification Loop

Adapted from the ECC repo (`skills/verification-loop`, MIT). Made
package-manager-neutral and safe for Windows 11, where Claude Code's Bash tool
runs in Git Bash.

## When to Use

- A feature or significant change is finished.
- Before a commit, push or pull request.
- After a refactor.
- The user asks to verify, check, or confirm the work is ready.

## How It Works

Work out the project's commands first. Read `package.json` scripts,
`pyproject.toml`, `Makefile`, CI workflow files, or CLAUDE.md. Use the project's
own commands rather than guessing. Detect the package manager from the lock
file: `package-lock.json` (npm), `pnpm-lock.yaml` (pnpm), `yarn.lock` (yarn),
`bun.lockb` or `bun.lock` (bun).

Run each phase in the Bash tool. Skip a phase that does not apply and say so
in the report; never mark a skipped phase as PASS.

Start each command block with `set -o pipefail` so a failing command is not
hidden by the pipe. Use `sed -n '1,40p'` rather than `head` to trim output, so
the command reads its whole output and keeps the real exit code.

### Phase 1: Build

```bash
set -o pipefail
npm run build 2>&1 | tail -30      # or pnpm build / yarn build / bun run build
```

If the build fails, stop, fix it, and start again.

### Phase 2: Type check

```bash
set -o pipefail
npx --no-install tsc --noEmit 2>&1 | sed -n '1,40p'   # TypeScript
pyright 2>&1 | sed -n '1,40p'                          # Python (or mypy .)
```

Report every type error. Fix the critical ones before continuing.

### Phase 3: Lint

```bash
set -o pipefail
npm run lint 2>&1 | sed -n '1,40p'
ruff check . 2>&1 | sed -n '1,40p'
```

### Phase 4: Tests with coverage

```bash
set -o pipefail
npm test -- --coverage 2>&1 | tail -50
pytest --cov 2>&1 | tail -50
```

Report total, passed, failed, and coverage. Target 80% coverage unless the
project sets its own threshold.

### Phase 5: Secret and debug scan

Prefer the Grep tool. In Bash, exclude dependency and build folders:

```bash
grep -rnE "(sk-[A-Za-z0-9]{20,}|api[_-]?key\s*[:=]|-----BEGIN [A-Z ]*PRIVATE KEY)" \
  --exclude-dir={node_modules,.git,dist,build,.venv,venv} . | sed -n '1,20p'
grep -rn "console\.log" --include="*.ts" --include="*.tsx" --include="*.js" \
  --exclude-dir={node_modules,dist,build} src/ 2>/dev/null | sed -n '1,20p'
```

Also check that no `.env` or credentials file is staged: `git status --short`.

### Phase 6: Diff review

```bash
git status --short
git diff --stat
git diff --cached --stat
```

Review each changed file for unintended edits, missing error handling, and
edge cases.

## Output

```
VERIFICATION REPORT
==================
Build:     PASS | FAIL | SKIPPED
Types:     PASS | FAIL (X errors) | SKIPPED
Lint:      PASS | FAIL (X warnings) | SKIPPED
Tests:     PASS | FAIL (X/Y passed, Z% coverage) | SKIPPED
Security:  PASS | FAIL (X findings)
Diff:      X files changed

Overall:   READY | NOT READY for PR

Issues to fix:
1. ...
```

## Examples

**After a feature.** "Run the verification loop." Claude reads `package.json`,
finds `pnpm-lock.yaml`, runs `pnpm build`, `pnpm exec tsc --noEmit`,
`pnpm lint`, `pnpm test -- --coverage`, scans for secrets, reviews the diff,
and prints the report.

**Python project with no build step.** Build is SKIPPED; types via `pyright`,
lint via `ruff`, tests via `pytest --cov`.

**Long session.** Run the loop after each finished component, not after every
small edit. Invoke it directly with `/verification-loop`.

## Windows notes

- Run these in the Bash tool (Git Bash). If you are in PowerShell instead, use
  `Select-String -Path src\* -Pattern "console.log" -Recurse` style equivalents,
  and check `$LASTEXITCODE` after each command.
- `pyright`, `ruff` and `pytest` must be on PATH in the active virtual
  environment; activate it first or call `python -m pytest`.
