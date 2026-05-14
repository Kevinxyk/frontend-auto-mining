param(
    [Parameter(Mandatory = $true)]
    [string]$RunId,

    [Parameter(Mandatory = $true)]
    [string]$TargetUrl,

    [string]$UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/123.0.0.0 Safari/537.36"
)

$ErrorActionPreference = "Stop"

function Resolve-AssetUrl {
    param(
        [Parameter(Mandatory = $true)]
        [string]$BaseUrl,
        [Parameter(Mandatory = $true)]
        [string]$Reference
    )

    if ([string]::IsNullOrWhiteSpace($Reference)) {
        return $null
    }

    if ($Reference.StartsWith("data:") -or $Reference.StartsWith("javascript:")) {
        return $null
    }

    if ($Reference -match '^[A-Za-z0-9+/=]+$') {
        return $null
    }

    return [System.Uri]::new([System.Uri]$BaseUrl, $Reference).AbsoluteUri
}

function Get-LocalPathForUrl {
    param(
        [Parameter(Mandatory = $true)]
        [System.Uri]$Uri,
        [Parameter(Mandatory = $true)]
        [string]$RootDir,
        [switch]$ForceHtmlIndex
    )

    $hostDir = Join-Path $RootDir $Uri.Host
    $segments = @()

    foreach ($segment in $Uri.AbsolutePath.Split('/')) {
        if (-not [string]::IsNullOrWhiteSpace($segment)) {
            $segments += $segment
        }
    }

    if ($ForceHtmlIndex -or $Uri.AbsolutePath.EndsWith('/')) {
        $segments += "index.html"
    } elseif ($segments.Count -eq 0) {
        $segments += "index.html"
    }

    $fileName = $segments[-1]
    $directorySegments = @()
    if ($segments.Count -gt 1) {
        $directorySegments = $segments[0..($segments.Count - 2)]
    }

    if (-not [string]::IsNullOrWhiteSpace($Uri.Query)) {
        $querySuffix = ($Uri.Query.TrimStart('?') -replace '[^A-Za-z0-9._-]', '_')
        if (-not [string]::IsNullOrWhiteSpace($querySuffix)) {
            $name = [System.IO.Path]::GetFileNameWithoutExtension($fileName)
            $ext = [System.IO.Path]::GetExtension($fileName)
            $fileName = "$name`__$querySuffix$ext"
        }
    }

    $directory = $hostDir
    foreach ($segment in $directorySegments) {
        $directory = Join-Path $directory $segment
    }

    New-Item -ItemType Directory -Force -Path $directory | Out-Null
    return (Join-Path $directory $fileName)
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$runDir = Join-Path $repoRoot "runs\$RunId"
$rawDir = Join-Path $runDir "raw"
$sourceTreeDir = Join-Path $rawDir "source-tree"

if (-not (Test-Path $runDir)) {
    throw "Run directory not found: $runDir"
}

New-Item -ItemType Directory -Force -Path $sourceTreeDir | Out-Null

$response = Invoke-WebRequest -Uri $TargetUrl -Headers @{ "User-Agent" = $UserAgent }
$html = $response.Content

$pageUri = [System.Uri]$TargetUrl
$htmlPath = Get-LocalPathForUrl -Uri $pageUri -RootDir $sourceTreeDir -ForceHtmlIndex
$html | Set-Content $htmlPath

$assets = New-Object System.Collections.Generic.List[object]
$seen = New-Object System.Collections.Generic.HashSet[string]

$assetPatterns = @(
    @{ type = "css"; regex = '<link[^>]+href="([^"]+\.css[^"]*)"'; multi = $false },
    @{ type = "js"; regex = '<script[^>]+src="([^"]+)"'; multi = $false },
    @{ type = "img"; regex = '<img[^>]+src="([^"]+)"'; multi = $false },
    @{ type = "img"; regex = '<source[^>]+srcset="([^"]+)"'; multi = $true }
)

foreach ($pattern in $assetPatterns) {
    $matches = [regex]::Matches($html, $pattern.regex, 'IgnoreCase')
    foreach ($match in $matches) {
        $values = @($match.Groups[1].Value)
        if ($pattern.multi) {
            $values = $match.Groups[1].Value.Split(',') | ForEach-Object {
                ($_ -split '\s+')[0].Trim()
            }
        }

        foreach ($value in $values) {
            if ([string]::IsNullOrWhiteSpace($value)) {
                continue
            }

            $resolved = Resolve-AssetUrl -BaseUrl $TargetUrl -Reference $value
            if ($null -eq $resolved) {
                continue
            }

            if ($seen.Add($resolved)) {
                $assets.Add([pscustomobject]@{
                        type = $pattern.type
                        url  = $resolved
                    })
            }
        }
    }
}

$manifest = New-Object System.Collections.Generic.List[object]
$headers = @{ "User-Agent" = $UserAgent }

foreach ($asset in $assets) {
    try {
        $assetUri = [System.Uri]$asset.url
        $localPath = Get-LocalPathForUrl -Uri $assetUri -RootDir $sourceTreeDir
        Invoke-WebRequest -Uri $asset.url -Headers $headers -OutFile $localPath

        $manifest.Add([pscustomobject]@{
                type       = $asset.type
                url        = $asset.url
                local_path = $localPath
                size       = (Get-Item $localPath).Length
                status     = "downloaded"
            })
    } catch {
        $manifest.Add([pscustomobject]@{
                type       = $asset.type
                url        = $asset.url
                local_path = $null
                size       = 0
                status     = "failed"
                error      = $_.Exception.Message
            })
    }
}

$summary = [pscustomobject]@{
    page_url     = $TargetUrl
    html_path    = $htmlPath
    downloaded   = @($manifest | Where-Object { $_.status -eq "downloaded" }).Count
    failed       = @($manifest | Where-Object { $_.status -eq "failed" }).Count
    asset_counts = @{
        css = @($manifest | Where-Object { $_.type -eq "css" -and $_.status -eq "downloaded" }).Count
        js  = @($manifest | Where-Object { $_.type -eq "js" -and $_.status -eq "downloaded" }).Count
        img = @($manifest | Where-Object { $_.type -eq "img" -and $_.status -eq "downloaded" }).Count
    }
    generated_at = Get-Date -Format "yyyy-MM-ddTHH:mm:ssK"
}

$manifestData = [pscustomobject]@{
    summary = $summary
    assets  = $manifest
}

$manifestPath = Join-Path $sourceTreeDir "manifest.json"
$manifestData | ConvertTo-Json -Depth 8 | Set-Content $manifestPath
Write-Output "Mirrored assets to $sourceTreeDir"
Write-Output ($summary | ConvertTo-Json -Depth 6)
