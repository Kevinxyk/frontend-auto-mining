param(
    [Parameter(Mandatory = $true)]
    [string]$RunId,

    [switch]$UpdateAbstractTokens
)

$ErrorActionPreference = "Stop"

function Get-TopCounts {
    param(
        [System.Collections.IEnumerable]$Values,
        [int]$Top = 12
    )

    if ($null -eq $Values) {
        return @()
    }

    return @(
        $Values |
        Where-Object { -not [string]::IsNullOrWhiteSpace($_) } |
        Group-Object |
        Sort-Object -Property Count, Name -Descending |
        Select-Object -First $Top |
        ForEach-Object {
            [pscustomobject]@{
                value = $_.Name
                count = $_.Count
            }
        }
    )
}

function Normalize-Color {
    param([string]$Value)

    $normalized = ""
    if ($null -ne $Value) {
        $normalized = $Value.Trim().ToLowerInvariant()
    }

    if ([string]::IsNullOrWhiteSpace($normalized)) {
        return $null
    }

    if ($normalized -in @("transparent", "inherit", "initial", "unset", "currentcolor", "none")) {
        return $null
    }

    return $normalized
}

function Get-RegExMatches {
    param(
        [string]$Text,
        [string]$Pattern,
        [switch]$NormalizeColorValues
    )

    $values = New-Object System.Collections.Generic.List[string]
    foreach ($match in [regex]::Matches($Text, $Pattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase -bor [System.Text.RegularExpressions.RegexOptions]::Multiline)) {
        if ($match.Groups.Count -gt 1) {
            $candidate = $match.Groups[1].Value.Trim()
        } else {
            $candidate = $match.Value.Trim()
        }

        if ($NormalizeColorValues) {
            $candidate = Normalize-Color $candidate
        }

        if (-not [string]::IsNullOrWhiteSpace($candidate)) {
            $values.Add($candidate)
        }
    }

    return $values
}

function Get-ValueTokens {
    param(
        [string]$Text,
        [string]$Pattern
    )

    $values = New-Object System.Collections.Generic.List[string]
    foreach ($match in [regex]::Matches($Text, $Pattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase -bor [System.Text.RegularExpressions.RegexOptions]::Multiline)) {
        $rawValue = $match.Groups[1].Value
        foreach ($token in [regex]::Matches($rawValue, '-?\d*\.?\d+(?:px|rem|em|vh|vw|%)')) {
            $values.Add($token.Value.ToLowerInvariant())
        }
    }

    return $values
}

function Read-InlineStyleSources {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$JsonPaths
    )

    $sources = New-Object System.Collections.Generic.List[object]

    foreach ($jsonPath in $JsonPaths) {
        try {
            $items = Get-Content -Raw $jsonPath | ConvertFrom-Json
            foreach ($item in @($items)) {
                $text = $item.text
                if (-not [string]::IsNullOrWhiteSpace($text)) {
                    $sources.Add([pscustomobject]@{
                            source_type = "inline-style"
                            path        = $jsonPath
                            text        = $text
                        })
                }
            }
        } catch {
            Write-Warning ("Failed to parse inline styles from {0}: {1}" -f $jsonPath, $_.Exception.Message)
        }
    }

    return $sources
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$runDir = Join-Path $repoRoot "runs\$RunId"
$analysisDir = Join-Path $runDir "analysis"
$abstractDir = Join-Path $runDir "abstract"
$rawDir = Join-Path $runDir "raw"

if (-not (Test-Path $runDir)) {
    throw "Run directory not found: $runDir"
}

New-Item -ItemType Directory -Force -Path $analysisDir | Out-Null
New-Item -ItemType Directory -Force -Path $abstractDir | Out-Null

$cssFiles = @()
$cssFiles += Get-ChildItem -Path (Join-Path $rawDir "source-tree") -Recurse -File -Filter *.css -ErrorAction SilentlyContinue
$cssFiles += Get-ChildItem -Path (Join-Path $rawDir "manual-import\css") -Recurse -File -Filter *.css -ErrorAction SilentlyContinue
$cssFiles += Get-ChildItem -Path (Join-Path $rawDir "manual-import\bundles") -Recurse -File -Filter *.css -ErrorAction SilentlyContinue

$inlineStyleJsons = @()
$inlineStyleJsons += Get-ChildItem -Path (Join-Path $rawDir "manual-import\bundles") -Recurse -File -Filter inline-styles.json -ErrorAction SilentlyContinue

$styleSources = New-Object System.Collections.Generic.List[object]

foreach ($file in $cssFiles | Sort-Object FullName -Unique) {
    $text = Get-Content -Raw $file.FullName
    if (-not [string]::IsNullOrWhiteSpace($text)) {
        $styleSources.Add([pscustomobject]@{
                source_type = "css-file"
                path        = $file.FullName
                text        = $text
            })
    }
}

foreach ($item in Read-InlineStyleSources -JsonPaths ($inlineStyleJsons.FullName | Sort-Object -Unique)) {
    $styleSources.Add($item)
}

if ($styleSources.Count -eq 0) {
    throw "No CSS or inline style sources found for run: $RunId"
}

$allText = ($styleSources | ForEach-Object { $_.text }) -join "`n"

$colorValues = New-Object System.Collections.Generic.List[string]
foreach ($value in Get-RegExMatches -Text $allText -Pattern '(#[0-9a-f]{3,8}\b|rgba?\([^)]+\)|hsla?\([^)]+\))' -NormalizeColorValues) {
    $colorValues.Add($value)
}

$fontFamilies = Get-RegExMatches -Text $allText -Pattern 'font-family\s*:\s*([^;}{]+)'
$fontSizes = Get-RegExMatches -Text $allText -Pattern 'font-size\s*:\s*([^;}{]+)'
$lineHeights = Get-RegExMatches -Text $allText -Pattern 'line-height\s*:\s*([^;}{]+)'
$spacingValues = Get-ValueTokens -Text $allText -Pattern '(?:margin(?:-(?:top|right|bottom|left))?|padding(?:-(?:top|right|bottom|left))?|gap|row-gap|column-gap)\s*:\s*([^;}{]+)'
$radiusValues = Get-ValueTokens -Text $allText -Pattern 'border-radius\s*:\s*([^;}{]+)'
$shadowValues = Get-RegExMatches -Text $allText -Pattern '(?:box-shadow|text-shadow)\s*:\s*([^;}{]+)'
$customProperties = @(
    [regex]::Matches($allText, '--([a-z0-9_-]+)\s*:\s*([^;}{]+)', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase) |
    ForEach-Object {
        [pscustomobject]@{
            name  = $_.Groups[1].Value
            value = $_.Groups[2].Value.Trim()
        }
    }
)

$topColors = Get-TopCounts -Values @($colorValues) -Top 16
$topFontFamilies = Get-TopCounts -Values @($fontFamilies) -Top 8
$topFontSizes = Get-TopCounts -Values @($fontSizes) -Top 10
$topLineHeights = Get-TopCounts -Values @($lineHeights) -Top 10
$topSpacing = Get-TopCounts -Values @($spacingValues) -Top 12
$topRadius = Get-TopCounts -Values @($radiusValues) -Top 10
$topShadows = Get-TopCounts -Values @($shadowValues) -Top 8
$topCustomProperties = @(
    $customProperties |
    Group-Object name, value |
    Sort-Object Count -Descending |
    Select-Object -First 20 |
    ForEach-Object {
        [pscustomobject]@{
            name  = $_.Group[0].name
            value = $_.Group[0].value
            count = $_.Count
        }
    }
)

$evidence = [pscustomobject]@{
    run_id = $RunId
    generated_at = Get-Date -Format "yyyy-MM-ddTHH:mm:ssK"
    sources = [pscustomobject]@{
        css_file_count = @($styleSources | Where-Object { $_.source_type -eq "css-file" }).Count
        inline_style_source_count = @($styleSources | Where-Object { $_.source_type -eq "inline-style" }).Count
        files = @(
            $styleSources |
            Select-Object source_type, path,
            @{ Name = "length"; Expression = { $_.text.Length } }
        )
    }
    summary = [pscustomobject]@{
        color_matches = $colorValues.Count
        font_family_matches = $fontFamilies.Count
        font_size_matches = $fontSizes.Count
        line_height_matches = $lineHeights.Count
        spacing_matches = $spacingValues.Count
        radius_matches = $radiusValues.Count
        shadow_matches = $shadowValues.Count
        custom_property_matches = $customProperties.Count
    }
    top = [pscustomobject]@{
        colors = $topColors
        font_families = $topFontFamilies
        font_sizes = $topFontSizes
        line_heights = $topLineHeights
        spacing = $topSpacing
        radius = $topRadius
        shadows = $topShadows
        custom_properties = $topCustomProperties
    }
}

$suggestedTokens = [pscustomobject]@{
    colors = [ordered]@{}
    typography = [ordered]@{
        fontFamilies = @($topFontFamilies)
        fontSizes = @($topFontSizes)
        lineHeights = @($topLineHeights)
    }
    spacing = [ordered]@{
        common = @($topSpacing)
    }
    radius = [ordered]@{
        common = @($topRadius)
    }
    shadow = [ordered]@{
        common = @($topShadows)
    }
    customProperties = @($topCustomProperties)
}

$colorKeys = @(
    "primary",
    "secondary",
    "accent",
    "surface",
    "surfaceAlt",
    "text",
    "textMuted",
    "line",
    "success",
    "warning",
    "danger",
    "info"
)

for ($i = 0; $i -lt [Math]::Min($colorKeys.Count, $topColors.Count); $i++) {
    $suggestedTokens.colors[$colorKeys[$i]] = $topColors[$i].value
}

$evidencePath = Join-Path $analysisDir "style-evidence.json"
$derivedTokensPath = Join-Path $abstractDir "style-tokens.source-derived.json"

$evidence | ConvertTo-Json -Depth 8 | Set-Content $evidencePath
$suggestedTokens | ConvertTo-Json -Depth 8 | Set-Content $derivedTokensPath

if ($UpdateAbstractTokens) {
    $targetPath = Join-Path $abstractDir "style-tokens.json"
    $suggestedTokens | ConvertTo-Json -Depth 8 | Set-Content $targetPath
}

Write-Output "Wrote style evidence to $evidencePath"
Write-Output "Wrote source-derived tokens to $derivedTokensPath"
if ($UpdateAbstractTokens) {
    Write-Output "Updated abstract/style-tokens.json"
}
