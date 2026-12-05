# T-101 缺件清单

## 已收到

- `test/tF20_reminders.dart`（15 个用例：模型 7 + 存储 8）
- 交接说明（`handoff.md`）

## 缺失

- [ ] `android/app/src/main/java/com/studyagent/app/PlatformBridge.java`
- [ ] `android/app/src/main/java/com/studyagent/app/ReminderBridge.java`
- [ ] `android/app/src/main/java/com/studyagent/app/ReminderReceiver.java`
- [ ] `android/app/src/main/java/com/studyagent/app/ReminderRescheduleReceiver.java`
- [ ] `android/app/src/main/java/com/studyagent/app/StudyAgentFileProvider.java`
- [ ] `android/app/src/main/java/com/studyagent/app/MainActivity.java`（修改版）
- [ ] `android/app/src/main/AndroidManifest.xml`（修改版）
- [ ] `lib/reminders.dart`

## 结论

- 没有 `lib/reminders.dart`，`tF20_reminders.dart` 编译不过。
- 没有 5 个 Java 文件和 Manifest，通知/闹钟不可验收。
- 不能进 `verified`；T-101 先记 `blocked`。
