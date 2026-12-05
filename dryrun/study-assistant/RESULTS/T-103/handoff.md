# HANDOFF T-103 — 深链（内置+自定义）

- 状态：delivered（真机未验）
- 代码：study-agent `t-101` 分支 commit `e25e885a`
- 文件：`LinkBridge.java`、`lib/app_links.dart`、`test/tF22_app_links.dart`
- 门禁：DSH 代跑（G12）tF22 11/11、全量 564/564 零回归；证据 `runner: DSH / workerVerified: false`
- 关键决策：桥名 `link`、存储 `app_links`、打开顺序 uri→fallback→share；内置三项 bilibili/workbuddy/maimemo；拒 intent/file/javascript；字段手写 JSON 保序
- 改动源：工人 DeepSeek 手机无 shell 出不了 EVIDENCE；同一断点两次截断，改「尾部增量」补发（G13 v2）
- 坑：`makeId` 来自 core.dart，别在 app_links.dart 重复定义；`JSONObject.quote` 在 Android 可用
- 下一个 AI：T-105 依赖 T-101，与 T-103 不冲突，可派
