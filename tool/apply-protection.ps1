# Applies the branch ruleset in tool/main-protection.json to a GitHub repo.
#
#   .\tool\apply-protection.ps1                       # current repo, default rules
#   .\tool\apply-protection.ps1 -Repo owner/name
#
# Requires: gh CLI, authenticated (`gh auth login`), with `repo` scope.
# Uses PowerShell-native JSON parsing so it behaves the same on any shell.

[CmdletBinding()]
param(
  [string]$Repo,
  [string]$RulesetFile = (Join-Path $PSScriptRoot 'main-protection.json')
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path $RulesetFile)) {
  throw "Ruleset file not found: $RulesetFile"
}

if (-not $Repo) {
  $Repo = gh repo view --json nameWithOwner -q .nameWithOwner
  if (-not $Repo) { throw 'Could not detect repo. Pass -Repo owner/name.' }
}

$desired = Get-Content -Raw $RulesetFile | ConvertFrom-Json
$name = $desired.name

Write-Host "Target repo : $Repo" -ForegroundColor Cyan
Write-Host "Ruleset     : $name" -ForegroundColor Cyan

$existing = @(gh api "repos/$Repo/rulesets" | ConvertFrom-Json) |
  Where-Object { $_.name -eq $name } |
  Select-Object -First 1

if ($existing) {
  gh api --method PUT "repos/$Repo/rulesets/$($existing.id)" --input $RulesetFile | Out-Null
  Write-Host "Updated existing ruleset #$($existing.id)." -ForegroundColor Yellow
}
else {
  $created = gh api --method POST "repos/$Repo/rulesets" --input $RulesetFile | ConvertFrom-Json
  Write-Host "Created new ruleset #$($created.id)." -ForegroundColor Green
}

Write-Host "`nActive rulesets:" -ForegroundColor Cyan
gh api "repos/$Repo/rulesets" | ConvertFrom-Json | ForEach-Object {
  '  #{0}  {1}  [{2}]' -f $_.id, $_.name, $_.enforcement
}
