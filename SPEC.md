# SPEC — app-foundry 仓库规格

> 版本：v1.0 · 生效：2026-12-05 · 变更必须记 `CHANGELOG.md`

## 1. 身份

| 项 | 值 |
|---|---|
| 仓库名 | `app-foundry` |
| 中文名 | App 铸造厂 |
| 一句话 | 让 DSH 当包工头、多个免费 AI 当工人的 App 开发流水线 skill 集 |
| 类型 | DSH skill 集（1 个入口 skill + 10 个核心模块 + 1 个适配层 + 18 个模板） |
| 许可 | MIT |
| 主语言 | 中文；标识符、路径、代码用英文 |
| GitHub About | Multi-AI app development pipeline for DeepSeek Harness — contracts as blueprints, files as memory. |
| Topics | `dsh` `deepseek-harness` `agent-skills` `multi-agent` `app-development` `ai-orchestration` |

## 2. 边界

**是**：

- 一套可安装到 `~/.dsh/skills/` 的 DSH skill。
- 文件驱动的流程、模板与状态约定。
- 面向单人、低预算、碎片时间的开发方式。

**不是**：

- App 生成器、低代码平台。
- 自动绕过额度或平台限制的工具。
- 无人值守的全自动流水线。

## 3. 目录规格（冻结）

```
app-foundry/
├── README.md
├── SPEC.md
├── PRD.md
├── MODULES.md
├── ROADMAP.md
├── CHANGELOG.md
├── GIT-SETUP.md
├── LICENSE
├── .gitignore
├── app-pipeline/
│   ├── SKILL.md
│   ├── references/
│   │   ├── pipeline.md
│   │   ├── ssot.md
│   │   ├── scope.md
│   │   ├── design.md
│   │   ├── contract.md
│   │   ├── task-card.md
│   │   ├── dispatch.md
│   │   ├── handoff.md
│   │   ├── integration.md
│   │   ├── acceptance.md
│   │   └── platform/{desktop,mobile}.md
│   └── templates/            （18 个）
├── tests/
│   ├── triggers.md
│   └── dry-run-01.md
├── dryrun/
│   └── study-assistant/      P1 示例（不是产品）
└── vendor/
    └── skill-creator-notes.md
```

**新增顶层文件或目录，必须先改本节并记 CHANGELOG。**

## 4. 文件规格

- 目录与 reference 文件名：小写 kebab-case；项目文档用大写（`SCOPE.md`、`TASK.md`）。
- 每个 reference 头部必须有三行：标题、`> 上游 / 下游 / 产出`、`## 目的`。
- 行数上限：`SKILL.md` ≤150；单个 reference ≤200；单个 template ≤100；`PRD.md`、`SPEC.md` 除外。
- 一个文件只讲一件事；超限就拆。
- **禁止在 skill 正文写死具体 AI 名称与分工**（数据放 `AI-MATRIX.md`）。

## 5. skill 规格

- frontmatter 必填 `name`、`description`；可选 `whenToUse`、`metadata`。
- 只有一个入口 skill；其余全部是 reference，避免触发冲突。
- 引用深度 ≤2 层（SKILL.md → reference → 模板）。
- `description` 必须写清：做什么、什么时候用、不用于什么。
- skill 版本与仓库 tag 一致。

## 6. 数据规格

### `QUOTA.json`

| 字段 | 类型 | 说明 |
|---|---|---|
| `date` | string | YYYY-MM-DD |
| `accounts.confirmed` | string[] | 已确认有账号的平台 |
| `accounts.unconfirmed` | string[] | 未确认 / 按需注册的平台 |
| `providers.<id>.unit` | string | `points` / `images` / `free` / `unknown` |
| `providers.<id>.balance` | number \| null | 当前余额；免费型为 null |
| `providers.<id>.dailyGrant` | number \| null | 每日发放 |
| `providers.<id>.cumulative` | boolean | 是否可累计 |
| `providers.<id>.cap` | number \| null | 累计上限 |
| `providers.<id>.reserve` | number \| null | 到期储备 |
| `providers.<id>.reserveExpiresAt` | string \| null | 储备到期日 |
| `providers.<id>.expiresAt` | string \| null | 整体到期日 |
| `providers.<id>.reset` | string \| null | `00:00` / `monthly` / null |
| `providers.<id>.avgPerTask` | number | 单任务均值 |
| `providers.<id>.costPerUnit` | string \| null | 单次消耗，如 `3-4 credits/image` |
| `providers.<id>.unlimited` | boolean | 是否不限量 |
| `providers.<id>.models` | string[] | 可提供的模型 |
| `rules.budgetMultiplier` | number | 预算门禁倍数，默认 1.5 |
| `rules.fuseRatio` | number | 熔断比例，默认 0.8 |
| `rules.spendExpiringFirst` | boolean | 先花当天清零的额度 |

### `EVIDENCE.json`

必填：`task`、`command`、`exitCode`、`timestamp`、`logPath`、`gitCommit`。

### 状态机

```
todo → doing → delivered → verified → integrated → regression → accepted
异常：blocked
```

非法转移一律拒绝。

## 7. 版本规格

- SemVer：`MAJOR.MINOR.PATCH`。
- `0.x` 不稳定；`1.0.0` = 真实 App 跑通全流程。
- 契约独立版本：`contract@vN`。
- 每次发布打 tag：`vX.Y.Z`。

## 8. git 规格

- 单分支 `main`。
- Conventional Commits：`feat` / `fix` / `docs` / `chore` / `refactor` / `test`。
- 一功能一提交；提交信息带任务 ID，如 `feat(T-003): 登录页 UI`。
- 不提交：密钥、`.env`、大文件、`dryrun/`。
- 每次提交前：跑 dry-run，或在提交信息里写明未跑原因。

## 9. 质量规格

- 触发测试：正向 3 条、负向 3 条（`tests/triggers.md`）。
- dry-run：P1–P6 至少完整跑一次（`tests/dry-run-01.md`）。
- 回归：改 reference 后重跑 dry-run；改 `SKILL.md` 后重跑触发测试。

## 10. 发布规格

- 安装：复制 `app-pipeline/` 到 `~/.dsh/skills/`。
- 发布说明：`CHANGELOG.md` + tag。
- 兼容：DSH 桌面为主；DSH Go 标注“待实测”，不作承诺。

## 11. 仓库完成定义（v1.0）

- [ ] `SPEC.md`、`PRD.md` 与实现一致
- [ ] 10 个核心模块全部有内容，无 `TODO`
- [ ] 18 个模板可用
- [ ] dry-run 通过
- [ ] 触发测试通过
- [ ] 真实 App 发布 `v1.0.0`
- [ ] `README`、`LICENSE`、`CHANGELOG` 齐全

## 12. 变更流程

1. 改 `SPEC.md` → 记 `CHANGELOG.md`。
2. 改 reference → 跑 dry-run。
3. 改 `SKILL.md` → 跑触发测试。
4. 删除或重命名文件 → 先改第 3 节。
