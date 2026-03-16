# NoahWright87/actions

Reusable GitHub Actions workflows.

---

## `publish-docs` — Publish docs to GitHub Pages

Merges one or more folders from your repo into a single GitHub Pages site, with a generated landing page using GitHub's Primer CSS.

### Usage

```yaml
# .github/workflows/pages.yml
name: Publish docs to GitHub Pages

on:
  push:
    branches: [main]
  workflow_dispatch:

permissions:
  pages: write
  id-token: write

jobs:
  publish:
    uses: NoahWright87/actions/.github/workflows/publish-docs.yml@main
    with:
      page_title: "My Project"   # optional — defaults to repo name
      folders: "docs,specs"      # optional — defaults to "docs,specs"
    permissions:
      pages: write
      id-token: write
```

### Inputs

| Input | Required | Default | Description |
|-------|----------|---------|-------------|
| `page_title` | No | repo name | Title shown on the generated landing page |
| `folders` | No | `docs,specs` | Comma-separated folders to publish |

### Notes

- Folders that don't exist in the calling repo are silently skipped
- If `scripts/generate-roadmap.sh` exists in the calling repo, it's run before assembling the site
- The calling repo must have GitHub Pages configured to deploy via **GitHub Actions** (not a branch)
- The `NoahWright87/actions` repo must remain **public** for cross-repo `uses:` to work
