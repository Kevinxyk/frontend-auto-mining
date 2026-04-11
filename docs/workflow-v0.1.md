# Frontend Auto Mining Workflow v0.1

## Purpose

This document turns the project memo into an executable repository convention. The main objective is to make each extraction run repeatable, reviewable, and reusable.

## End-to-End Flow

1. Collect
2. Abstract
3. Generate
4. Verify

Every run must produce artifacts for each stage. Skipping a stage is allowed only when the reason is documented in `findings.md`.

## Repository Rules

### 1. Runs are immutable records

Each extraction task gets its own folder under `runs/`. That folder stores raw evidence, intermediate analysis, generated code snapshots, verification results, and a standardized findings document.

### 2. Final templates are separated from run artifacts

Intermediate outputs stay under `runs/`. The final reusable frontend output is copied or promoted into `templates_result/`.

### 3. Generation follows abstraction

Do not generate React, Next, or Vue source code directly from the raw webpage snapshot. The minimum abstraction outputs are:

- page structure tree
- component inventory
- style tokens
- interaction state notes
- layout and route notes

### 4. Verification is mandatory

A run is not complete until validation notes are written. At minimum, verification must cover:

- visual comparison
- basic interaction walkthrough
- desktop/mobile responsive review

## Required Directory Structure

Each run uses the following structure:

```text
runs/
  <date>-<site-id>/
    meta/
    raw/
    analysis/
    abstract/
    generated/
    verify/
    findings.md
    run-summary.md
```

### Directory meanings

- `meta/`: task metadata, target URL, timestamps, operator notes, identifiers.
- `raw/`: DOM snapshots, screenshots, scraped assets, style dumps, raw observations.
- `analysis/`: page segmentation, technical detection, extraction notes, anomaly reports.
- `abstract/`: structure tree, component list, design tokens, state model, layout map.
- `generated/`: generated implementation drafts or links to generated projects.
- `verify/`: screenshot diff notes, responsive test notes, interaction test results.

## Naming Convention

Run directories should use:

```text
YYYY-MM-DD-<site-id>
```

Example:

```text
2026-04-11-apple-home
2026-04-11-notion-pricing
```

`site-id` should be short, lowercase, and hyphenated.

## Required Run Outputs

Each run must contain the following files, either as Markdown or JSON where noted:

- `findings.md`
- `run-summary.md`
- `meta/task.json`
- `abstract/structure-tree.md`
- `abstract/components.md`
- `abstract/style-tokens.json`
- `abstract/interactions.md`
- `abstract/layout-routing.md`
- `verify/verification-report.md`

Optional outputs may be added, but the required set should remain stable across runs.

## Completion Criteria

A run can be considered successful only if all points below are satisfied:

- target URL and time are recorded
- collection stage artifacts exist
- abstraction stage artifacts exist
- reusable source code exists or failure is documented
- verification results exist
- final recommendation is written in `findings.md`

## Failure Handling

If the target site cannot be opened, is severely broken, or the extraction result is too noisy to trust, record that explicitly instead of forcing generation.

At minimum, document:

- what failed
- where it failed
- whether the issue is network, anti-bot, runtime, or page quality related
- whether retry is recommended

## Template Promotion Rules

Only promote a result into `templates_result/` when:

- the abstraction is complete enough to explain the implementation
- the generated code is runnable or near-runnable
- the intended reuse scenario is documented

Each promoted template should include:

- reusable frontend source
- a handoff README for the next AI or human operator
- source attribution and run reference

## Git Guidance

After meaningful milestones, commit changes with small, reviewable units. Suggested milestone boundaries:

- repository scaffold created
- first run completed
- first promoted template completed
- workflow schema changes

## Next Milestones

- automate run folder creation from a standard template
- define machine-readable schemas for abstraction outputs
- add browser automation for capture and verification
- add template scoring and search-friendly indexing
