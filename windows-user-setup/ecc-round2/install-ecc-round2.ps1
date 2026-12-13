<#
.SYNOPSIS
  Installs the "round 2" ECC picks into ~/.claude. Dry run unless -Apply.

.DESCRIPTION
  Items (pick with -Items, default = all):
    statusline   -> ~/.claude/ecc-statusline/  (files only; you add the statusLine block to settings.json yourself)
    config-gc    -> ~/.claude/skills/config-gc/
    living-docs  -> ~/.claude/skills/living-docs-governance/
    aside        -> ~/.claude/commands/aside.md
    learn        -> ~/.claude/commands/learn.md
  Anything it would overwrite is copied first to ~/.claude/backups/ecc-round2-<stamp>/.
  It never edits settings.json, hooks or MCP config.

.EXAMPLE
  .\install-ecc-round2.ps1                       # dry run, shows what would happen
  .\install-ecc-round2.ps1 -Items aside,learn -Apply
#>
param(
  [string[]]$Items = @('statusline', 'config-gc', 'living-docs', 'aside', 'learn'),
  [switch]$Apply
)

$ErrorActionPreference = 'Stop'
$src = $PSScriptRoot
$claude = Join-Path $HOME '.claude'
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backup = Join-Path $claude "backups\ecc-round2-$stamp"

$map = @{
  'statusline'  = @{ From = 'ecc-statusline';                 To = 'ecc-statusline' }
  'config-gc'   = @{ From = 'skills\config-gc';               To = 'skills\config-gc' }
  'living-docs' = @{ From = 'skills\living-docs-governance';  To = 'skills\living-docs-governance' }
  'aside'       = @{ From = 'commands\aside.md';              To = 'commands\aside.md' }
  'learn'       = @{ From = 'commands\learn.md';              To = 'commands\learn.md' }
}

if (-not $Apply) { Write-Host '[dry run] Nothing will be written. Add -Apply to install.' -ForegroundColor Yellow }

foreach ($item in $Items) {
  if (-not $map.ContainsKey($item)) { Write-Warning "Unknown item '$item' (skipped)"; continue }
  $from = Join-Path $src $map[$item].From
  $to = Join-Path $claude $map[$item].To
  if (-not (Test-Path $from)) { Write-Warning "Missing source $from (skipped)"; continue }

  if (Test-Path $to) {
    $bk = Join-Path $backup $map[$item].To
    Write-Host "backup  $to -> $bk"
    if ($Apply) {
      New-Item -ItemType Directory -Force -Path (Split-Path $bk) | Out-Null
      Copy-Item $to $bk -Recurse -Force
      if ((Get-Item $to).PSIsContainer) { Remove-Item $to -Recurse -Force }
    }
  }
  Write-Host "install $item -> $to" -ForegroundColor Green
  if ($Apply) {
    New-Item -ItemType Directory -Force -Path (Split-Path $to) | Out-Null
    Copy-Item $from $to -Recurse -Force
  }
}

if ($Items -contains 'statusline') {
  Write-Host ''
  Write-Host 'Statusline: add this to ~/.claude/settings.json yourself (or ask Claude to), then restart Claude Code:' -ForegroundColor Cyan
  Write-Host '  "statusLine": { "type": "command", "command": "node ~/.claude/ecc-statusline/scripts/hooks/ecc-statusline.js" }'
  Write-Host '  and for the usage bars, in the "env" block: "ECC_STATUSLINE_USAGE": "1"'
}
