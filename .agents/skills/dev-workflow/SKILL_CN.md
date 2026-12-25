# 开发工作流

> **权威版本说明**：本规范以英文文档 `.agents/skills/dev-workflow/SKILL.md` 为准。本文档（`.agents/skills/dev-workflow/SKILL_CN.md`）为对应的中文版本；每次修改英文主文档后，需同步更新本文档以保持一致。

本仓库（`TOMO-CAT/xmake`）的所有代码变更均遵循以下标准流程：

```text
[提 Issue（Feature 或必要 Hotfix）] -> 同步 `dev` -> 开发与本地测试 -> [更新 CHANGELOG.md] -> 在 `dev` 提交 -> 提 PR（`dev` -> `master`）-> 等待 CI 通过 -> 合入并同步 `dev`
```

---

## 1. 判断变更类型与是否提 Issue

首先明确本次变更的类型：

| 类型 | Commit 前缀 | 是否需要提 Issue | 是否更新 `CHANGELOG.md` |
| --- | --- | --- | --- |
| **Feature**（新特性） | `[Feature]: <summary>` | **必须** | **必须**（`### 新特性`） |
| **Hotfix**（缺陷修复） | `[Hotfix]: <summary>` | **必要时创建**（影响用户、较复杂或需留档追踪时） | **对用户可见时更新**（`### Bugs 修复`） |
| **Offline**（内部清理、重构、文档、测试、CI 等） | `[Offline]: <summary>` | **不需要** | **通常不需要** |

如果需要创建 Issue，在写代码前先提 Issue（或向用户确认已有 Issue 编号）：

```bash
gh issue create \
  --title "<简明的 Issue 标题>" \
  --body "## 背景
<描述问题背景或动机>

## 复现或使用场景
<最小复现步骤、日志或预期 CLI/API 用法>

## 预期行为
<期望达到的效果或初步方案>"
```

记下生成的 Issue 编号（`#<issue_id>`），用于后续 `CHANGELOG.md` 条目及 PR 描述。

---

## 2. 使用共享的 `dev` 分支

为了减少本地和远程分支数量，仓库开发统一使用现有的 `dev` 分支，不要为每项改动另建 topic 分支。禁止直接在 `master` 上提交。

开始工作前，同步 `dev` 与 `origin/dev`，并检查是否有无关的本地改动：

```bash
git switch dev
git pull --ff-only origin dev
git status -sb
```

改动在 `dev` 上提交并推送，然后从 `dev` 向 `master` 提 PR。由于共享分支可能包含多项改动，开 PR 前必须确认 diff 只包含本次预期内容；如果 PR 会带入无关提交，先与用户确认再开 PR。若已有 topic 分支上的 PR，先完成或关闭该 PR，再把工作转到 `dev`；不要为了遵循旧的 topic 分支流程额外创建分支。

---

## 3. 安全、隐私与路径规范

以下规则适用于所有代码、测试、文档、Skill、提交信息以及 PR/Issue 描述：

- **禁止包含任何个人信息**：不得出现个人姓名、个人邮箱、用户名、主机名、内部 ID 或本机环境相关信息。
- **禁止上传任何秘钥与凭据**：严禁提交或粘贴 API Key、Access Token、密码、私钥、证书、Cookie 或 `.env` 秘钥。
- **仅使用项目内相对路径（禁止 `../`）**：不得包含个人 PC 绝对路径（如个人家目录路径）或父级目录跳转路径（`../`）。统一使用相对于仓库根目录的简洁路径（例如 `xmake/core/main.lua`、`tests/run.lua`、`.agents/skills/dev-workflow/SKILL.md`）。

---

## 4. 开发与本地测试验证

- 遵循仓库既有代码风格：Lua 使用 4 空格缩进；C 代码遵循 `.clang-format` 与 `CPPLINT.cfg`。
- 为新特性或修复补充 `tests/` 单元测试或 `example/` 回归示例（新增 example 时按需同步注册到 `.github/workflows/example.yml`）。
- 提交前运行对应的本地验证：

```bash
# 运行指定或全部单元测试
just test [test_path]

# 运行 example 回归测试
just example

# 若修改了 core/src/xutil
bash core/scripts/xutil-ut.sh
```

---

## 5. 更新 `CHANGELOG.md`

对于 `Feature` 和对用户可见的 `Hotfix`，在根目录 `CHANGELOG.md` 顶部的 `## master` 对应分类（`### 新特性` 或 `### Bugs 修复`）下添加条目，使用中文以与 `CHANGELOG.md` 既有风格保持一致：

- **有对应 Issue**：

```markdown
* [#<issue_id>](https://github.com/TOMO-CAT/xmake/issues/<issue_id>): <简明中文描述>
```

- **无 Issue 的小型 Hotfix**：

```markdown
* <简明中文描述>
```

`Offline` 类变更一般无需更新 `CHANGELOG.md`。

---

## 6. 按规范提交并推送

在 `git add` 和提交前，务必检查 `git diff`，确认未混入秘钥、个人信息、本机绝对路径或 `../` 路径。

Commit 信息**必须**使用英文，并以以下三种标准前缀之一开头：

- `[Feature]: <summary>` — 新特性
- `[Hotfix]: <summary>` — 缺陷修复
- `[Offline]: <summary>` — 内部重构、清理、文档、测试、CI 调整

```bash
git status -sb
git diff --stat
git add <files>
git commit -m "[Feature]: <concise English summary>"
git push origin dev
```

---

## 7. 提 MR/PR 并等待 CI 流水线通过

从 `dev` 向 `master` 发起 PR，写明改动内容与本地验证结果；如有对应 Issue，附上 `Closes #<issue_id>`：

```bash
gh pr create \
  --base master \
  --title "[Feature]: <summary>" \
  --body "## Summary
- <改动内容与原因>

## Verification
- <本地验证命令与结果>

Closes #<issue_id>" # 仅在存在对应 Issue 时保留，否则省略
```

等待所有 GitHub Actions CI 流水线通过后再合并：

```bash
gh pr checks --watch
```

`.github/workflows/` 下的主要 CI 流水线包括：

- `Linux`（`linux.yml`）、`Linux (Luajit)`（`linux_luajit.yml`）、`Linux (Arm64)`（`linux_arm64.yml`）
- `macOS (x86_64)`（`macos.yml`）、`macOS (arm64)`（`macos_arm64.yml`）
- `Archlinux`、`Fedora`、`FreeBSD`、`Cosmocc (x86_64)`
- `Run Example Script`（`example.yml`）
- `Run xutil ut`（`xutil_ut.yml`）

若流水线失败或有 Review 意见，在 `dev` 上继续修复并推送，直至全部检查通过。

---

## 8. 合入后同步 `dev`

从 `dev` 发起的 PR 合入 `master` 后，更新本地 `master`，再将共享的 `dev` 分支同步到合入后的状态。保留 `dev` 分支，不要作为合入清理的一部分删除它。

```bash
git switch master
git pull --ff-only origin master
git switch dev
git pull --ff-only origin dev
# 若 origin/dev 尚未包含已合入 master 的改动，将 master 合入 dev，
# 解决冲突后推送更新后的共享分支。
git merge master
git push origin dev
```

除非用户明确要求例外，不要创建或删除每项任务专用的本地/远程分支。

---

## 文档维护约定

- 英文主文档（权威版本）：`.agents/skills/dev-workflow/SKILL.md`
- 中文同步文档：`.agents/skills/dev-workflow/SKILL_CN.md`
- 每次修改工作流规范时，先更新英文主文档，再同步更新中文文档。
