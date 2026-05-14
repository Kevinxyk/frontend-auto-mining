# Manual Import Instructions Template

## When To Use

Use this template when a target site cannot be collected reliably by automated tooling because of:

- internal network access requirements
- anti-bot or WAF blocks
- SSO or session-gated content
- runtime failures that prevent stable export

## Required Human Inputs

- one HTML or DOM snapshot
- linked CSS files when available
- screenshots for at least one viewport
- a short note describing what is missing or partial

## Suggested Folder Layout

```text
raw/
  manual-import/
    bundles/
    html/
    css/
    js/
    img/
    screenshots/
    recordings/
    notes/
    README.md
    manual-import.json
```

## Analyst Follow-Up

Once user files are present:

1. read `manual-import/README.md` and `manual-import.json`
2. prefer an imported capture bundle from `manual-import/bundles/` when available
3. document which later abstractions are based on manual artifacts
4. continue the standard abstraction and generation flow
