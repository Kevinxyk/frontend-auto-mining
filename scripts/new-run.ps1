param(
    [Parameter(Mandatory = $true)]
    [string]$SiteId,

    [Parameter(Mandatory = $true)]
    [string]$TargetUrl,

    [string]$Analyst = "codex",

    [string]$Date = (Get-Date -Format "yyyy-MM-dd")
)

$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$templateDir = Join-Path $repoRoot "runs\_template"
$runId = "$Date-$SiteId"
$runDir = Join-Path $repoRoot "runs\$runId"

if (-not (Test-Path $templateDir)) {
    throw "Run template directory not found: $templateDir"
}

if (Test-Path $runDir) {
    throw "Run directory already exists: $runDir"
}

Copy-Item -Path $templateDir -Destination $runDir -Recurse

$taskFile = Join-Path $runDir "meta\task.json"
$task = Get-Content -Raw $taskFile | ConvertFrom-Json
$task.run_id = $runId
$task.site_id = $SiteId
$task.target_url = $TargetUrl
$task.collected_at = Get-Date -Format "yyyy-MM-ddTHH:mm:ssK"
$task.analyst = $Analyst
$task.status = "initialized"
$task.notes = @("Run scaffold created from runs/_template")
$task | ConvertTo-Json -Depth 5 | Set-Content $taskFile

Write-Output "Created run scaffold: $runDir"
