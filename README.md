# Frontend Auto Mining

This repository is a Codex-driven workflow for extracting, abstracting, rebuilding, and validating reusable frontend templates from existing websites.

## Goals

- Collect structured evidence from a target page instead of doing a blind code dump.
- Abstract the page into reusable frontend design assets: structure, components, tokens, states, and layouts.
- Generate maintainable source code that can be reused by future projects.
- Keep a full paper trail for every run so findings, risks, and outputs remain auditable.

## Repository Layout

- `docs/`: workflow specs and templates.
- `runs/`: per-site execution records and intermediate artifacts.
- `scripts/`: helper scripts for bootstrapping workflow tasks.
- `templates_result/`: final reusable template outputs and their index.

## Open Source Safety

Raw capture data is local evidence and should not be published by default. Real
run directories can contain third-party code, screenshots, internal URLs, user
data, and security-sensitive details. Before publishing this repository, follow
[OPEN_SOURCE_CHECKLIST.md](OPEN_SOURCE_CHECKLIST.md).

## Workflow

1. Collect the target page.
2. Abstract the page before writing code.
3. Generate a reusable frontend implementation.
4. Verify screenshots, interactions, and responsive behavior.

## Current Status

The repository currently contains the v0.1 workflow scaffold:

- standardized run directory structure
- `findings.md` template
- run checklist template
- run bootstrap script
- final template index structure

Detailed process rules live in [docs/workflow-v0.1.md](docs/workflow-v0.1.md).

## License

MIT. See [LICENSE](LICENSE).
