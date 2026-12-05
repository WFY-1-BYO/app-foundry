# Changelog

## 0.3.3 — 2026-12-05

- 截图确认：元宝可选 **DeepSeek / Hy4 / Hy3**；撤销“元宝不能切”的错误判断。
- 元宝恢复免费主力，评分回到 4.25；G0 分配改为元宝（DeepSeek）优先。
- `QUOTA`、`AI-MATRIX`、`dispatch`、`DELIVER` 说明同步：元宝里必须手动选 DeepSeek。

## 0.3.2 — 2026-12-05

- 修复仓库既有 CI 问题：Gradle wrapper 8.0 → 8.9（AGP 8.7.2 要求），提交 `b4881b1`。
- `t-101` 分支重跑 `build-apk`：**成功**，run `47510707127`，产出 debug APK。
- T-101 / T-106 状态改为 `delivered`（Dart 测试 + 编译通过；真机待测）。

## 0.3.1 — 2026-12-05

- 元宝 T-106 patch 审核：`git apply` 一次通过，`tF25` 13/13；全量 532/534。
- 新增 `RESULTS/SCORECARD.md`：元宝 7.6 / DeepSeek 7.0；质量 vs 速度。
- 任务包升级：`PACKETS/00-工程约定.md` 已加入每个 DELIVER 目录；模板与 task-card 增加“工程约定”必填。
- CI 发现仓库既有问题：Gradle wrapper 8.0 低于 AGP 8.7.2 要求的 8.9；本地修 `b4881b1`，推送待恢复。

## 0.3.0 — 2026-12-05

- 元宝 T-106 patch 已应用：`git apply` 一次通过，`tF25` 13/13；全量 532/534（2 个 node 环境失败）。
- 新增 `RESULTS/SCORECARD.md`：元宝 7.6 / DeepSeek 7.0；元宝质量赢、DeepSeek 速度赢。
- 任务包升级：新增 `PACKETS/00-工程约定.md`（零依赖、framework.dart、输出格式、回归底线），并放进每个 DELIVER 目录。
- `templates/PACKET.md` 与 `task-card.md` 增加“工程约定”必填项。

## 0.2.11 — 2026-12-05

- 从保存的 DeepSeek HTML 中提取 T-101 全部 9 个文件；应用到 `study-agent` 分支 `t-101`（提交 `580243d`）。
- AI 原测试用 `package:test`，已重写为仓库零依赖 `framework.dart`。
- 结果：`tF20` 15/15 绿；全量 519/521，2 个失败只是 `node` 未安装。
- `t-101` 推送失败（GitHub 连接超时）；Android 编译待 CI 恢复。

## 0.2.10 — 2026-12-05

- 收到 T-101 部分交付：`tF20_reminders.dart` + 交接；保存到 `RESULTS/T-101/`。
- 缺 5 个 Java、`lib/reminders.dart`、`MainActivity`/`Manifest` 修改；T-101 记 `blocked`。
- 新增 `MISSING.md` 与 `FOLLOWUP.md`（要求 AI 输出完整 diff）。

## 0.2.9 — 2026-12-05

- 截图确认：元宝上传文件后只回复“读过了”，不会自动执行任务；新增 `03-发送语.md`。
- `DELIVER` 每个任务目录改为：01 任务包 + 02 源码 + 03 发送语 + README。
- 元宝无模型切换已确认，G0 维持 DeepSeek App 主力。

## 0.2.8 — 2026-12-05

- 核实：你的元宝电脑端没有模型切换；撤销“元宝选 DeepSeek”假设。
- G0 改为 **DeepSeek App 主力**；元宝只做长文/草稿，代码需确认能切 DeepSeek。
- 元宝评分 4.25 → 3.95；`AI-MATRIX` / `QUOTA` / `dispatch` / `DELIVER` 同步。

## 0.2.7 — 2026-12-05

- 新增 `DELIVER/`，按 AI 分文件夹：
  - `DeepSeek/T-101`、`DeepSeek/T-106`
  - `元宝/T-106`（备用）
  - `WorkBuddy`、`智谱`、`Coze`（占位）
- 每个任务含 `01-任务包.md`、`02-源码上下文.md`、`README.md`。
- `DISPATCH.md` 改为指向 `DELIVER/`。

## 0.2.6 — 2026-12-05

- 开始 P4：派工 T-101 / T-106，采用人工复制粘贴（当前无桌面自动化）。
- 新增 `DISPATCH.md`、`RESULTS/` 回收位、`CONTEXT/` 源码包。
- 克隆 `study-agent` 到本地，生成 T-101（28KB）与 T-106（57KB）上下文，外部 AI 不用猜代码。
- 明确不影响用户浏览 B 站。

## 0.2.5 — 2026-12-05

- G0 改为**免费优先**：元宝 / DeepSeek App 先，智谱 200 次之，WorkBuddy 积分最后。
- WorkBuddy 先 **V4.1-Flash**，V4-Pro 更耗积分，只在兜底时用。
- `AI-MATRIX` / `dispatch` / `QUOTA` 同步花费顺序；T-104 模型字段改为“元宝 DeepSeek”。

## 0.2.4 — 2026-12-05

- P3：6 张任务卡 + 6 个任务包 + `STATUS.md` 看板。
- 依赖：T-101 → T-102 / T-103 / T-105 → T-104；T-106 独立。
- 所有权：`web/index.html` 归 T-104，原生桥归 T-101，避免冲突。

## 0.2.3 — 2026-12-05

- P1 确认：续建 v2.2.0、Notein 先分屏、Widget 放 v2.4、深链可自定义。
- P2 产出增量契约 5 份：通知、深链、分屏、短答、总表。
- 契约按 **JS ↔ Native 桥**写（`window.PlatformBridge`），数据保持 `.studypack` 14 实体。

## 0.2.2 — 2026-12-05

- 发现旧仓库 `study-agent` v2.2.0（494 用例 / 42 断言 / APK / PRD），不是空项目。
- `scope` 增加“棕地项目”路径：先读基线、列已完成/缺失、只写增量、不重写。
- dry-run 改为 **v2.3 增量**：通知/闹钟、每日摘要、一键跳转、倒计时、Notein 桥接、短答不判分、回归门禁。

## 0.2.1 — 2026-12-05

- 用真实想法“私人学习秘书”跑 P1 dry-run，产出 `dryrun/study-assistant/` 六份文档。
- 按 dry-run 缺口修 reference：
  - `scope`：七问（新增 AI 边界/外部集成），平台加“先做哪个”。
  - `contract`：新增“平台能力适配”表（通知/后台/导出/深链/数据库）。
  - `task-card`：新增“内容包”任务类型。

## 0.2.0 — 2026-12-05

- 填完四份核心 reference：`scope`、`contract`、`task-card`、`acceptance`。
- `scope`：六问 + 情景推演 + 四档 + Given/When/Then + 蔓延信号。
- `contract`：五类接口 + 命名规范 + 变更请求 + G2 检查。
- `task-card`：10 字段详解 + 粒度 + DoR + 任务包渲染 + 示例。
- `acceptance`：Flutter 测试命令 + 证据 schema + G1/G2/G3 + 反作弊 + GitHub Actions。

## 0.1.9 — 2026-12-05

- Kimi 改为**条件使用**：重要、不急、长任务、用户确认，四者同时满足才用。
- 确认已有账号：元宝、千问、文心一言；海螺/讯飞按需。
- 新增**派工前确认门（G0）**：每次派活前列出可用 AI、剩余额度、拟分配，用户点头才发。
- `QUOTA.json` 增加 `accounts` 清单；`SKILL.md` 硬规则增加第 2 条；`PRD` 增加 FR-17。

## 0.1.8 — 2026-12-05

- 移除 Claude / ChatGPT 等国内不可用产品；Kimi 进“观察名单”，v1 不用。
- 引入**模型路由**：按模型派工、平台只是容器；同一模型多渠道，大任务拆片分散。
- 豆包改为 20 生图额度/天（3–4 额度/张，约 5–6 张）；补充千问、元宝、文心、海螺、讯飞额度。
- 任务卡升级为 **10 字段**（新增“模型与并行”）。
- `QUOTA.json` 新增 `costPerUnit` / `unlimited` / `models`。

## 0.1.7 — 2026-12-05

- 隐私：移除公开仓库中的真实姓名与个人路径；`LICENSE` 版权人改为 `WFY-1-BYO`；重写 `main` 历史。
- `AI-MATRIX`：增加市面移动端对照、13 个领域最强、DeepSeek 可扩展、WorkBuddy 聚合器、Coze 异步过夜、混元代码评价。
- 评分更新：元宝 4.25 / 智谱 3.90 / DeepSeek 3.80 / 千问 3.75 / 豆包 3.65 / WorkBuddy 3.55 / Coze 2.15。
- 编译全部交给 GitHub Actions；全中文。

## 0.1.6 — 2026-12-05

- 额度更新：WorkBuddy 上限 3000、过月清；智谱 1000 新用户积分 12 月末清；记录 Coze/豆包 公开资料冲突。
- `AI-MATRIX` 增加 7 个 AI 的加权评分、工种推荐与花费顺序。
- 技术栈定为 **Flutter**（Android APK + Windows exe + Web）；默认人工搬运；全中文。
- `PRD` 更新现有额度、目标产物与开放问题。

## 0.1.5 — 2026-12-05

- 按用户提供的账户数据更新 `AI-MATRIX.md` 与 `QUOTA.json`：WorkBuddy 2900 + 100/天（累计）、智谱 1200 + 200/天（清零）、Coze 60/天、豆包 10 图/天、DeepSeek 免费。
- `QUOTA.json` 字段改为 `unit` / `balance` / `dailyGrant` / `cumulative`，区分清零型与累计型。
- `dispatch` 增加花费顺序：先花当天清零的，WorkBuddy 当储备。
- `PRD` 更新现有额度与开放问题。

## 0.1.4 — 2026-12-05

- 首次推送到 GitHub：`WFY-1-BYO/app-foundry`（首个提交 `968e8a3`）。
- 新增 `.gitattributes`，行尾统一 LF。
- `GIT-SETUP.md` 改为实际状态：便携 git、用户 PATH、认证与撤销提醒。

## 0.1.3 — 2026-12-05

- `GIT-SETUP.md` 重写：加入 GitHub 仓库身份（名称 / 描述 / topics）、创建步骤、无 git 网页上传、git 推送。
- GitHub 已恢复访问；本机仍未安装 git。

## 0.1.2 — 2026-12-05

- 仓库定名 `app-foundry`（App 铸造厂），目录改为本地 H 盘（路径不写进仓库）。
- 新增 `SPEC.md`（仓库规格：目录、命名、版本、git、质量、发布）与 `LICENSE`（MIT）。
- `README`、`PRD`、`GIT-SETUP` 的路径与计数同步（18 个模板）。

## 0.1.1 — 2026-12-05

- 新增 `PRD.md`（产品需求文档 v0.1）。
- 任务级交接成为强制项：写入`PACKET` 回传格式、`task-card` 字段 9、`acceptance` G1。
- `AI-MATRIX` 增加 8 个工种标签与选择规则；skill 正文不写死“某 AI = 某领域”。
- 新增 `GIT-SETUP.md`、`.gitignore`；仓库先放到 H 盘（后定名 `app-foundry`）。

## 0.1.0-skeleton — 2026-12-05

- 建立目录骨架：`app-pipeline/` + `references/` + `templates/` + `tests/` + `vendor/`。
- 确定 10 模块清单（见 `MODULES.md`）。
- 写入 `SKILL.md` 的阶段表、装配规则、硬规则。
- 所有 reference 与 template 建立占位内容，标注 `TODO`。
- 记录 DSH Go 的移动端事实（Android 本机引擎 / 远程连接 / 手机操控）。
- 决定路径 A：先骨架后内容。
