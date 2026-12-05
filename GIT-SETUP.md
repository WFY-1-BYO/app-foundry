# GIT-SETUP — 本地 git 与 GitHub 仓库

> 状态：**仓库已创建，首次推送完成**。
> GitHub：https://github.com/WFY-1-BYO/app-foundry
> 本地：仓库根目录（本机路径含个人目录，不写进仓库）

## 0. 仓库身份

| 项 | 值 |
|---|---|
| Repository | `WFY-1-BYO/app-foundry` |
| Description | `Multi-AI app development pipeline for DeepSeek Harness — contracts as blueprints, files as memory.` |
| Topics | `dsh` `deepseek-harness` `agent-skills` `multi-agent` `app-development` `ai-orchestration` |
| Visibility | Public |
| 默认分支 | `main` |

## 1. 本机 git：便携版

这台机器没有管理员权限，winget 源也坏了，所以用的是便携版：

- 路径：`<tools>\PortableGit\cmd\git.exe`
- 版本：2.56.1.windows.2
- 已把 `<tools>\PortableGit\cmd` 加入**用户 PATH**，新开终端后可直接用 `git`。
- 卸载：删除 `<tools>\PortableGit`，再从用户 PATH 里去掉这一项。

## 2. 已经完成

```text
git init
git add .
git commit -m "chore: v0.1.3 骨架 + PRD + SPEC"
git branch -M main
git remote add origin https://github.com/WFY-1-BYO/app-foundry.git
git push -u origin main
```

首个提交：`968e8a3`。

## 3. 日常提交

```powershell
cd "<repo-root>"
git status
git add .
git commit -m "docs: 更新 SCOPE"
git push
```

## 4. 认证（重要）

- 首次推送用了一个 Personal Access Token，**没有写进仓库文件，也没有写进 `.git/config`**。
- 已配置 `credential.helper manager`。下次 `git push` 会弹出浏览器登录 GitHub，登录一次即可。
- **不要**把 token 写进任何文件、脚本或 README。
- 聊天里出现过的 token 建议到 GitHub → Settings → Developer settings → Personal access tokens 撤销，改用浏览器登录。

## 5. 约定

- 单分支 `main`；一功能一提交。
- 提交信息：`feat(T-003): 登录页 UI`、`docs: 更新 SCOPE`、`chore: ...`。
- 不提交 `.env`、密钥、账号信息、大文件。
- 行尾统一 LF（`.gitattributes` 已配置）。
