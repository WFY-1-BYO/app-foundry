# CONTRACT v2.3 — 增量契约总表

> 版本：`contract@v2.3` · 日期：2026-12-05 · 基线：study-agent v2.2.0

## 增量能力

| 编号 | 能力 | 契约文件 | 类型 |
|---|---|---|---|
| D-01 | 通知 + 精确闹钟 + 三种模式 | `notifications.md` | 原生桥 |
| D-02 | 每日摘要通知 | `notifications.md` | 原生桥 |
| D-03 | 一键跳转外部 App（可自定义） | `deeplinks.md` | 原生桥 |
| D-04 | 首页倒计时 | `notifications.md` | 前端 + 数据 |
| D-05 | Notein 分屏 / PDF | `split-screen.md` | 原生桥 |
| D-06 | 短答不判分 | `short-answer.md` | 领域规则 |

## 桥接命名

统一挂在 `window.PlatformBridge`：

```
PlatformBridge.reminders.*
PlatformBridge.links.*
PlatformBridge.notes.*
```

- 业务代码只调 `PlatformBridge`，不直接判断平台。
- Native → JS 回调用 `window.on...`。
- 所有方法返回 Promise，失败带 `code`。

## 数据兼容

- `.studypack` 仍是 **14 实体**，不新增实体。
- 提醒配置存 `preferences` 的 `reminder.<taskId>`。
- 外部 App 配置存 `preferences` 的 `app_links`。
- 简答只加可选字段，旧包导入时给默认值。
- 导出仍带 `schemaVersion`；新包不要求旧版 App 能读。

## 平台适配

| 能力 | vivo S7（Android 10） | Y900 13"（Android 16） |
|---|---|---|
| 通知 | 本地通知 | 本地通知 |
| 精确闹钟 | AlarmManager | AlarmManager + 权限 |
| 分屏 | 跳转 | 分屏 |
| 深链 | Intent | Intent |

## 回归门禁

- [ ] 494 用例全绿
- [ ] 42 条交互断言全绿
- [ ] 旧 `.studypack` 可导入
- [ ] 新导出包可导入
- [ ] 不删除、不放宽任何旧断言
