# SKILL-GAPS — 实跑中发现的 skill 缺口

> 每条都是严格按 skill 跑 study-agent 时撞到的，有现象、有根因、有修法。
> 状态：待修 / 已修 / 需用户定 / 驳回。DSH 维护。

| # | 现象 | skill 没覆盖的地方 | 修法 | 落点 | 状态 |
|---|---|---|---|---|---|
| G01 | 派工走到 G0，要求先出「AI + 额度」表；项目里 `AI-MATRIX.md`、`QUOTA.json` 都是空文件，表填不出来 | dispatch 规定查矩阵和台账，但没规定谁建、何时建、为空怎么办 | G0 分两档：有台账带数字；没台账只列「可用 AI + 拟派任务」，额度列写「用户已免确认」 | dispatch.md | 已修 |
| G02 | 契约写桥名 `links` / `notes`，T-101 实际挂的是 `link` / `note`，到派 T-103 才发现 | 契约 → 任务卡 → 实现之间没有标识符对账；G1 只看证据，不看是否与契约一致 | G1 加一步契约对账：桥名、方法名、存储 key 逐项与 INTERFACES 比 | acceptance.md | 待修 |
| G03 | T-105 契约写导出到 `cacheDir/notes/`，但 T-101 的 FileProvider 只放行 filesDir 扁平文件；T-101 的 HANDOFF 里其实写了 | 任务卡「输入」只列文件，不要求读上游 HANDOFF 的遗留与关键决策 | 装配任务包时强制附「上游交付事实」切片，来源是上游 HANDOFF | task-card.md | 待修（本批已手工做到） |
| G04 | 任务卡验收写「旧 494 全绿」，实际已 553 | 任务卡硬编码全量数字 | 任务卡只写「全量全绿」，数字以 STATUS 为准 | task-card.md 模板 | 待修 |
| G05 | 卡切得很细，免费 AI 十分钟出一张，人反而要高频盯着搬运 | dispatch 的预算与熔断都以单任务为单位 | 小卡攒批：2–4 张、同工种、文件不冲突、目标单批约 30 分钟；证据按卡出，熔断按批算 | dispatch.md | 已修 |
| G06 | DSH 所在环境自己能写代码跑测试，结果 DSH 下场把 T-102 写了，没有派工，也没走 G1 | skill 只说「不替外部 AI 写」，没说编排器自身有执行能力时怎么办 | 二选一写明：默认派工；用户明确要求 DSH 亲自做时，必须按工人回传格式交付（文件 + EVIDENCE + HANDOFF），事后记 GAPS | SKILL.md「你的角色」 | 需用户定 |
| G07 | 契约写 `Promise<T>`，原生实为同步返回 JSON 字符串，新工人容易照契约写错 | 契约没区分「页面看到的样子」与「原生真实签名」 | 契约每个桥方法加一行原生签名；任务包固定附桥风格样例 | contract.md | 待修（本批靠附件包规避） |
| G08 | Manifest `<queries>` 只声明 http/https，按包名查询或预判会一律失败，Dart 测试测不出来 | 契约的打开顺序与平台权限环境不符；P2 阶段没人核平台约束 | 任务包里由 DSH 给出「平台裁定」，真机项前置标红 | deeplinks.md、design.md | 已在任务包规避，契约待改 |
| G09 | 编排器环境 git clone / tarball 反复断，无法落盘 | skill 假定 DSH 能直接读写项目目录 | 落盘备选通道：GitHub Contents / Git Data API 逐文件原子提交 | 新增 platform 片段 | 已绕过，待写入 |
| G10 | 外部 AI 看不到仓库，但 skill 说「共享层按需引用」；照字面理解工人拿不到工程约定（T-101 因此白写过 15 条用例） | 「引用」对无仓库访问的工人不成立，装配时要变成「附件」 | 装配规则改成：引用 = DSH 做切片 + 打附件包 + 派工单写明贴什么 | SKILL.md「装配规则」 | 已修（BATCH-01 首次执行） |
| G11 | `handoff.md` 原有三项待补（交接包字段、复述检查评分表、老 AI review 检查项）至今未补 | — | 下一轮 skill 建设任务 | handoff.md | 待修 |
| G13（已修 v2：尾部增量） | 回传文件太长在手机复制到对话/单次输出时被截断：LinkBridge.java 断在 `catch (SecurityException e) {`，app_links.dart 断在 `return const AppLi`（单词中间），G1 拿到截断文件无法编译/跑测 | 派发侧做了合并瘦身，回传侧没有对称长度约束，也没有分次回传 SOP | ① 任务包回传节写明「每个文件按固定行数分段，单段不超输出上限」；② 工人回传前自查首尾行；③ DSH 收货先做文件完整性检查（首尾锚点 + 括号平衡 + 关键方法名存在），截断直接退回；④ **同一断点重复出现 = 单次输出触顶**，不要叫工人整文件重发，改为「只发断点之后的尾部增量」，仍超则再拆段 | handoff.md、platform/mobile.md、task-card.md | 待修 |
| G12 | 移动端工人无 shell，跑不了 dart/javac，EVIDENCE 出不来，按原 G1 永远收不了货 | skill 默认工人在能跑命令的桌面环境，没覆盖「只有对话、没有 shell」的移动工人 | 有 shell 的工人自己跑；无 shell 的只交文件 + HANDOFF，EVIDENCE 由 DSH 代跑，证据写 `runner: DSH / workerVerified: false`；工人能跑就优先工人 | acceptance.md、platform/mobile.md | 已修（acceptance.md 新增「执行剖面与 EVIDENCE 归属」） |

## 对 skill 正文的修订记录

- 2026-12-05　dispatch.md：新增「小卡攒批」「G0 无台账兜底」「花费顺序」，对应 G01 / G05。
- 未记 CHANGELOG，等版本收口时统一记。
