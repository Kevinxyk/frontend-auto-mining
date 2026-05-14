param(
    [Parameter(Mandatory = $true)]
    [string]$RunId,

    [string]$Reason = "Automatic collection blocked or incomplete",

    [string]$TargetUrl = ""
)

$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$runDir = Join-Path $repoRoot "runs\$RunId"
$manualDir = Join-Path $runDir "raw\manual-import"

if (-not (Test-Path $runDir)) {
    throw "Run directory not found: $runDir"
}

$folders = @(
    "bundles",
    "html",
    "css",
    "js",
    "img",
    "screenshots",
    "recordings",
    "notes"
)

foreach ($folder in $folders) {
    New-Item -ItemType Directory -Force -Path (Join-Path $manualDir $folder) | Out-Null
}

$instructionsPath = Join-Path $manualDir "README.md"
$instructionsTemplate = @'
# Manual Import Inbox

This folder is the fallback inbox for runs where automated collection was blocked or incomplete.

## Run Info

- Run ID: `{0}`
- Target URL: `{1}`
- Reason: `{2}`

## What To Put Here

- `bundles/`: entire exported capture folders copied directly from the browser extractor
- `html/`: saved page HTML, DOM exports, or copied rendered markup
- `css/`: stylesheet files, copied style blocks, or exported CSS bundles
- `js/`: page scripts or interaction-related client code when available
- `img/`: screenshots, extracted images, icons, and visual assets
- `screenshots/`: viewport screenshots for desktop/tablet/mobile
- `recordings/`: screen recordings or interaction walkthrough captures
- `notes/`: human notes explaining where each file came from and what is missing

## Minimum Useful Manual Package

Preferred:

1. One complete capture bundle placed into `bundles/`

Fallback:

1. One main HTML file or DOM snapshot
2. Related CSS files or copied computed styles
3. At least one desktop screenshot
4. A short note describing what could not be exported automatically

## Naming Guidance

- Prefer original filenames when possible.
- If the filename is unclear, prefix with order and purpose, such as:
  - `01-home.html`
  - `02-main.css`
  - `03-header.css`
  - `desktop-home.png`
  - `mobile-home.png`
  - `notes/export-context.md`

## After Files Are Added

Once files are placed here, the next analysis step should read this directory first and continue the normal abstraction flow.

If you already have a bundle folder exported by Website Extractor, the preferred path is to copy the whole folder into `bundles/` or use the bundle import script from the main repository.
'@

$instructions = $instructionsTemplate -f $RunId, $TargetUrl, $Reason

$instructions | Set-Content $instructionsPath

$summaryPath = Join-Path $manualDir "manual-import.json"
$summary = [pscustomobject]@{
    run_id      = $RunId
    target_url  = $TargetUrl
    reason      = $Reason
    prepared_at = Get-Date -Format "yyyy-MM-ddTHH:mm:ssK"
    folders     = $folders
    status      = "waiting_for_user_files"
}
$summary | ConvertTo-Json -Depth 4 | Set-Content $summaryPath

Write-Output "Prepared manual import inbox: $manualDir"
