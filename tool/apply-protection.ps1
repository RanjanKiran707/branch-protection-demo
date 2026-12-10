# Applies the branch ruleset in tool/main-protection.json to a GitHub repo.
#
#   .\tool\apply-protection.ps1                       # current repo, default rules
#   .\tool\apply-protection.ps1 -Repo owner/name
#
# Requires: gh CLI, authenticated (`gh auth login`).

[CmdletBinding()]
param(
  [string]$Repo,
  [string]$RulesetFile = (Join-Path $PSScriptRoot 'main-protection.json')
)

$ErrorActionPreference = 'Stop'

if (-not $Repo) {
  $Repo = gh repo view --json nameWithOwner -q .nameWithOwner
  if (-not $Repo) { throw 'Could not detect repo. Pass -Repo owner/name.' }
}

Write-Host "Applying ruleset to $Repo ..." -ForegroundColor Cyan

$existing = gh api "repos/$Repo/rulesets" --jq '.[] | select(.name == "protect-main") | .id' 2>$null

if ($existing) {
  gh api --method PUT "repos/$Repo/rulesets/$existing" --input $RulesetFile | Out-Null
  Write-Host "Updated existing ruleset #$existing." -ForegroundColor Yellow
} else {
  gh api --method POST "repos/$Repo/rulesets" --input $RulesetFile | Out-Null
  Write-Host 'Created new ruleset.' -ForegroundColor Green
}

Write-Host "`nActive rulesets:" -ForegroundColor Cyan
gh api "repos/$Repo/rulesets" --jq '.[] | "  #\(.id)  \(.name)  [\(.enforcement)]"'
