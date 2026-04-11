# Scripts

## `new-run.ps1`

Create a new standardized run directory from `runs/_template`.

### Usage

```powershell
.\scripts\new-run.ps1 -SiteId "notion-pricing" -TargetUrl "https://www.notion.so/pricing"
```

### Parameters

- `SiteId`: short lowercase identifier for the site or page.
- `TargetUrl`: target page URL.
- `Analyst`: optional, defaults to `codex`.
- `Date`: optional, defaults to today in `yyyy-MM-dd`.

### Output

Creates `runs/<date>-<site-id>/` with initialized `meta/task.json`.
