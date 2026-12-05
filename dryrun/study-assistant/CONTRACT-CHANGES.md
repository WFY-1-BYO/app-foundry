# 契约变更登记（contract@v2.3）

> 硬规则 5：契约变更必须登记，并通知受影响任务。DSH 登记，**用户确认后**才改 `INTERFACES/` 原文。
> 受影响任务：T-103、T-105、T-104。BATCH-01 的两张任务包已按下表建议执行；用户否决的条目，对应任务需返工。

| 编号 | 现状 | 建议 | 影响任务 | 用户确认 |
|---|---|---|---|---|
| C-001 | 契约写 `PlatformBridge.links` / `notes`（复数）；T-101 已交付代码反射挂载的字段是 `link` / `note`（单数） | 改契约文档为单数，不动 T-101 代码。T-104 前端未开工，改文档零返工 | T-103、T-105、T-104 | 待确认 |
| C-002 | 契约打开顺序第 1 步「有 packageName → 按包名 Intent」；数据结构没有 packageName 字段；Manifest `<queries>` 只声明 http/https，T-103 禁改 Manifest | 打开顺序改为 uri → fallbackUrl → 分享；直接 `startActivity` 捕获异常降级，不预判 | T-103、T-104 | 待确认 |
| C-003 | 契约写导出到 `cacheDir/notes/`；`StudyAgentFileProvider` 只放行 filesDir 下不含 `/` 的文件名 | 导出到 filesDir 根，文件名 `note-<清洗标题>-<时间戳>.<ext>` | T-105 | 待确认 |
| C-004 | 契约写 `Promise<T>`；原生实际是 `@JavascriptInterface public String xxx(String payloadJson)` 同步返回 JSON 字符串 | 契约每个桥方法加一行「原生签名」 | T-103、T-105、T-104 | 待确认 |

## 顺带发现（不是契约问题，记在 SKILL-GAPS）

- `StudyAgentFileProvider.getType` 固定返回 `application/octet-stream`，所以 Intent 必须显式 `setDataAndType`。已写进 T-105 任务包。
- `deeplinks.md` 里 WorkBuddy / 不背单词的 URI 是空的，要用户在手机上确认后补。空值时走 fallback 或分享，不阻塞 T-103。
