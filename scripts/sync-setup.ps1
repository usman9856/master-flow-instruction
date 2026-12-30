param([switch]$GlobalOnly)
$ErrorActionPreference = 'Stop'
$root = 'D:\master-flow-instruction'
$userRoot = $env:USERPROFILE
$activeSkills = @('pav-orchestrator','planner-agent','developer-agent','test-writer-agent','testing-agent','security-agent','audit-agent','egm-draft','egm-review','egm-drift-report','unslop-ui','unslop-writing','test-driven-development','react-testing-best-practices')
$roles = @('planner','developer','test-writer','testing','security','audit')
function Ensure-Dir([string]$Path) { if (-not (Test-Path -LiteralPath $Path)) { New-Item -ItemType Directory -Path $Path -Force | Out-Null } }
function Get-LinkTarget([System.IO.FileSystemInfo]$Item) {
  if (-not $Item.Target) { return '' }
  return ([string]($Item.Target | Select-Object -First 1)).TrimEnd('\')
}
function Ensure-Junction([string]$Link, [string]$Target) {
  $expected = $Target.TrimEnd('\')
  if (Test-Path -LiteralPath $Link) {
    $item = Get-Item -LiteralPath $Link -Force
    $resolved = Get-LinkTarget $item
    $isCorrect = ($item.LinkType -in @('Junction', 'SymbolicLink')) -and ($resolved -eq $expected)
    if (-not $isCorrect) {
      if ($item.LinkType -in @('Junction', 'SymbolicLink')) {
        cmd /c "rmdir `"$Link`"" | Out-Null
        if (Test-Path -LiteralPath $Link) { throw "Failed to remove existing link: $Link" }
      } else {
        Remove-Item -LiteralPath $Link -Recurse -Force
      }
    }
  }
  if (-not (Test-Path -LiteralPath $Link)) {
    Ensure-Dir (Split-Path -Parent $Link)
    New-Item -ItemType Junction -Path $Link -Target $Target | Out-Null
  }
}
function Remove-ExtraSkills([string]$Base, [string[]]$Keep) { if (-not (Test-Path -LiteralPath $Base)) { return }; foreach ($item in (Get-ChildItem -LiteralPath $Base -Force)) { if ($Keep -notcontains $item.Name) { Remove-Item -LiteralPath $item.FullName -Recurse -Force } } }
Ensure-Dir "$root\external"; Ensure-Dir "$root\skills"; Ensure-Dir "$userRoot\.agents\skills"; Ensure-Dir "$userRoot\.claude"; Ensure-Dir "$root\.active-tasks"; Ensure-Dir "$root\agents\opencode"; Ensure-Dir "$root\agents\cursor"; Ensure-Dir "$userRoot\.config\opencode"; Ensure-Dir "$root\agents\antigravity\global_workflows"; Ensure-Dir "$userRoot\.gemini\antigravity\global_workflows"; Ensure-Dir "$userRoot\.cursor"; Ensure-Dir "$userRoot\.cursor\rules"
Remove-ExtraSkills "$root\skills" $activeSkills
Remove-ExtraSkills "$userRoot\.agents\skills" $activeSkills
$externalTargets = @{ 'egm-draft' = "$root\external\elephant-goldfish-model\skills\egm-draft"; 'egm-review' = "$root\external\elephant-goldfish-model\skills\egm-review"; 'egm-drift-report' = "$root\external\elephant-goldfish-model\skills\egm-drift-report"; 'unslop-ui' = "$root\external\unslop-ui\skills\unslop-ui"; 'unslop-writing' = "$root\external\unslop-writing"; 'test-driven-development' = "$root\external\superpowers\skills\test-driven-development"; 'react-testing-best-practices' = "$root\external\react-skills\react-testing-best-practices" }
foreach ($skill in $activeSkills) { if ($externalTargets.ContainsKey($skill)) { Ensure-Junction "$root\skills\$skill" $externalTargets[$skill] } else { Ensure-Dir "$root\skills\$skill" }; Ensure-Junction "$userRoot\.agents\skills\$skill" "$root\skills\$skill" }
Ensure-Junction "$userRoot\.codex\agents" "$root\agents\codex"; Ensure-Junction "$userRoot\.cursor\agents" "$root\agents\cursor"; Ensure-Junction "$userRoot\.cursor\skills" "$root\skills"; Ensure-Junction "$userRoot\.claude\agents" "$root\agents\markdown"; Ensure-Junction "$userRoot\.config\opencode\agents" "$root\agents\opencode"; Ensure-Junction "$userRoot\.gemini\antigravity\skills" "$root\skills"
Copy-Item -LiteralPath "$root\MASTER_GLOBAL_INSTRUCTIONS.md" -Destination "$userRoot\.codex\AGENTS.md" -Force
Copy-Item -LiteralPath "$root\MASTER_GLOBAL_INSTRUCTIONS.md" -Destination "$userRoot\.claude\CLAUDE.md" -Force
Copy-Item -LiteralPath "$root\MASTER_GLOBAL_INSTRUCTIONS.md" -Destination "$userRoot\.cursor\AGENTS.md" -Force
Copy-Item -LiteralPath "$root\templates\00-master-flow.mdc" -Destination "$userRoot\.cursor\rules\00-master-flow.mdc" -Force
Copy-Item -LiteralPath "$root\agents\antigravity\GEMINI.md" -Destination "$userRoot\.gemini\GEMINI.md" -Force
$pavWorkflows = @('pav-plan.md','pav-dev.md','pav-test-write.md','pav-verify.md','pav-security.md','pav-audit.md')
foreach ($wf in $pavWorkflows) {
  Copy-Item -LiteralPath "$root\agents\antigravity\global_workflows\$wf" -Destination "$userRoot\.gemini\antigravity\global_workflows\$wf" -Force
}
foreach ($role in $roles) {
  $cursorAgent = Join-Path "$root\agents\cursor" "$role.md"
  if (-not (Test-Path -LiteralPath $cursorAgent)) { throw "Missing Cursor subagent definition: $cursorAgent" }
}
if (-not (Test-Path -LiteralPath "$root\templates\00-master-flow.mdc")) { throw "Missing Cursor global rule template: $root\templates\00-master-flow.mdc" }
$configPath = "$userRoot\.codex\config.toml"; $config = if (Test-Path -LiteralPath $configPath) { Get-Content -Raw $configPath } else { '' }; if ($config -notmatch '(?ms)^\[agents\]\s*\r?\n') { Add-Content -LiteralPath $configPath -Value "`n[agents]`nmax_threads = 6`nmax_depth = 1`n" -Encoding UTF8 } else { $config = [regex]::Replace($config, '(?ms)(\[agents\]\s*\r?\n).*?(?=\r?\n\[|\z)', "`$1max_threads = 6`nmax_depth = 1`n"); [IO.File]::WriteAllText($configPath, $config, (New-Object Text.UTF8Encoding($false))) }
Write-Output "AgentSetup synchronized: $root"; Write-Output "Roles: $($roles -join ', ')"; Write-Output "Active skills: $($activeSkills.Count)"; Write-Output "Global links: .agents/skills, .codex/agents, .cursor/agents, .cursor/skills, .claude, .config/opencode/agents, .gemini/antigravity/skills, .gemini/antigravity/global_workflows"; Write-Output "Cursor global rule: $userRoot\.cursor\rules\00-master-flow.mdc"; Write-Output "Antigravity global rules: $userRoot\.gemini\GEMINI.md"; Write-Output "OpenCode single-chat config preserved: $userRoot\.config\opencode\opencode.json + AGENTS.md"; Write-Output "Active task workspace: $root\.active-tasks"
