# STATUS — study-agent v2.3

> 阶段：P4（T-101 / T-106 已回收并通过 G1，等真机）· 更新：2026-12-05

## 任务看板

| 任务 | 模块 | owner | 状态 | 依赖 |
|---|---|---|---|---|
| T-101 | 通知与精确闹钟 | DeepSeek → DSH 整合 | **verified**（15/15 + 编译通过 + 交接齐；真机待测） | — |
| T-102 | 每日摘要 | 待定 | todo（任务包已就绪） | T-101 |
| T-103 | 深链（内置+自定义） | 待定 | todo（任务包已就绪） | T-101 |
| T-104 | 前端整合与倒计时 | 待定 | todo | T-101/102/103/105 |
| T-105 | Notein 分屏 / PDF | 待定 | todo（任务包已就绪） | T-101 |
| T-106 | 短答不判分 | 元宝 → DSH | **verified**（13/13 + 编译通过 + 交接已补；真机待测） | — |

状态：`todo / doing / delivered / verified / integrated / regression / accepted / blocked`

## 文件所有权

| 文件 | owner |
|---|---|
| `android/.../PlatformBridge.java`、`ReminderBridge.java`、`MainActivity.java`、`AndroidManifest.xml` | T-101 |
| `lib/reminders.dart`、`test/tF20_reminders.dart` | T-101 |
| `lib/daily_summary.dart`、`test/tF21_daily_summary.dart` | T-102 |
| `android/.../LinkBridge.java`、`lib/app_links.dart`、`test/tF22_app_links.dart` | T-103 |
| `web/index.html`、`test/run_all.dart`、`test/tF23_ui_v23.dart` | T-104 |
| `android/.../NoteBridge.java`、`lib/note_export.dart`、`test/tF24_note_export.dart` | T-105 |
| `lib/session.dart`、`test/tF25_short_answer.dart` | T-106 |

## 门禁

| 门禁 | 状态 | 缺什么 |
|---|---|---|
| G1 单功能 | T-101 / T-106 过 | T-102 ~ T-105 未开工 |
| G2 拼装 | 未开始 | 等 T-104 |
| G3 整体 | 未开始 | 全量回归 + 真机验收 A1–A8 |

## 数字口径

| 数字 | 含义 | 来源 |
|---|---|---|
| 15/15 | T-101 用例 | `test/tF20_reminders.dart` |
| 13/13 | T-106 用例 | `test/tF25_short_answer.dart` |
| 519/521 | T-106 合入前的全量 | `EVIDENCE/T-101.json` |
| 532/534 | 合入后的全量（2 个失败 = 环境缺 node） | `EVIDENCE/T-106.json` |
| 47510707127 | APK 构建 run | `RESULTS/T-101/BUILD.md` |

## 真机验收（A1–A8）

| 验收 | 现在能测 | 原因 |
|---|---|---|
| A1 锁屏到点提醒 | 能 | 桥接已接精确闹钟 |
| A4 重启后重排 | 能 | `ReminderRescheduleReceiver` 已接 |
| A7 改时区 | 能 | 已接 `TIME_SET` / `TIMEZONE_CHANGED` |
| A2 / A3 通知按钮与推迟 | 不能 | R3 的按钮未实现 |
| A5 小组件 | 不能 | R5 未做 |
| A6 撤销权限提示 | 部分 | 桥接有 `permission()`，界面红条待核 |

## 当前阻塞

- T-101 / T-106：Dart 全过、APK 编译成功；**真机通知/闹钟未测**。
- 全量 532/534，2 个失败只是 `node` 未安装（本机环境问题，非代码）。
- T-104 等 T-102 / T-103 / T-105 落地。

## 下一步

1. 真机验 A1 / A4 / A7（vivo S7、Y900）。
2. 发 T-102 → T-103 / T-105 → 最后 T-104。
3. 每次交付必须带交接，缺交接记 `delivered` 不改 `verified`。

## 最近更新

- 2026-12-05：补 `TASKS/`（6 张）、`NEXT.md`、`INDEX.md`、`START-HERE.md`、`HANDOFF/T-101.md`、`HANDOFF/T-106.md`；看板补门禁、数字口径、真机验收三节。
