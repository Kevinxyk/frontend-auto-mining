# Open Source Checklist

Use this checklist before publishing this repository or pushing it to a public remote.

## Release Boundary

This repository should publish the workflow, scripts, schemas, documentation, and sanitized examples. It should not publish raw captures from real websites or brand-specific reconstructions that include third-party assets.

Recommended public contents:

- `README.md`
- `docs/`
- `scripts/`
- `runs/README.md`
- `runs/_template/`
- `templates_result/README.md`
- `templates_result/index.md`
- sanitized example runs or templates created specifically for public release

Keep local only:

- real `runs/<date>-<site>/raw/` captures
- browser extractor bundles
- screenshots from third-party or internal systems
- downloaded CSS, JS, fonts, images, videos, and manifests from real sites
- generated templates that still use real brand names, logos, screenshots, copied copywriting, or third-party assets
- notes that identify private systems, internal routes, API paths, user records, tokens, cookies, or security findings

## Required Checks

1. Run `git status --short` and verify that no real capture directories are staged.
2. Run `rg -n "ruc|apple|token|secret|cookie|Authorization|Bearer|password|passwd|session|身份证|学号|手机号|api|controller.php" .` and review every hit before publishing.
3. Confirm that `runs/` contains only `README.md`, `_template/`, and intentionally sanitized examples.
4. Confirm that `templates_result/` contains only generic or fully licensed templates.
5. Remove or generalize any domain-specific security notes before publishing.
6. Add a license file before public release.
7. Confirm `SECURITY.md` still matches the release scope.

## Sanitized Example Rules

A public sample should use synthetic content:

- Use fake domains such as `example.edu` or `campus.example`.
- Use generated placeholder logos and images.
- Use synthetic people, notices, routes, and service names.
- Keep CSS and JS written by this project, not copied from a captured site.
- Include a small `meta.json`, `page.html`, and screenshot substitute only if they were created for the demo.

## Commit Gate

Before the first public push, the expected staged set should look like workflow code and documentation, not evidence data. If a staged file path includes `raw/`, `manual-import/bundles/`, `source-tree/`, `screenshots/`, `assets/images/`, `static/js/`, or a real website domain, stop and review it manually.
