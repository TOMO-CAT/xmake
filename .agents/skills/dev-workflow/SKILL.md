---
name: dev-workflow
description: End-to-end development workflow for this xmake repository (TOMO-CAT/xmake), covering issue creation, feature branching, security/privacy/path rules, local testing, CHANGELOG updates, commit conventions ([Feature]/[Hotfix]/[Offline]), PR/MR CI verification, and post-merge branch cleanup. Use when starting a feature/hotfix/offline task, creating branches/issues/commits/PRs, or cleaning up after merge.
---

# Development Workflow

> **Source of Truth**: This English document (`.agents/skills/dev-workflow/SKILL.md`) is the canonical workflow specification. Whenever this file is modified, synchronize the Chinese mirror at `.agents/skills/dev-workflow/SKILL_CN.md`.

Follow this workflow for all code changes in `TOMO-CAT/xmake`:

```text
[Issue (Feature / needed Hotfix)] -> update `dev` -> Implement & Test -> [Update CHANGELOG.md] -> Commit on `dev` -> Open PR (`dev` -> `master`) -> Wait for CI -> Merge & Sync `dev`
```

---

## 1. Classify the Change & Decide on Issue

Determine the change category first:

| Type | Commit Prefix | Issue Required? | `CHANGELOG.md` Required? |
| --- | --- | --- | --- |
| **Feature** (new feature) | `[Feature]: <summary>` | **Yes** | **Yes** (`### 新特性`) |
| **Hotfix** (bug fix) | `[Hotfix]: <summary>` | **When warranted** (user-facing, complex, or worth tracking) | **Yes, for user-visible fixes** (`### Bugs 修复`) |
| **Offline** (internal cleanup, refactor, docs, tests, CI) | `[Offline]: <summary>` | **No** | **No** (usually not needed) |

If an Issue is needed, create one before writing code (or confirm an existing issue number with the user):

```bash
gh issue create \
  --title "<concise issue title>" \
  --body "## Background
<describe the problem or motivation>

## Reproduction or Use Case
<minimal repro steps, logs, or expected CLI/API usage>

## Expected Behavior
<expected result or proposed approach>"
```

Record the created issue number (`#<issue_id>`) for `CHANGELOG.md` and the PR description.

---

## 2. Use the Shared `dev` Branch

To keep the branch list small, use the existing `dev` branch for repository development instead of creating a new topic branch for every change. Do not commit directly to `master`.

Before starting work, synchronize `dev` with `origin/dev` and check for unrelated local changes:

```bash
git switch dev
git pull --ff-only origin dev
git status -sb
```

Commit and push the work on `dev`, then open a PR from `dev` to `master`. Because this shared branch may contain multiple changes, make sure the PR diff contains only intended changes; coordinate with the user before opening a PR if unrelated commits would be included. If a PR already exists on a topic branch, finish or close that PR before moving the work to `dev`; do not create extra branches just to follow the old topic-branch procedure.

---

## 3. Security, Privacy & Path Rules

Apply these strict rules to all code, tests, docs, skills, commit messages, and PR/Issue descriptions:

- **No personal information**: Do not include personal names, personal emails, usernames, hostnames, internal IDs, or machine-specific details.
- **No secrets or credentials**: Never commit or paste API keys, access tokens, passwords, private keys, certificates, cookies, or `.env` secrets.
- **Project-relative paths only (no `../`)**: Never include personal PC / absolute local paths (e.g., home directory paths) or parent-traversal paths (`../`). Always reference files using clean paths relative to the repository root (e.g., `xmake/core/main.lua`, `tests/run.lua`, `.agents/skills/dev-workflow/SKILL.md`).

---

## 4. Implement & Verify Locally

- Follow existing code style: Lua uses 4-space indentation; C code follows `.clang-format` and `CPPLINT.cfg`.
- Add or update unit tests under `tests/` and/or scenario tests under `example/` (if adding an example, also register it in `.github/workflows/example.yml` when appropriate).
- Run relevant local checks before committing:

```bash
# Run targeted or full unit tests
just test [test_path]

# Run example regression scripts
just example

# If core/src/xutil was modified
bash core/scripts/xutil-ut.sh
```

---

## 5. Update `CHANGELOG.md`

For `Feature` and user-visible `Hotfix` changes, update `CHANGELOG.md` under the top `## master` section (`### 新特性` or `### Bugs 修复`). Write entries in Chinese to match the existing style of `CHANGELOG.md`:

- **With Issue**:

```markdown
* [#<issue_id>](https://github.com/TOMO-CAT/xmake/issues/<issue_id>): <简明中文描述>
```

- **Hotfix without Issue**:

```markdown
* <简明中文描述>
```

`Offline` changes normally do not need a `CHANGELOG.md` entry.

---

## 6. Commit & Push

Before staging and committing, review `git diff` to ensure no secrets, personal information, absolute local paths, or `../` paths are introduced.

Commit messages **must** be written in English and start with one of the three standard prefixes:

- `[Feature]: <summary>` — New features
- `[Hotfix]: <summary>` — Bug fixes
- `[Offline]: <summary>` — Internal refactor, cleanup, docs, tests, CI

```bash
git status -sb
git diff --stat
git add <files>
git commit -m "[Feature]: <concise English summary>"
git push origin dev
```

---

## 7. Open MR/PR & Wait for CI

Create a pull request from `dev` to `master`. Include a summary, verification results, and `Closes #<issue_id>` when an issue exists:

```bash
gh pr create \
  --base master \
  --title "[Feature]: <summary>" \
  --body "## Summary
- <what changed and why>

## Verification
- <commands run and results>

Closes #<issue_id>" # Include only when an Issue exists; omit otherwise
```

Wait for all GitHub Actions CI pipelines to pass before merging:

```bash
gh pr checks --watch
```

Key CI workflows in `.github/workflows/`:

- `Linux` (`linux.yml`), `Linux (Luajit)` (`linux_luajit.yml`), `Linux (Arm64)` (`linux_arm64.yml`)
- `macOS (x86_64)` (`macos.yml`), `macOS (arm64)` (`macos_arm64.yml`)
- `Archlinux`, `Fedora`, `FreeBSD`, `Cosmocc (x86_64)`
- `Run Example Script` (`example.yml`)
- `Run xutil ut` (`xutil_ut.yml`)

If any CI job fails or review feedback is received, fix it on `dev`, push, and re-verify until all checks are green.

---

## 8. Sync `dev` After Merge

After the PR from `dev` is merged into `master`, update the local `master`, then synchronize the shared `dev` branch with the merged changes. Keep the `dev` branch; do not delete it as part of post-merge cleanup.

```bash
git switch master
git pull --ff-only origin master
git switch dev
git pull --ff-only origin dev
# If origin/dev does not yet contain the merged master changes, integrate master into dev,
# resolve any conflicts, then push the updated shared branch.
git merge master
git push origin dev
```

Do not create or delete per-task local/remote branches unless the user explicitly requests an exception.

---

## Documentation Maintenance

- Canonical English version: `.agents/skills/dev-workflow/SKILL.md`
- Chinese mirror: `.agents/skills/dev-workflow/SKILL_CN.md`
- Always edit the English version first, then update the Chinese mirror to match.
