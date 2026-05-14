# Scripts

## `new-run.ps1`

Create a new standardized run directory from `runs/_template`.

### Usage

```powershell
.\scripts\new-run.ps1 -SiteId "campus-home" -TargetUrl "https://example.edu/"
```

### Parameters

- `SiteId`: short lowercase identifier for the site or page.
- `TargetUrl`: target page URL.
- `Analyst`: optional, defaults to `codex`.
- `Date`: optional, defaults to today in `yyyy-MM-dd`.

### Output

Creates `runs/<date>-<site-id>/` with initialized `meta/task.json`.

## `mirror-page-assets.ps1`

Mirror the first-order asset tree for a page into `runs/<run-id>/raw/source-tree/`.

### Usage

```powershell
.\scripts\mirror-page-assets.ps1 -RunId "2026-04-11-campus-home" -TargetUrl "https://example.edu/"
```

### What It Captures

- HTML
- linked CSS
- linked JS
- first-order image URLs from `img src`
- first-order image URLs from `source srcset`

### Output

- mirrored files grouped by host and URL path
- `runs/<run-id>/raw/source-tree/manifest.json`

## `prepare-manual-import.ps1`

Prepare a user-facing fallback inbox for blocked or internal sites.

### Usage

```powershell
.\scripts\prepare-manual-import.ps1 -RunId "2026-04-11-internal-portal" -TargetUrl "https://intranet.example.local/"
```

### What It Creates

- `runs/<run-id>/raw/manual-import/bundles/`
- `runs/<run-id>/raw/manual-import/html/`
- `runs/<run-id>/raw/manual-import/css/`
- `runs/<run-id>/raw/manual-import/js/`
- `runs/<run-id>/raw/manual-import/img/`
- `runs/<run-id>/raw/manual-import/screenshots/`
- `runs/<run-id>/raw/manual-import/recordings/`
- `runs/<run-id>/raw/manual-import/notes/`
- `runs/<run-id>/raw/manual-import/README.md`
- `runs/<run-id>/raw/manual-import/manual-import.json`

## `import-capture-bundle.ps1`

Import a whole exported Website Extractor bundle into an existing run.

### Usage

```powershell
.\scripts\import-capture-bundle.ps1 -RunId "2026-04-11-internal-portal" -BundlePath "<browser-downloads>\website-extractor\20260411-183053-internal-portal"
```

### Output

- copies the whole bundle into `runs/<run-id>/raw/manual-import/bundles/<bundle-name>/`
- updates `runs/<run-id>/raw/manual-import/manual-import.json`

## `extract-style-evidence.ps1`

Read CSS files, Website Extractor `source-tree/`, and inline style dumps to build style evidence for a run.

### Usage

```powershell
.\scripts\extract-style-evidence.ps1 -RunId "2026-04-11-campus-home"
```

### What It Produces

- `runs/<run-id>/analysis/style-evidence.json`
- `runs/<run-id>/abstract/style-tokens.source-derived.json`

### Optional Behavior

- `-UpdateAbstractTokens` also overwrites `runs/<run-id>/abstract/style-tokens.json`
