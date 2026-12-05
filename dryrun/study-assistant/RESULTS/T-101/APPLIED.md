# T-101 已落地记录

## 来源

- 用户保存的 DeepSeek 对话：`T101通知闹钟实现 - DeepSeek.html`
- 从 HTML 的 `<pre>` 块中提取出 9 个文件（第 28–36 块）。

## 提取到的文件

| 文件 | 行数 |
|---|---|
| `PlatformBridge.java` | 56 |
| `ReminderBridge.java` | 356 |
| `ReminderReceiver.java` | 109 |
| `ReminderRescheduleReceiver.java` | 27 |
| `StudyAgentFileProvider.java` | 68 |
| `MainActivity.java` | 85 |
| `AndroidManifest.xml` | 76 |
| `lib/reminders.dart` | 141 |
| `test/tF20_reminders.dart` | 177（已按仓库约定重写） |

## 重要修正

- AI 原测试用 `package:test`，仓库是**零依赖自研 `framework.dart`**；直接跑会失败。
- 已重写为 `Harness` 风格，15 个用例：模型 7 + 存储 8。

## 应用到 study-agent

- 分支：`t-101`
- 提交：`580243d`
- 文件已落到 `android/...`、`lib/reminders.dart`、`test/tF20_reminders.dart`。
- **推送失败**：GitHub 连接超时/重置，远程分支尚未更新。

## 测试结果

- `dart test/tF20_reminders.dart`：**15/15 ALL_GREEN**
- `dart test/run_all.dart`：**519/521**，2 个失败只是 `node` 未安装（tF15/tF19 环境问题），Dart 用例没有回归。

## 待办

- [ ] GitHub 恢复后推送 `t-101` 分支
- [ ] 触发 `build-apk` 工作流，验证 Java 编译 + APK
- [ ] vivo S7 / Y900 真机验收通知、精确闹钟、振动/声音/无
- [ ] 补 `EVIDENCE` 的构建产物路径
