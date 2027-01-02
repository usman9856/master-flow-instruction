param(
  [ValidateSet('codex', 'opencode', 'cursor', 'antigravity', 'all')]
  [string]$Harness = 'all',
  [string]$WorkspaceRoot = '',
  [switch]$PruneOthers
)

$ErrorActionPreference = 'Stop'
$hub = $PSScriptRoot
$userRoot = $env:USERPROFILE
$roles = @('planner', 'developer', 'test-writer', 'testing', 'security', 'audit')
$activeSkills = @(
  'pav-orchestrator', 'planner-agent', 'developer-agent', 'test-writer-agent',
  'testing-agent', 'security-agent', 'audit-agent', 'egm-draft', 'egm-review',
  'egm-drift-report', 'unslop-ui', 'unslop-writing', 'test-driven-development',
  'react-testing-best-practices', 'agent-reach'
)
$externalTargets = @{
  'egm-draft' = Join-Path $hub 'external\elephant-goldfish-model\skills\egm-draft'
  'egm-review' = Join-Path $hub 'external\elephant-goldfish-model\skills\egm-review'
  'egm-drift-report' = Join-Path $hub 'external\elephant-goldfish-model\skills\egm-drift-report'
  'unslop-ui' = Join-Path $hub 'external\unslop-ui\skills\unslop-ui'
  'unslop-writing' = Join-Path $hub 'external\unslop-writing'
  'test-driven-development' = Join-Path $hub 'external\superpowers\skills\test-driven-development'
  'react-testing-best-practices' = Join-Path $hub 'external\react-skills\skills\react-testing-best-practices'
  'agent-reach' = Join-Path $hub 'external\agent-reach'
}
$pavWorkflows = @('pav-plan.md', 'pav-dev.md', 'pav-test-write.md', 'pav-verify.md', 'pav-security.md', 'pav-audit.md')

function Ensure-Dir([string]$Path) {
  if (-not (Test-Path -LiteralPath $Path)) {
    New-Item -ItemType Directory -Path $Path -Force | Out-Null
  }
}

function Get-LinkTarget([System.IO.FileSystemInfo]$Item) {
  if (-not $Item.Target) { return '' }
  return ([string]($Item.Target | Select-Object -First 1)).TrimEnd('\')
}

function Ensure-Junction([string]$Link, [string]$Target) {
  if (-not (Test-Path -LiteralPath $Target)) { throw "Missing junction target: $Target" }
  $expected = $Target.TrimEnd('\')
  if (Test-Path -LiteralPath $Link) {
    $item = Get-Item -LiteralPath $Link -Force
    $resolved = Get-LinkTarget $item
    $isCorrect = ($item.LinkType -in @('Junction', 'SymbolicLink')) -and ($resolved -eq $expected)
    if (-not $isCorrect) {
      if ($item.LinkType -in @('Junction', 'SymbolicLink')) {
        cmd /c "rmdir `"$Link`"" | Out-Null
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

function Convert-ToSlash([string]$Path) {
  return ($Path -replace '\\', '/')
}

function Get-HubSlash { return (Convert-ToSlash $hub) }

function Expand-HubText([string]$Text) {
  $hubSlash = Get-HubSlash
  $cursorHome = Convert-ToSlash (Join-Path $userRoot '.cursor')
  $workspaceSlash = ''
  if ($WorkspaceRoot) { $workspaceSlash = Convert-ToSlash ((Resolve-Path -LiteralPath $WorkspaceRoot).Path) }
  $multiLine = ''
  $multiBlock = ''
  if ($workspaceSlash) {
    $multiLine = "- ``$hubSlash/MULTI_REPO_WORKSPACE.md`` when the session is a multi-repo parent workspace"
    $multiBlock = @"
## Multi-repo workspace

When opened at a parent workspace that contains sibling repositories, follow ``$hubSlash/MULTI_REPO_WORKSPACE.md``. The parent workspace is not a Git repository unless it is explicitly a monorepo. Use ``git -C <repo-or-worktree-path>``. Create worktrees only for affected repos under the parent ``.worktrees`` folder, cut from the base branch confirmed by workflow discovery. Store shared specs and gate reports in the parent task folder. Implement and verify producer contracts before consumer work.
"@
  } else {
    $multiLine = "- ``$hubSlash/MULTI_REPO_WORKSPACE.md`` only after a parent workspace is configured with -WorkspaceRoot"
    $multiBlock = @"
## Multi-repo workspace

Single-repo sessions keep task artifacts in ``.agent/``. Configure a parent workspace with bootstrap ``-WorkspaceRoot`` before using shared multi-repo task artifacts.
"@
  }
  $expanded = $Text.Replace('{{HUB_PATH}}', $hubSlash).Replace('{{CURSOR_HOME}}', $cursorHome).Replace('{{MULTI_REPO_INSTRUCTION_LINE}}', $multiLine).Replace('{{MULTI_REPO_WORKSPACE_BLOCK}}', $multiBlock).Replace('<instruction-hub>', $hubSlash)
  if ($workspaceSlash) {
    $expanded = $expanded.Replace('<WorkspaceRoot>', $workspaceSlash).Replace('{{WORKSPACE_ROOT}}', $workspaceSlash)
  }
  return $expanded
}

function Write-HydratedFile([string]$Source, [string]$Destination) {
  Ensure-Dir (Split-Path -Parent $Destination)
  $text = Get-Content -LiteralPath $Source -Raw
  [IO.File]::WriteAllText($Destination, (Expand-HubText $text), (New-Object Text.UTF8Encoding($false)))
}

function Reset-DeployDir([string]$Path) {
  $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
  if ($item -and ($item.LinkType -in @('Junction', 'SymbolicLink'))) {
    cmd /c "rmdir `"$Path`"" | Out-Null
  }
  Ensure-Dir $Path
}

function Copy-HydratedTree([string]$SourceDir, [string]$DestinationDir, [string]$Filter) {
  Reset-DeployDir $DestinationDir
  Get-ChildItem -LiteralPath $SourceDir -File -Filter $Filter | ForEach-Object {
    Write-HydratedFile $_.FullName (Join-Path $DestinationDir $_.Name)
  }
}

function Test-Selected([string]$Name) {
  return ($Harness -eq 'all') -or ($Harness -eq $Name)
}

Ensure-Dir (Join-Path $hub 'skills')
foreach ($skill in $activeSkills) {
  $skillPath = Join-Path $hub "skills\$skill"
  if ($externalTargets.ContainsKey($skill)) {
    $target = $externalTargets[$skill]
    if (-not (Test-Path -LiteralPath (Join-Path $target 'SKILL.md'))) {
      throw "External skill is missing SKILL.md: $target"
    }
    Ensure-Junction $skillPath $target
  } elseif (-not (Test-Path -LiteralPath (Join-Path $skillPath 'SKILL.md'))) {
    throw "Local skill is missing SKILL.md: $skillPath"
  }
}

if ($WorkspaceRoot) {
  if (-not (Test-Path -LiteralPath $WorkspaceRoot)) {
    New-Item -ItemType Directory -Path $WorkspaceRoot -Force | Out-Null
  }
  $workspaceFull = (Resolve-Path -LiteralPath $WorkspaceRoot).Path
  $taskDir = Join-Path $workspaceFull '.active-tasks'
  Ensure-Dir $taskDir
  $ignorePath = Join-Path $taskDir '.gitignore'
  if (-not (Test-Path -LiteralPath $ignorePath)) {
    [IO.File]::WriteAllText($ignorePath, "*`n!.gitignore`n", (New-Object Text.UTF8Encoding($false)))
  }
  $workspaceAgents = Join-Path $workspaceFull 'AGENTS.md'
  if (-not (Test-Path -LiteralPath $workspaceAgents)) {
    $agentsText = @"
# Parent workspace

Shared cross-repo task artifacts live in ``$(Convert-ToSlash $taskDir)/<task-slug>/``.
Read ``$(Get-HubSlash)/MULTI_REPO_WORKSPACE.md`` for multi-repo single-chat rules.
Before creating any branch or worktree, inspect each child repository's ``.github/workflows/*.yml`` and remote branches.
The instruction hub is read-only. Do not write plans, reports, or logs into it.
"@
    [IO.File]::WriteAllText($workspaceAgents, $agentsText, (New-Object Text.UTF8Encoding($false)))
  }
}

Ensure-Dir (Join-Path $userRoot '.agents\skills')
foreach ($skill in $activeSkills) {
  Ensure-Junction (Join-Path $userRoot ".agents\skills\$skill") (Join-Path $hub "skills\$skill")
}

if (Test-Selected 'codex') {
  Copy-HydratedTree (Join-Path $hub 'agents\codex') (Join-Path $userRoot '.codex\agents') '*.toml'
  Write-HydratedFile (Join-Path $hub 'MASTER_GLOBAL_INSTRUCTIONS.md') (Join-Path $userRoot '.codex\AGENTS.md')
  $configPath = Join-Path $userRoot '.codex\config.toml'
  $config = if (Test-Path -LiteralPath $configPath) { Get-Content -Raw $configPath } else { '' }
  if ($config -notmatch '(?ms)^\[agents\]\s*\r?\n') {
    Add-Content -LiteralPath $configPath -Value "`n[agents]`nmax_threads = 6`nmax_depth = 1`n" -Encoding UTF8
  } else {
    $config = [regex]::Replace($config, '(?ms)(\[agents\]\s*\r?\n).*?(?=\r?\n\[|\z)', "`$1max_threads = 6`nmax_depth = 1`n")
    [IO.File]::WriteAllText($configPath, $config, (New-Object Text.UTF8Encoding($false)))
  }
}

if (Test-Selected 'opencode') {
  $opencodeDir = Join-Path $userRoot '.config\opencode'
  Ensure-Dir $opencodeDir
  $agentsLink = Join-Path $opencodeDir 'agents'
  $agentsItem = Get-Item -LiteralPath $agentsLink -Force -ErrorAction SilentlyContinue
  if ($agentsItem -and ($agentsItem.LinkType -in @('Junction', 'SymbolicLink'))) {
    cmd /c "rmdir `"$agentsLink`"" | Out-Null
  }
  Ensure-Dir $agentsLink
  Copy-HydratedTree (Join-Path $hub 'agents\opencode') $agentsLink '*.md'
  Write-HydratedFile (Join-Path $hub 'MASTER_GLOBAL_INSTRUCTIONS.md') (Join-Path $opencodeDir 'AGENTS.md')

  $configPath = Join-Path $opencodeDir 'opencode.json'
  $existing = $null
  if (Test-Path -LiteralPath $configPath) {
    $existing = Get-Content -LiteralPath $configPath -Raw | ConvertFrom-Json
  }
  if (-not $existing) {
    $existing = [pscustomobject]@{ '$schema' = 'https://opencode.ai/config.json' }
  }
  $hubSlash = Get-HubSlash
  $instructions = @(
    "$hubSlash/MASTER_GLOBAL_INSTRUCTIONS.md",
    "$hubSlash/MULTI_REPO_WORKSPACE.md"
  )
  $existing | Add-Member -NotePropertyName instructions -NotePropertyValue $instructions -Force
  $kept = @()
  if ($existing.permissions) {
    $kept = @($existing.permissions | Where-Object {
      -not ($_.action -eq 'external_directory' -and $_.effect -eq 'allow')
    })
  }
  $allows = @(
    [pscustomobject]@{ action = 'external_directory'; resource = "$hubSlash/*"; effect = 'allow' },
    [pscustomobject]@{ action = 'external_directory'; resource = "$hubSlash/**"; effect = 'allow' }
  )
  if ($WorkspaceRoot) {
    $workspaceSlash = Convert-ToSlash ((Resolve-Path -LiteralPath $WorkspaceRoot).Path)
    $allows += [pscustomobject]@{ action = 'external_directory'; resource = "$workspaceSlash/*"; effect = 'allow' }
    $allows += [pscustomobject]@{ action = 'external_directory'; resource = "$workspaceSlash/**"; effect = 'allow' }
  }
  $existing | Add-Member -NotePropertyName permissions -NotePropertyValue (@($kept) + $allows) -Force
  $json = $existing | ConvertTo-Json -Depth 20
  [IO.File]::WriteAllText($configPath, $json, (New-Object Text.UTF8Encoding($false)))
}

if (Test-Selected 'cursor') {
  $cursorDir = Join-Path $userRoot '.cursor'
  Ensure-Dir $cursorDir
  Ensure-Dir (Join-Path $cursorDir 'rules')
  $cursorAgents = Join-Path $cursorDir 'agents'
  $cursorAgentsItem = Get-Item -LiteralPath $cursorAgents -Force -ErrorAction SilentlyContinue
  if ($cursorAgentsItem -and ($cursorAgentsItem.LinkType -in @('Junction', 'SymbolicLink'))) {
    cmd /c "rmdir `"$cursorAgents`"" | Out-Null
  }
  Ensure-Dir $cursorAgents
  Copy-HydratedTree (Join-Path $hub 'agents\cursor') $cursorAgents '*.md'
  Ensure-Junction (Join-Path $cursorDir 'skills') (Join-Path $hub 'skills')
  Write-HydratedFile (Join-Path $hub 'templates\AGENTS.md') (Join-Path $cursorDir 'AGENTS.md')
  Write-HydratedFile (Join-Path $hub 'templates\00-master-flow.mdc') (Join-Path $cursorDir 'rules\00-master-flow.mdc')
}

if (Test-Selected 'antigravity') {
  $geminiDir = Join-Path $userRoot '.gemini'
  Ensure-Dir $geminiDir
  Ensure-Dir (Join-Path $geminiDir 'antigravity\global_workflows')
  Write-HydratedFile (Join-Path $hub 'agents\antigravity\GEMINI.md') (Join-Path $geminiDir 'GEMINI.md')
  foreach ($wf in $pavWorkflows) {
    Write-HydratedFile (Join-Path $hub "agents\antigravity\global_workflows\$wf") (Join-Path $geminiDir "antigravity\global_workflows\$wf")
  }
  Ensure-Junction (Join-Path $geminiDir 'antigravity\skills') (Join-Path $hub 'skills')
}

# Previous installer also wired Claude markdown agents. Keep that layout for harness all.
if ($Harness -eq 'all') {
  Copy-HydratedTree (Join-Path $hub 'agents\markdown') (Join-Path $userRoot '.claude\agents') '*.md'
  Write-HydratedFile (Join-Path $hub 'MASTER_GLOBAL_INSTRUCTIONS.md') (Join-Path $userRoot '.claude\CLAUDE.md')
}

if ($PruneOthers -and $Harness -ne 'all') {
  $harnessFiles = @{
    codex = @('agents\codex')
    opencode = @('agents\opencode', 'opencode.json')
    cursor = @('agents\cursor', 'templates\00-master-flow.mdc')
    antigravity = @('agents\antigravity')
  }
  foreach ($name in @('codex', 'opencode', 'cursor', 'antigravity')) {
    if ($name -eq $Harness) { continue }
    foreach ($rel in $harnessFiles[$name]) {
      $path = Join-Path $hub $rel
      if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Recurse -Force }
    }
  }
}

$errors = New-Object System.Collections.Generic.List[string]
foreach ($skill in $activeSkills) {
  $skillMd = Join-Path $hub "skills\$skill\SKILL.md"
  if (-not (Test-Path -LiteralPath $skillMd)) { $errors.Add("Unresolved hub skill: $skillMd") }
  $userSkill = Join-Path $userRoot ".agents\skills\$skill\SKILL.md"
  if (-not (Test-Path -LiteralPath $userSkill)) { $errors.Add("Unresolved shared skill: $userSkill") }
}

if (Test-Selected 'codex') {
  foreach ($role in $roles) {
    $path = Join-Path $userRoot ".codex\agents\$role.toml"
    if (-not (Test-Path -LiteralPath $path)) { $errors.Add("Missing Codex role: $path") }
  }
  if (-not (Test-Path -LiteralPath (Join-Path $userRoot '.codex\AGENTS.md'))) { $errors.Add('Missing Codex AGENTS.md') }
}
if (Test-Selected 'opencode') {
  foreach ($role in $roles) {
    $path = Join-Path $userRoot ".config\opencode\agents\$role.md"
    if (-not (Test-Path -LiteralPath $path)) { $errors.Add("Missing OpenCode role: $path") }
  }
  if (-not (Test-Path -LiteralPath (Join-Path $userRoot '.config\opencode\AGENTS.md'))) { $errors.Add('Missing OpenCode AGENTS.md') }
  if (-not (Test-Path -LiteralPath (Join-Path $userRoot '.config\opencode\opencode.json'))) { $errors.Add('Missing OpenCode config') }
}
if (Test-Selected 'cursor') {
  foreach ($role in $roles) {
    $path = Join-Path $userRoot ".cursor\agents\$role.md"
    if (-not (Test-Path -LiteralPath $path)) { $errors.Add("Missing Cursor role: $path") }
  }
  foreach ($skill in $activeSkills) {
    $path = Join-Path $userRoot ".cursor\skills\$skill\SKILL.md"
    if (-not (Test-Path -LiteralPath $path)) { $errors.Add("Unresolved Cursor skill: $path") }
  }
  if (-not (Test-Path -LiteralPath (Join-Path $userRoot '.cursor\rules\00-master-flow.mdc'))) { $errors.Add('Missing Cursor global rule') }
  if (-not (Test-Path -LiteralPath (Join-Path $userRoot '.cursor\AGENTS.md'))) { $errors.Add('Missing Cursor AGENTS.md') }
}
if (Test-Selected 'antigravity') {
  if (-not (Test-Path -LiteralPath (Join-Path $userRoot '.gemini\GEMINI.md'))) { $errors.Add('Missing Antigravity GEMINI.md') }
  foreach ($wf in $pavWorkflows) {
    $path = Join-Path $userRoot ".gemini\antigravity\global_workflows\$wf"
    if (-not (Test-Path -LiteralPath $path)) { $errors.Add("Missing Antigravity workflow: $path") }
  }
  foreach ($skill in $activeSkills) {
    $path = Join-Path $userRoot ".gemini\antigravity\skills\$skill\SKILL.md"
    if (-not (Test-Path -LiteralPath $path)) { $errors.Add("Unresolved Antigravity skill: $path") }
  }
}

if ($errors.Count -gt 0) {
  $errors | ForEach-Object { Write-Output $_ }
  throw "Bootstrap verification failed ($($errors.Count) issue(s))."
}

Write-Output "Hub: $hub"
Write-Output "Harness: $Harness"
Write-Output "Roles: $($roles -join ', ')"
Write-Output "Skills: $($activeSkills.Count)"
Write-Output 'Bootstrap verification passed.'
