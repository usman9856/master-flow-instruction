param([switch]$GlobalOnly)
$ErrorActionPreference = 'Stop'
& 'D:\master-flow-instruction\scripts\sync-setup.ps1' -GlobalOnly:$GlobalOnly

# Preserve and validate the OpenCode single-chat multi-repo setup.
$root = 'D:\master-flow-instruction'
$opencodeDir = Join-Path $env:USERPROFILE '.config\opencode'
$opencodeAgentsLink = Join-Path $opencodeDir 'agents'
$opencodeAgentsTarget = Join-Path $root 'agents\opencode'
$opencodeConfigPath = Join-Path $opencodeDir 'opencode.json'
$opencodeGlobalAgents = Join-Path $opencodeDir 'AGENTS.md'
$activeTasksDir = Join-Path $root '.active-tasks'
$roles = @('planner', 'developer', 'test-writer', 'testing', 'security', 'audit')
$activeSkills = @('pav-orchestrator', 'planner-agent', 'developer-agent', 'test-writer-agent', 'testing-agent', 'security-agent', 'audit-agent', 'egm-draft', 'egm-review', 'egm-drift-report', 'unslop-ui', 'unslop-writing', 'test-driven-development', 'react-testing-best-practices')
$requiredInstructions = @(
  'D:/master-flow-instruction/MASTER_GLOBAL_INSTRUCTIONS.md',
  'D:/master-flow-instruction/EJUNO_SINGLE_CHAT_WORKSPACE.md'
)
$requiredExternalAllow = @(
  'D:/master-flow-instruction/*',
  'D:/master-flow-instruction/**',
  'D:/eJuno/*',
  'D:/eJuno/**'
)
$errors = New-Object System.Collections.Generic.List[string]

if (-not (Test-Path -LiteralPath $activeTasksDir)) { New-Item -ItemType Directory -Path $activeTasksDir -Force | Out-Null }
if (-not (Test-Path -LiteralPath $opencodeDir)) { New-Item -ItemType Directory -Path $opencodeDir -Force | Out-Null }

$agentsItem = Get-Item -LiteralPath $opencodeAgentsLink -Force -ErrorAction SilentlyContinue
if (-not $agentsItem) {
  $errors.Add("Missing OpenCode agents junction: $opencodeAgentsLink")
} else {
  $resolvedTarget = if ($agentsItem.Target) { [string]($agentsItem.Target | Select-Object -First 1) } else { '' }
  $isLink = $agentsItem.LinkType -in @('Junction', 'SymbolicLink')
  if ((-not $isLink) -or ($resolvedTarget -and ($resolvedTarget.TrimEnd('\') -ne $opencodeAgentsTarget.TrimEnd('\')))) {
    $errors.Add("OpenCode agents link mismatch: $opencodeAgentsLink -> $resolvedTarget (expected $opencodeAgentsTarget)")
  }
}

foreach ($role in $roles) {
  $rolePath = Join-Path $opencodeAgentsTarget "$role.md"
  if (-not (Test-Path -LiteralPath $rolePath)) { $errors.Add("Missing OpenCode subagent file: $rolePath") }
}

if (-not (Test-Path -LiteralPath $opencodeGlobalAgents)) {
  $errors.Add("Missing OpenCode global instructions: $opencodeGlobalAgents")
}

if (-not (Test-Path -LiteralPath $opencodeConfigPath)) {
  $errors.Add("Missing OpenCode config: $opencodeConfigPath")
} else {
  try {
    $cfg = Get-Content -LiteralPath $opencodeConfigPath -Raw | ConvertFrom-Json
    $instructions = @($cfg.instructions)
    foreach ($required in $requiredInstructions) {
      if ($instructions -notcontains $required) { $errors.Add("opencode.json instructions missing: $required") }
    }
    $externalAllow = @()
    if ($cfg.permissions) {
      $externalAllow = @($cfg.permissions | Where-Object { $_.action -eq 'external_directory' -and $_.effect -eq 'allow' } | ForEach-Object { $_.resource })
    }
    foreach ($pattern in $requiredExternalAllow) {
      if ($externalAllow -notcontains $pattern) { $errors.Add("opencode.json missing external_directory allow: $pattern") }
    }
  } catch {
    $errors.Add("opencode.json is not valid JSON: $($_.Exception.Message)")
  }
}

$skillsDir = Join-Path $env:USERPROFILE '.agents\skills'
foreach ($skill in $activeSkills) {
  $skillPath = Join-Path $skillsDir $skill
  if (-not (Test-Path -LiteralPath $skillPath)) {
    $errors.Add("Missing skill junction: $skillPath")
  } elseif (-not (Test-Path -LiteralPath (Join-Path $skillPath 'SKILL.md'))) {
    $errors.Add("Unresolved skill junction (missing SKILL.md): $skillPath")
  }
}

if ($errors.Count -gt 0) {
  Write-Output 'OpenCode single-chat verification FAILED:'
  foreach ($err in $errors) { Write-Output " - $err" }
  throw "OpenCode single-chat setup validation failed ($($errors.Count) issue(s))."
}

# Validate Antigravity global wiring.
$geminiDir = Join-Path $env:USERPROFILE '.gemini'
$geminiGlobalRules = Join-Path $geminiDir 'GEMINI.md'
$antigravityDir = Join-Path $geminiDir 'antigravity'
$antigravitySkillsLink = Join-Path $antigravityDir 'skills'
$antigravitySkillsTarget = Join-Path $root 'skills'
$antigravityWorkflowsDir = Join-Path $antigravityDir 'global_workflows'
$pavWorkflows = @('pav-plan.md', 'pav-dev.md', 'pav-test-write.md', 'pav-verify.md', 'pav-security.md', 'pav-audit.md')

if (-not (Test-Path -LiteralPath $geminiGlobalRules)) {
  $errors.Add("Missing Antigravity global rules: $geminiGlobalRules")
} else {
  $geminiContent = Get-Content -LiteralPath $geminiGlobalRules -Raw
  if ($geminiContent -notmatch [regex]::Escape('D:\master-flow-instruction\MASTER_GLOBAL_INSTRUCTIONS.md')) {
    $errors.Add("GEMINI.md missing reference to D:\master-flow-instruction\MASTER_GLOBAL_INSTRUCTIONS.md")
  }
  if ($geminiContent -notmatch [regex]::Escape('D:\master-flow-instruction\EJUNO_SINGLE_CHAT_WORKSPACE.md')) {
    $errors.Add("GEMINI.md missing reference to D:\master-flow-instruction\EJUNO_SINGLE_CHAT_WORKSPACE.md")
  }
}

$agSkillsItem = Get-Item -LiteralPath $antigravitySkillsLink -Force -ErrorAction SilentlyContinue
if (-not $agSkillsItem) {
  $errors.Add("Missing Antigravity skills junction: $antigravitySkillsLink")
} else {
  $agResolvedTarget = if ($agSkillsItem.Target) { [string]($agSkillsItem.Target | Select-Object -First 1) } else { '' }
  $agIsLink = $agSkillsItem.LinkType -in @('Junction', 'SymbolicLink')
  if ((-not $agIsLink) -or ($agResolvedTarget -and ($agResolvedTarget.TrimEnd('\') -ne $antigravitySkillsTarget.TrimEnd('\')))) {
    $errors.Add("Antigravity skills link mismatch: $antigravitySkillsLink -> $agResolvedTarget (expected $antigravitySkillsTarget)")
  }
}

foreach ($skill in $activeSkills) {
  $agSkillMd = Join-Path (Join-Path $antigravitySkillsLink $skill) 'SKILL.md'
  if (-not (Test-Path -LiteralPath $agSkillMd)) {
    $errors.Add("Unresolved Antigravity skill SKILL.md: $agSkillMd")
  }
}

foreach ($wf in $pavWorkflows) {
  $wfPath = Join-Path $antigravityWorkflowsDir $wf
  if (-not (Test-Path -LiteralPath $wfPath)) {
    $errors.Add("Missing Antigravity global workflow: $wfPath")
  }
}

if ($errors.Count -gt 0) {
  Write-Output 'Antigravity global setup verification FAILED:'
  foreach ($err in $errors) { Write-Output " - $err" }
  throw "Antigravity global setup validation failed ($($errors.Count) issue(s))."
}

# Validate Cursor global wiring.
$cursorDir = Join-Path $env:USERPROFILE '.cursor'
$cursorRulesDir = Join-Path $cursorDir 'rules'
$cursorRulePath = Join-Path $cursorRulesDir '00-master-flow.mdc'
$cursorAgentsLink = Join-Path $cursorDir 'agents'
$cursorAgentsTarget = Join-Path $root 'agents\cursor'
$cursorSkillsLink = Join-Path $cursorDir 'skills'
$cursorSkillsTarget = Join-Path $root 'skills'
$cursorGlobalAgents = Join-Path $cursorDir 'AGENTS.md'

function Get-JunctionTarget([string]$Path) {
  $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
  if (-not $item) { return $null }
  $resolved = if ($item.Target) { [string]($item.Target | Select-Object -First 1) } else { '' }
  return [pscustomobject]@{
    Item = $item
    Target = $resolved.TrimEnd('\')
    IsLink = $item.LinkType -in @('Junction', 'SymbolicLink')
  }
}

if (-not (Test-Path -LiteralPath $cursorRulesDir)) {
  $errors.Add("Missing Cursor rules directory: $cursorRulesDir")
}

if (-not (Test-Path -LiteralPath $cursorRulePath)) {
  $errors.Add("Missing Cursor global rule: $cursorRulePath")
} else {
  $ruleContent = Get-Content -LiteralPath $cursorRulePath -Raw
  if ($ruleContent -notmatch '(?m)^alwaysApply:\s*true\s*$') {
    $errors.Add("Cursor global rule missing alwaysApply: true: $cursorRulePath")
  }
  foreach ($requiredRef in @(
      'D:\master-flow-instruction\MASTER_GLOBAL_INSTRUCTIONS.md',
      'D:\master-flow-instruction\EJUNO_SINGLE_CHAT_WORKSPACE.md',
      'pav-orchestrator',
      'unslop-ui',
      'test-driven-development',
      'react-testing-best-practices',
      'egm-draft',
      'egm-review',
      'egm-drift-report'
    )) {
    if ($ruleContent -notmatch [regex]::Escape($requiredRef)) {
      $errors.Add("Cursor global rule missing reference: $requiredRef")
    }
  }
}

$cursorAgentsInfo = Get-JunctionTarget $cursorAgentsLink
if (-not $cursorAgentsInfo) {
  $errors.Add("Missing Cursor agents junction: $cursorAgentsLink")
} elseif ((-not $cursorAgentsInfo.IsLink) -or ($cursorAgentsInfo.Target -and ($cursorAgentsInfo.Target -ne $cursorAgentsTarget.TrimEnd('\')))) {
  $errors.Add("Cursor agents link mismatch: $cursorAgentsLink -> $($cursorAgentsInfo.Target) (expected $cursorAgentsTarget)")
}

foreach ($role in $roles) {
  $rolePath = Join-Path $cursorAgentsLink "$role.md"
  $hubRolePath = Join-Path $cursorAgentsTarget "$role.md"
  if (-not (Test-Path -LiteralPath $hubRolePath)) {
    $errors.Add("Missing Cursor hub subagent file: $hubRolePath")
  }
  if (-not (Test-Path -LiteralPath $rolePath)) {
    $errors.Add("Missing Cursor subagent file: $rolePath")
  } else {
    $agentContent = Get-Content -LiteralPath $rolePath -Raw
    if ($agentContent -notmatch '(?m)^name:\s*\S+') {
      $errors.Add("Cursor subagent missing YAML name: $rolePath")
    }
    if ($agentContent -notmatch '(?m)^description:\s*\S+') {
      $errors.Add("Cursor subagent missing YAML description: $rolePath")
    }
    if ($agentContent -notmatch "(?m)^name:\s*$([regex]::Escape($role))\s*$") {
      $errors.Add("Cursor subagent name does not match role '$role': $rolePath")
    }
  }
}

$cursorSkillsInfo = Get-JunctionTarget $cursorSkillsLink
if (-not $cursorSkillsInfo) {
  $errors.Add("Missing Cursor skills junction: $cursorSkillsLink")
} elseif ((-not $cursorSkillsInfo.IsLink) -or ($cursorSkillsInfo.Target -and ($cursorSkillsInfo.Target -ne $cursorSkillsTarget.TrimEnd('\')))) {
  $errors.Add("Cursor skills link mismatch: $cursorSkillsLink -> $($cursorSkillsInfo.Target) (expected $cursorSkillsTarget)")
}

foreach ($skill in $activeSkills) {
  $skillMd = Join-Path (Join-Path $cursorSkillsLink $skill) 'SKILL.md'
  if (-not (Test-Path -LiteralPath $skillMd)) {
    $errors.Add("Unresolved Cursor skill SKILL.md: $skillMd")
  }
}

if (-not (Test-Path -LiteralPath $cursorGlobalAgents)) {
  $errors.Add("Missing Cursor global instructions: $cursorGlobalAgents")
}

if ($errors.Count -gt 0) {
  Write-Output 'Cursor global setup verification FAILED:'
  foreach ($err in $errors) { Write-Output " - $err" }
  throw "Cursor global setup validation failed ($($errors.Count) issue(s))."
}

Write-Output "OpenCode single-chat config verified: $opencodeConfigPath"
Write-Output "OpenCode subagents: $($roles -join ', ')"
Write-Output "OpenCode agents link: $opencodeAgentsLink -> $opencodeAgentsTarget"
Write-Output "Skill junctions verified: $($activeSkills.Count)"
Write-Output "Antigravity global rules verified: $geminiGlobalRules"
Write-Output "Antigravity skills link: $antigravitySkillsLink -> $antigravitySkillsTarget ($($activeSkills.Count) SKILL.md resolved)"
Write-Output "Antigravity global workflows verified: $($pavWorkflows -join ', ')"
Write-Output "Cursor global rule verified: $cursorRulePath (alwaysApply: true)"
Write-Output "Cursor subagents: $($roles -join ', ')"
Write-Output "Cursor agents link: $cursorAgentsLink -> $cursorAgentsTarget"
Write-Output "Cursor skills link: $cursorSkillsLink -> $cursorSkillsTarget ($($activeSkills.Count) SKILL.md resolved)"
Write-Output 'Launch: cd D:\eJuno && opencode'
