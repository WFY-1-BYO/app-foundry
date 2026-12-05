# 短答不判分契约（contract@v2.3）

> 范围：D-06
> 目标：简答题只记录，不参与 75% 达标判定。

## 题型

```ts
type QuestionType = "single" | "multiple" | "fill" | "short";
```

## 判分

- `single` / `multiple` / `fill`：自动判分，计入分母。
- `short`：只记录 `response`，`graded: false`，**不计入分母**。
- `score = 客观题答对分 / 客观题总分`。
- 如果一套题**全是简答**：`recordedOnly = true`，不能判达标，直接进入复盘。

## 数据

```json
{
  "questionId": "q-01",
  "type": "short",
  "response": "用户原话",
  "graded": false,
  "points": 0,
  "recordedAt": "2026-12-05T20:00:00+08:00"
}
```

不新增 `.studypack` 实体；沿用现有测验/会话实体，字段用可选值。

## UI

- 简答题下方显示“已记录，不计分”。
- 结果页显示：客观题得分 / 客观题总分；简答单独列出。
- 达标线 75% 只作用于客观题。

## 验收

- [ ] 10 道客观 + 2 道简答，答对 8 道客观 → 80%，达标。
- [ ] 简答乱写不影响分数。
- [ ] 全是简答 → 显示“已记录”，不显示达标，进入复盘。
- [ ] 简答内容能在笔记/复盘里看到。
