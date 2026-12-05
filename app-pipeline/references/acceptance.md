# acceptance — 测试与验收

> 上游：`dispatch`、`integration`
> 下游：无（终态）
> 产出：`ACCEPTANCE.md`、`EVIDENCE/*.json`

## 目的

测试不能降级、不能跳过；**写代码的 AI 不能自己判自己过**。

## 测试层级

| 层级 | 测什么 | 谁跑 |
|---|---|---|
| 单元 | 函数、组件 | DSH / 脚本 |
| 契约 | 接口对得上 | DSH / 脚本 |
| 集成 | 模块拼起来 | DSH |
| 端到端 | 用户流程 | DSH 或人工 |
| 回归 | 全量 | DSH |

## 证据格式

`EVIDENCE/T-003.json`：

```json
{
  "task": "T-003",
  "command": "pnpm test -- login",
  "exitCode": 0,
  "timestamp": "2026-12-05T10:00:00+08:00",
  "logPath": "EVIDENCE/T-003.log",
  "gitCommit": "abc1234",
  "screenshots": ["EVIDENCE/T-003.png"]
}
```

规则：

- 没有证据文件 → 状态不许前进。
- 没有任务级交接 → 视为未交付，不许进入 G1。
- 跑不了 → `blocked`，不许 `passed`。
- 删测试、改测试来通过 → 违规，门禁拒绝。
- 回归后再改代码 → G3 作废，重跑。

## 三道门禁

- **G1 单功能**：每个任务交付后先验“文件 + 证据 + 交接”，再测；通过后 `git commit` + `git push`，commit message 带 `T-xxx`。
- **G2 拼装**：全部任务 verified 后，按 `integration` 拼，跑一致性检查。
- **G3 整体**：全量回归 + 人工验收清单。

## 人工验收清单

```md
- [ ] 每个 v1 功能都能按 Given/When/Then 走通
- [ ] 空 / 加载 / 错误 / 成功四态都有
- [ ] 没有明显卡顿或崩溃
- [ ] 视觉与选定方向一致
- [ ] 明确不做的功能确实没做
```

## git 规则

- 一功能一提交；提交信息：`feat(T-003): 登录页 UI`。
- 通过 G2 后：`git tag baseline-<n>`。
- 通过 G3 后：`git tag v1.0.0`。

## 待补

- [ ] 测试命令模板（按技术栈）
- [ ] 人工验收的评分表
- [ ] 回归用例清单
