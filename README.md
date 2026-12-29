# NoahWright87/actions

Reusable GitHub Actions workflows.

| Workflow | For |
|---|---|
| [`pages-site`](#pages-site--a-site-on-github-pages-with-pr-previews) | A built site (Vite and the like) at the root, with a live preview of every pull request |
| [`publish-docs`](#publish-docs--publish-docs-to-github-pages) | Folders of ready-made docs with a landing page |

Use one or the other in a repo: they need different Pages settings.

---

## `pages-site` — A site on GitHub Pages, with PR previews

- **Push to the default branch:** builds the site and publishes it at `https://<owner>.github.io/<repo>/`.
- **Pull request:** publishes that branch at `…/pr-preview/pr-<N>/` and keeps one comment on the PR up to date with the link, and a list of links to pages you choose.
- **Pull request closed:** removes its preview.

`…/pr-preview/` lists every open preview.

### Usage

```yaml
# .github/workflows/pages.yml
name: Pages

on:
  push:
    branches: [main]
  pull_request:
    types: [opened, reopened, synchronize, closed]
  workflow_dispatch:

permissions:
  contents: write
  pull-requests: write

jobs:
  site:
    uses: NoahWright87/actions/.github/workflows/pages-site.yml@main
    with:
      title: My Project
      links: |
        Home | ./
        Gallery | ?scene=gallery
        Help | help.html
```

This repo uses it too: see [`example-site.yml`](.github/workflows/example-site.yml) and [the result](https://noahwright87.github.io/actions/).

### One-time setup

The first run creates the `gh-pages` branch. Then, in the repo: **Settings → Pages → Build and deployment → Deploy from a branch**, branch `gh-pages`, folder `/ (root)`. Until then, runs still succeed and the PR comment says what to switch on.

### Inputs

All are optional.

| Input | Default | Description |
|-------|---------|-------------|
| `build` | `npm ci` and `npm run build` | Shell command that builds the site. Empty if the folder is ready as it is |
| `dist` | `dist` | Folder with the built site. Must have an `index.html` |
| `links` | none | Pages to list in the PR comment, one per line: `Label \| path`, relative to the preview |
| `title` | repo name | Heading of the page that lists previews |
| `build_env` | none | Environment variables for the build, one `NAME=value` per line. **Not for secrets**: they end up in logs and in the site |
| `node_version_file` | `.nvmrc` | File with the Node version. Node 22 if it isn't there |
| `timeout_minutes` | `20` | For the whole job |

Output: `url`, where this build is.

### Notes

- **Build with relative paths** (`base: './'` in Vite). The same build must work at the root and in `pr-preview/pr-<N>/`.
- Pull requests from forks get no preview: their token can't write.
- The build has no credentials on disk. The token is only used in steps that run no code from your repo.
- A `CNAME` file on `gh-pages` (a custom domain) is kept. The links in comments use the `github.io` address, which GitHub redirects.
- **To test a change to this workflow, open a pull request here.** [`example-site.yml`](.github/workflows/example-site.yml) publishes the small site in [`example/`](example/) with the workflow from that same pull request. To try it on a real site, point that repo's `uses:` at your branch: `…/pages-site.yml@my-branch`.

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
