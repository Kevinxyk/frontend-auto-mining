# Runs

This directory stores full execution records for each extraction task.

## Open Source Boundary

Run directories are local evidence by default. They can contain captured HTML, CSS,
JavaScript, screenshots, internal URLs, user data, and third-party assets. Do not
publish real run directories unless they have been explicitly sanitized for public
release.

The public repository should normally keep only:

- this `README.md`
- `runs/_template/`
- synthetic examples created for documentation

## Naming

Use `YYYY-MM-DD-<site-id>` for each run directory.

## Required Structure

```text
runs/<run-id>/
  meta/
  raw/
  analysis/
  abstract/
  generated/
  verify/
  findings.md
  run-summary.md
```

## Principle

`runs/` is the evidence trail. Do not store only the final output here. Raw captures, intermediate analysis, abstraction artifacts, and verification notes should remain available for audit.

## Manual Fallback

When automated collection fails, use `raw/manual-import/` as the user drop zone for manually exported HTML, CSS, JS, screenshots, and notes. If a browser extractor bundle already exists, prefer placing the whole folder into `raw/manual-import/bundles/` instead of manually splitting files.
