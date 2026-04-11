# Runs

This directory stores full execution records for each extraction task.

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
