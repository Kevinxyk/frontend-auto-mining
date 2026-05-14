param(
    [Parameter(Mandatory = $true)]
    [string]$RunId,

    [Parameter(Mandatory = $true)]
    [string]$BundlePath
)

$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$runDir = Join-Path $repoRoot "runs\$RunId"
$manualDir = Join-Path $runDir "raw\manual-import"
$bundleInbox = Join-Path $manualDir "bundles"

if (-not (Test-Path $runDir)) {
    throw "Run directory not found: $runDir"
}

if (-not (Test-Path $BundlePath)) {
    throw "Bundle path not found: $BundlePath"
}

New-Item -ItemType Directory -Force -Path $bundleInbox | Out-Null

$resolvedBundle = Resolve-Path $BundlePath
$bundleItem = Get-Item $resolvedBundle

if (-not $bundleItem.PSIsContainer) {
    throw "Bundle path must be a directory: $resolvedBundle"
}

$targetDir = Join-Path $bundleInbox $bundleItem.Name

if (Test-Path $targetDir) {
    throw "Bundle already imported into run: $targetDir"
}

Copy-Item -LiteralPath $bundleItem.FullName -Destination $targetDir -Recurse

$summaryPath = Join-Path $manualDir "manual-import.json"
$summary = $null

if (Test-Path $summaryPath) {
    $summary = Get-Content -Raw $summaryPath | ConvertFrom-Json
} else {
    $summary = [pscustomobject]@{
        run_id = $RunId
        target_url = ""
        reason = ""
        prepared_at = Get-Date -Format "yyyy-MM-ddTHH:mm:ssK"
        folders = @()
        status = "waiting_for_user_files"
        imported_bundles = @()
    }
}

if (-not ($summary.PSObject.Properties.Name -contains "imported_bundles")) {
    $summary | Add-Member -NotePropertyName imported_bundles -NotePropertyValue @()
}

$importRecord = [pscustomobject]@{
    name = $bundleItem.Name
    source_path = $bundleItem.FullName
    imported_to = $targetDir
    imported_at = Get-Date -Format "yyyy-MM-ddTHH:mm:ssK"
}

$summary.imported_bundles = @($summary.imported_bundles) + $importRecord
$summary.status = "bundle_imported"
$summary | ConvertTo-Json -Depth 8 | Set-Content $summaryPath

Write-Output "Imported capture bundle to $targetDir"
