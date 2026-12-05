# T-101 追问：要一个完整 diff

> 把下面这段发给刚才的 AI，让它把缺的文件一次补齐。

```
请把 T-101 的所有改动合成一个 unified diff（git apply 可用），不要只给片段、不要省略。

必须包含：
1. 新增 android/app/src/main/java/com/studyagent/app/PlatformBridge.java
2. 新增 .../ReminderBridge.java
3. 新增 .../ReminderReceiver.java
4. 新增 .../ReminderRescheduleReceiver.java
5. 新增 .../StudyAgentFileProvider.java
6. 修改 .../MainActivity.java
7. 修改 android/app/src/main/AndroidManifest.xml
8. 新增 lib/reminders.dart
9. 新增 test/tF20_reminders.dart

输出格式：
--- a/路径
+++ b/路径
@@ ...
（完整 diff）

如果 diff 太长，就按文件逐个输出“完整文件内容”，每个文件一个代码块，不要省略。
```
