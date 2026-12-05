<!-- B01 派发文件：自包含，一次复制全文贴给执行 AI。由 build_dispatch.py 生成，不要手改。 -->
# B01 · 两个任务：T-103 → T-105
## 0. 先读这里（给执行 AI）
- 本文件共 2 个任务，按顺序做：T-103 → T-105。- 每个任务**单独**回传三样（文件、EVIDENCE、HANDOFF），不要把两个任务合并成一份交接。- 做完第一个任务先回传，**停下等用户说「继续」**，再做下一个。- 任务包与参考材料冲突时，以任务包里的「契约勘误」为准。- 参考代码全部只读；只新增任务包「输出」一节列出的文件。- 整批预算 16 条消息；用到 13 条还没完成最后一个任务 → 停，交半成品 + 明确 TODO，标 `blocked`。

---

# 第 1 部分 · 任务 T-103
# PACKET T-103 — 深链（内置 + 自定义）

> 批次：BATCH-01　执行：DeepSeek（额度不足换元宝 DeepSeek 模型）　装配：DSH　2026-12-05
> 本包自带全部规则，不依赖任何会话记忆。

## 角色

Android + Dart 工程师。只做 T-103，不扩展、不顺手重构。

## 项目事实

study-agent：Dart 2.17，零第三方依赖，无 pubspec。Android 包名 `com.studyagent.app`，minSdk 23 / compileSdk 34，无 AndroidX。页面通过 `window.PlatformBridge` 调原生。

## 附件（已附在本派发文件末尾，全部只读）

`lib/core.dart`、`lib/models.dart` 切片、`test/framework.dart`、`PlatformBridge.java`、`ReminderBridge.java` 样例、`deeplinks.md` 契约原文。

## 契约勘误（以本包为准，已登记 CONTRACT-CHANGES C-001/C-002/C-004）

1. 桥名是 **`window.PlatformBridge.link`（单数）**，不是 `links`。原因：T-101 已交付的 `PlatformBridge.java` 用反射把字段 `link` 挂上，本任务不许改它。
2. 原生方法是 **`@JavascriptInterface public String 方法名(...)`，同步返回 JSON 字符串**，与 `ReminderBridge` 一致。契约里的 `Promise` 是页面层包装，不属于本任务。
3. **不按包名打开，不做 `resolveActivity` / `getPackageInfo` 预判**。原因：Manifest `<queries>` 只声明了 http/https，本任务不许改 Manifest，预判会一律查不到。

## 输出（只新增这三个文件）

| 文件 | 内容 |
|---|---|
| `android/app/src/main/java/com/studyagent/app/LinkBridge.java` | 原生桥 |
| `lib/app_links.dart` | Dart 模型、校验、序列化 |
| `test/tF22_app_links.dart` | 测试 |

## 接口

挂载要求（缺一项 PlatformBridge 就静默不挂载）：类名 `LinkBridge`，包 `com.studyagent.app`，构造函数 `(Context, WebView)`，public。

四个方法：

| 方法 | 成功返回 | 失败返回 |
|---|---|---|
| `list()` | `{"ok":true,"items":[AppLink...]}` | `{"ok":false,"error":"NATIVE_ERROR"}` |
| `add(String payloadJson)` | `{"ok":true,"item":AppLink}` | `{"ok":false,"error":"INVALID_URI"}` |
| `remove(String id)` | `{"ok":true}` | `{"ok":false,"error":"NOT_FOUND"或"BLOCKED"}` |
| `open(String id)` | `{"ok":true,"used":"uri"或"fallback"或"share"}` | `{"ok":false,"error":"..."}` |

AppLink：`{"id","label","uri","fallbackUrl","builtin"}`，字段顺序不变。

存储：原生 `SharedPreferences`，key `app_links`，值是该数组序列化后的 JSON 字符串。内置三项（`bilibili` / `workbuddy` / `maimemo`）的值照 `deeplinks.md`；key 不存在时先写入内置三项再返回。

## 打开逻辑

1. id 不存在 → `NOT_FOUND`。
2. `uri` 非空且合法：`startActivity(ACTION_VIEW, Uri.parse(uri))`。成功 → `used:"uri"`；抛 `ActivityNotFoundException` / `SecurityException` → 进下一步。
3. `fallbackUrl` 非空且合法：同样方式打开。成功 → `used:"fallback"`；异常 → 进下一步。
4. `ACTION_SEND`（`EXTRA_TEXT` = label + 空格 + fallbackUrl），套 `Intent.createChooser`。成功 → `used:"share"`；异常 → `NO_HANDLER`。

## 校验规则（`lib/app_links.dart` 实现；`LinkBridge.add` 在 Java 里再实现一遍同样的规则）

- 允许：`http://`、`https://`，或 scheme 匹配 `^[A-Za-z][A-Za-z0-9+.\-]*://` 的自定义 scheme。
- 拒绝（不分大小写）：以 `intent:`、`file:`、`javascript:` 开头。
- 任一字段长度 > 2048 → 拒绝。
- `uri` 与 `fallbackUrl` 可以同时为空（内置的 WorkBuddy / 不背单词就是空的）；都非空但都不合法 → `INVALID_URI`。
- `label` 去首尾空格后为空 → `INVALID_URI`。
- `add`：自动生成 id，不得等于任何内置 id。
- `remove`：`builtin == true` 的项 → `BLOCKED`，不许删。

## 约束

- 不改 `MainActivity.java`、`PlatformBridge.java`、`AndroidManifest.xml`、`web/index.html`、任何既有 `.dart` 文件、`test/run_all.dart`。
- 不新增依赖；不删、不放宽、不跳过任何断言。
- Java 只用 minSdk 23 可用的 API；更高的 API 用 `Build.VERSION.SDK_INT` 分支。
- `lib/app_links.dart` 只依赖 `core.dart` / `models.dart`，不 import `dart:io`。

## 验收

1. `dart test/tF22_app_links.dart` 全绿，至少覆盖：
   - 内置三项默认值与 `deeplinks.md` 一致
   - add → list 能读到，remove 后读不到
   - 删除内置项返回 `BLOCKED`
   - 自定义 id 不与内置 id 冲突
   - `intent:`、`file:`、`javascript:`、超长、空 label 被拒
   - `uri` 为空但 `fallbackUrl` 合法时允许
   - AppLink JSON 往返
2. `dart test/run_all.dart` 全绿（用例总数以 `STATUS.md` 为准）。
3. Java 你多半没法本地编译。**没编译就写「未编译验证」**，由 DSH 回收后跑 CI。不许写「编译通过」。

## 回传（三样缺一即退回）

1. 三个文件的**完整内容**。
2. `EVIDENCE/T-103.json`：
   `{"task":"T-103","commands":[{"cmd":"...","exit":0,"log":"TOTAL pass=.. fail=0"},{"cmd":"...","exit":0,"log":"..."}],"javaCompiled":false}`
3. `HANDOFF/T-103.md` 六行：做了什么 / 改了哪些文件 / 关键决策 / 遗留 / 坑 / 下一个 AI 从哪开始。末尾单列「真机风险点」。

## 失败协议

卡住或预算用完 → 交半成品 + 明确 TODO，状态 `blocked`。不许改旧断言换全绿。

---

# 第 2 部分 · 任务 T-105
# PACKET T-105 — Notein 分屏 / PDF

> 批次：BATCH-01（第二张，接在 T-103 后，同一个对话）　执行：DeepSeek　装配：DSH　2026-12-05
> 本包自带全部规则，不依赖任何会话记忆。

## 角色

Android + Dart 工程师。只做 T-105，不扩展、不顺手重构。

## 项目事实

study-agent：Dart 2.17，零第三方依赖，无 pubspec。Android 包名 `com.studyagent.app`，minSdk 23 / compileSdk 34，无 AndroidX。

## 附件（已附在本派发文件末尾，全部只读）

`lib/core.dart`、`lib/models.dart` 切片（含 `NoteDocument`）、`test/framework.dart`、`PlatformBridge.java`、`ReminderBridge.java` 样例、`StudyAgentFileProvider.java`、`split-screen.md` 契约原文。

## 契约勘误（以本包为准，已登记 CONTRACT-CHANGES C-001/C-003/C-004）

1. 桥名是 **`window.PlatformBridge.note`（单数）**。
2. 原生方法是 **`@JavascriptInterface public String openInNotein(String payloadJson)`，同步返回 JSON 字符串**。
3. 导出目录是 **`getFilesDir()` 根目录下的扁平文件**，不是契约写的 `cacheDir/notes/`。原因：`StudyAgentFileProvider.openFile` 只放行 filesDir 下不含 `/` 和 `..` 的文件名，且本任务不许改它。
4. PDF 用系统自带的 `android.graphics.pdf.PdfDocument` 生成，不引第三方库。

## 输出（只新增这三个文件）

| 文件 | 内容 |
|---|---|
| `android/app/src/main/java/com/studyagent/app/NoteBridge.java` | 原生桥：落文件、拉起 Intent |
| `lib/note_export.dart` | Dart 侧：从 `NoteDocument` 生成导出载荷、校验 |
| `test/tF24_note_export.dart` | 测试 |

## 分工

原生不读笔记数据，只做两件事：把给定文本落成文件、打开它。笔记内容到导出文本的转换全在 Dart 侧。

## Dart 侧（`lib/note_export.dart`）

- `buildExportPayload(NoteDocument n, {required String format})` 返回 `Map<String, dynamic>`：
  `{"noteId","title","format","text","fileName"}`。
- `text`：`n.blocks` 去掉首尾空白后，用 `\n\n` 连接。结果为空 → 抛 `ValidationError`，不许生成空文件。
- `format`：只许 `pdf` / `md`，其余抛 `ValidationError`。
- `title`：`NoteDocument` 没有标题字段，取第一条非空 block 的前 30 个字符；没有则 `"未命名笔记"`。
- `fileName`：`note-<清洗后的标题>-<epoch 秒>.<pdf|md>`。清洗规则：只保留 `[A-Za-z0-9._-]`，其余替换为 `_`，连续 `_` 合并为一个，去首尾 `._-`，截到 40 字符；结果为空则用 `note`。最终文件名**不得含 `/`、`\`、`..`**。
- 只依赖 `core.dart` / `models.dart`。

## 原生侧（`NoteBridge.java`）

挂载要求：类名 `NoteBridge`，包 `com.studyagent.app`，构造 `(Context, WebView)`，public。

流程：

1. 解析入参，校验：`fileName` 不含 `/`、`\`、`..`；`format` ∈ {pdf, md}；`text` 非空。不合法 → `{"ok":false,"error":"EXPORT_FAILED"}`。
2. 写入 `getFilesDir()`：
   - `md`：UTF-8 写 `text`。
   - `pdf`：`PdfDocument` A4，默认 `Paint`，按文本换行逐页写入；写完 `close()`。
   - 任何异常 → 删除半成品文件 → `EXPORT_FAILED`。写之前 `getUsableSpace()` 小于文本字节数 × 3 → `NO_SPACE`。
3. URI：`content://<applicationId>.fileprovider/<fileName>`。authority 用 `getPackageName() + ".fileprovider"` 拼。
4. Intent：
   - `pdf`：`ACTION_VIEW`，`setDataAndType(uri, "application/pdf")`（Provider 的 `getType` 固定返回 octet-stream，必须显式设 type），加 `FLAG_GRANT_READ_URI_PERMISSION`。
   - `md`：`ACTION_SEND`，`setType("text/markdown")`，`EXTRA_STREAM` = uri，`EXTRA_SUBJECT` = title，加 `FLAG_GRANT_READ_URI_PERMISSION`。
   - 两者都 `setClipData(ClipData.newRawUri(label, uri))`，让 chooser 也拿到读权限。
   - `FLAG_ACTIVITY_NEW_TASK` 加；`FLAG_ACTIVITY_LAUNCH_ADJACENT` 只在 Y900 分屏路径上有意义，加上即可，不影响降级。
5. Notein 包名未确认，**不写死**。直接 `startActivity(Intent.createChooser(intent, "用 Notein 打开"))`。
6. chooser 起不来 → `NO_HANDLER`。
7. 成功 → `{"ok":true,"target":"chooser","file":"<fileName>"}`。

不修改、不删除原笔记；导出文件只读。

## 约束

- 不改 `MainActivity.java`、`PlatformBridge.java`、`AndroidManifest.xml`、`StudyAgentFileProvider.java`、`web/index.html`、任何既有 `.dart` 文件、`test/run_all.dart`。
- 不新增依赖；不删、不放宽、不跳过任何断言。
- Java 只用 minSdk 23 可用的 API。

## 验收

1. `dart test/tF24_note_export.dart` 全绿，至少覆盖：
   - pdf / md 两种载荷；blocks 拼接与首尾空白
   - 空白笔记被拒；非法 format 被拒
   - 文件名清洗：中文标题、含 `/`、含 `..`、超长、空标题
   - 两次调用文件名不冲突（时间戳不同）
2. `dart test/run_all.dart` 全绿（用例总数以 `STATUS.md` 为准）。
3. Java 没本地编译就写「未编译验证」，由 DSH 回收后跑 CI。

## 回传（三样缺一即退回）

同 T-103 的格式：三个文件完整内容 + `EVIDENCE/T-105.json` + `HANDOFF/T-105.md` 六行，末尾单列「真机风险点」。

## 失败协议

卡住或预算用完 → 交半成品 + 明确 TODO，状态 `blocked`。不许改旧断言换全绿。

---

# 第 3 部分 · 工程约定（项目规则，必读）
# 工程约定（所有任务必读）

> 这份文件补上任务包缺的“项目规则”。不读它，AI 会按通用习惯写，和仓库对不上。

## 语言与依赖

- Dart **2.17**，**零第三方依赖**，**没有 pubspec**。
- 禁止 `package:test`、`package:flutter`、任何 pub 包。
- Android：`package com.studyagent.app`，`minSdk 23`，`compileSdk 34`，**不引入 AndroidX / 新依赖**。

## 测试写法（最容易错）

- 测试文件：`test/tFxx_*.dart`，`import 'framework.dart';`。
- 结构：

```dart
import 'framework.dart';
void main() {
  final h = Harness();
  h.group('...', () {
    h.test('...', () { h.eq(actual, expected); });
  });
  h.report();
}
```

- 断言用 `h.eq / h.isTrue / h.isFalse / h.throwsValidation / h.jsonEq / h.contains`。
- `h.report()` 必须输出 `TOTAL pass=N fail=N`；`run_all.dart` 靠它汇总。
- **不要用 `package:test`**；不要写 `expect(...)`。
- `test/run_all.dart` 自动发现 `tF*.dart`，**不用改它**。

## 输出格式

- **新增文件一律给完整文件内容**；修改既有文件才给 unified diff（`git apply` 可用）。
- 不许给片段、不许省略、不许“其余同上”。
- 最后附交接：做了什么 / 改了哪些文件 / 关键决策 / 遗留 / 坑 / 下一个 AI 从哪开始。

## 文件所有权

- 只改任务包列出的文件；不要顺手重构。
- 不要改 `web/index.html`、`lib/session.dart`，除非任务明确归你。

## 回归底线

- 全量：`dart test/run_all.dart` 必须全绿。用例总数以 `STATUS.md` 为准（任务卡里的数字可能过期）；交互测试需要 `node`，失败先看是不是环境，不要改代码迁就。
- 交互：`node tools/interaction_check.mjs` 42 条不许退。
- 不许删断言、不许放宽断言、不许跳过失败用例。

## 已知坑

- `Notification.Builder(context, channel)` 是 API 26+；`canScheduleExactAlarms()` 是 API 31+；都要 `Build.VERSION` 分支。
- `PendingIntent` 必须 `FLAG_IMMUTABLE`（API 23+）。
- 本地可能没有 `node`；交互测试失败先看是不是环境，不要改代码迁就。
- 「本地时刻 → epoch」换算：用 `DateTime.utc(y, m, d)` 构造再加减偏移；不要用 `DateTime(y, m, d)` 再减时区，机器本地时区不同会双重扣减（T-102 实测踩过）。

---

# 第 4 部分 · 参考代码（全部任务通用，只读）

================ FILE: lib/core.dart（完整） ================


/// 领域内核公共工具。
///
/// 约束：只依赖 dart:core / dart:convert，零第三方包，兼容 Dart 2.17。
/// 这些工具被 F1–F13 全部功能复用，是「业务规则唯一真源」的地基。
library study_agent.core;

import 'dart:convert';

/// 校验失败。任何「缺字段 / 非法值 / 违反硬约束」都必须抛它，不得静默降级。
class ValidationError implements Exception {
  final String message;
  const ValidationError(this.message);

  @override
  String toString() => 'ValidationError: $message';
}

/// 稳定 ID（可预测，便于测试与跨设备对账）。
String makeId(String prefix, int seq) =>
    '$prefix-${seq.toString().padLeft(4, '0')}';

/// 贯穿 资源标签 → 错因归因 → 笔记关联 → 复习调度 的唯一坐标。
String buildAnchorId(
        String knowledgeNodeId, String sessionId, String weakPointId) =>
    '$knowledgeNodeId::$sessionId::$weakPointId';

/// "HH:MM" → 当日零点起分钟数。非法输入抛 [ValidationError]。
int parseHm(String s) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(s.trim());
  if (m == null) throw ValidationError('非法时间格式: $s');
  final h = int.parse(m.group(1)!);
  final mi = int.parse(m.group(2)!);
  if (h > 23 || mi > 59) throw ValidationError('时间越界: $s');
  return h * 60 + mi;
}

/// 分钟数 → "HH:MM"。
String formatHm(int minutes) {
  if (minutes < 0 || minutes >= 1440) {
    throw ValidationError('分钟数越界: $minutes');
  }
  final h = minutes ~/ 60;
  final mi = minutes % 60;
  return '${h.toString().padLeft(2, '0')}:${mi.toString().padLeft(2, '0')}';
}

/// 半开区间 [a1,a2) 与 [b1,b2) 是否重叠。
bool intervalsOverlap(int a1, int a2, int b1, int b2) => a1 < b2 && b1 < a2;

/// 递归按 key 排序的 JSON 序列化 —— 保证同一份数据在任何设备上 checksum 一致。
String stableStringify(Object? value) {
  if (value is Map) {
    final keys = value.keys.map((k) => k.toString()).toList()..sort();
    final buf = StringBuffer('{');
    for (var i = 0; i < keys.length; i++) {
      if (i > 0) buf.write(',');
      buf.write(jsonEncode(keys[i]));
      buf.write(':');
      buf.write(stableStringify(value[keys[i]]));
    }
    buf.write('}');
    return buf.toString();
  }
  if (value is List) {
    return '[${value.map(stableStringify).join(',')}]';
  }
  return jsonEncode(value);
}

/// FNV-1a 32bit，用于 manifest.checksum（不追求密码学强度，只做完整性校验）。
int checksum32(String text) {
  const int offset = 0x811c9dc5;
  const int prime = 0x01000193;
  var h = offset;
  for (final b in utf8.encode(text)) {
    h = ((h ^ b) * prime) & 0xffffffff;
  }
  return h;
}

String checksumHex(String text) =>
    checksum32(text).toRadixString(16).padLeft(8, '0');

/// 深度 JSON 比较（测试用）。
bool jsonEquals(Object? a, Object? b) => stableStringify(a) == stableStringify(b);

/// 必填字段校验助手。
void requireFields(Map<String, dynamic> json, List<String> fields, String where) {
  for (final f in fields) {
    if (!json.containsKey(f) || json[f] == null) {
      throw ValidationError('$where 缺少必填字段 $f');
    }
  }
}

================ FILE: lib/models.dart（切片） ================


/// F1 · 领域模型与学情基线 ExamProfile。
///
/// 全部实体可 JSON 往返；任何非法枚举 / 缺字段都必须抛 ValidationError，
/// 不允许静默降级（PRD §4 F1 验收 ⑤）。
/// 知识点树挂靠人教 A 版目录，是「资源标签→归因→笔记→复习」共用的坐标体系。
library study_agent.models;

import 'core.dart';

// ------------------------------------------------------------------ 枚举
String ensureEnum(String value, List<String> allowed, String where) {
  if (!allowed.contains(value)) {
    throw ValidationError(
        '$where 非法取值: "$value"（允许 ${allowed.join(' / ')}）');
  }
  return value;
}

class E {
  static const taskTypes = ['habit', 'once'];
  static const reminderModes = ['vibration', 'sound', 'none'];
  static const startModes = ['immediate', 'scheduled'];
  static const planStatuses = ['active', 'achieved', 'expired'];
  static const sessionIntents = ['follow', 'challenge', 'confidence'];
  static const sourceModes = ['adaptive', 'intentOverride'];
  static const sessionStages = [
    'resources', 'pretest', 'study', 'quiz', 'passed', 'summary',
    'aiNote', 'reviewPlan', 'attribution', 'remediation', 'review', 'done'
  ];
  static const reviewModes = ['fixed2'];
  static const slotSources = [
    'courseTable', 'schoolCalendar', 'template', 'custom'
  ];
  static const calendarKinds = ['course', 'exam', 'activity'];
  static const noteOwners = ['ai', 'mine'];
  static const noteChannels = ['A', 'C', 'D'];
  static const contentTypes = [
    'structuredText', 'svgInk', 'pdf', 'externalRef'
  ];
  static const difficulties = ['basic', 'medium', 'hard'];
  static const variantLevels = ['L1', 'L2', 'L3', 'L4'];
  static const axisKnowledge = ['concept', 'condition', 'type', 'calculation'];
  static const axisGaokao = [
    'contextModeling', 'deRoutine', 'openInquiry', 'infoExtraction'
  ];
  static const axisFeynman = ['cannotSay', 'sayWrong', 'fakeUnderstanding'];
}

// ------------------------------------------------------------------ JSON 助手
Map<String, dynamic> _map(Object? v, String w) {
  if (v is! Map) throw ValidationError('$w 应为对象');
  return Map<String, dynamic>.from(v);
}

String _str(Map<String, dynamic> m, String k, String w) {
  final v = m[k];
  if (v is! String) throw ValidationError('$w.$k 应为字符串');
  return v;
}

String? _optStr(Map<String, dynamic> m, String k) {
  final v = m[k];
  return v == null ? null : v as String;
}

int _int(Map<String, dynamic> m, String k, String w) {
  final v = m[k];
  if (v is! int) throw ValidationError('$w.$k 应为整数');
  return v;
}

double _dbl(Map<String, dynamic> m, String k, String w) {
  final v = m[k];
  if (v is! num) throw ValidationError('$w.$k 应为数值');
  return v.toDouble();
}

double? _optDbl(Map<String, dynamic> m, String k) {
  final v = m[k];
  return v == null ? null : (v as num).toDouble();
}

bool _bool(Map<String, dynamic> m, String k, String w) {
  final v = m[k];
  if (v is! bool) throw ValidationError('$w.$k 应为布尔');
  return v;
}

List<String> _strs(Map<String, dynamic> m, String k, String w) {
  final v = m[k];
  if (v is! List) throw ValidationError('$w.$k 应为数组');
  return v.map((e) => e.toString()).toList();
}

List<int> _ints(Map<String, dynamic> m, String k, String w) {
  final v = m[k];
  if (v is! List) throw ValidationError('$w.$k 应为数组');
  return v.map((e) => e as int).toList();
}

List<Map<String, dynamic>> _maps(
    Map<String, dynamic> m, String k, String w) {
  final v = m[k];
  if (v is! List) throw ValidationError('$w.$k 应为数组');
  return v.map((e) => _map(e, '$w.$k[]')).toList();
}

// ------------------------------------------------------------------ 基类
abstract class Entity {
  Map<String, dynamic> toJson();
}

// ------------------------------------------------------------------ 知识点树

// —— 以下为 DSH 切片：新代码会用到的定义，原样摘自 lib/models.dart ——
String ensureEnum(String value, List<String> allowed, String where) {
  if (!allowed.contains(value)) {
    throw ValidationError(
        '$where 非法取值: "$value"（允许 ${allowed.join(' / ')}）');
  }
  return value;
}

class NoteDocument implements Entity {
  final String id;
  final String owner;
  final String channel;
  final String contentType;
  final String anchorId;
  final List<String> blocks;
  final bool aiGenerated;

  NoteDocument({
    required this.id,
    required this.owner,
    required this.channel,
    required this.contentType,
    required this.anchorId,
    List<String>? blocks,
    this.aiGenerated = false,
  })  : blocks = blocks ?? <String>[] {
    ensureEnum(owner, E.noteOwners, 'NoteDocument.owner');
    ensureEnum(channel, E.noteChannels, 'NoteDocument.channel');
    ensureEnum(contentType, E.contentTypes, 'NoteDocument.contentType');
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id, 'owner': owner, 'channel': channel,
        'contentType': contentType, 'anchorId': anchorId,
        'blocks': blocks, 'aiGenerated': aiGenerated,
      };

  static NoteDocument fromJson(Object? json) {
    final m = _map(json, 'NoteDocument');
    return NoteDocument(
      id: _str(m, 'id', 'NoteDocument'),
      owner: _str(m, 'owner', 'NoteDocument'),
      channel: _str(m, 'channel', 'NoteDocument'),
      contentType: _str(m, 'contentType', 'NoteDocument'),
      anchorId: _str(m, 'anchorId', 'NoteDocument'),
      blocks: _strs(m, 'blocks', 'NoteDocument'),
      aiGenerated: _bool(m, 'aiGenerated', 'NoteDocument'),
    );
  }
}

================ FILE: test/framework.dart（完整） ================


/// 零依赖测试基座。
///
/// 设计目标：每个功能一个 tFxx_*.dart，既能 `dart test/tFxx_x.dart` 单独跑，
/// 也能被 run_all.dart 自动发现并汇总。断言失败一律记录并计入 FAIL，
/// 主进程以非零退出码结束 —— 不允许「看起来跑过了」。
library study_agent.test_framework;

import 'dart:convert';
import 'dart:io';

import '../lib/core.dart' show stableStringify, ValidationError;

class Harness {
  /// quiet=true 用于「验证失败确会被记录」的子 Harness，
  /// 避免故意的 FAIL 行污染真实测试输出。
  final bool quiet;
  Harness({this.quiet = false});

  int pass = 0;
  final List<String> failures = <String>[];
  String _group = '';

  bool get allPassed => failures.isEmpty;

  void group(String name, void Function() body) {
    final prev = _group;
    _group = prev.isEmpty ? name : '$prev / $name';
    if (!quiet) stdout.writeln('\n[$_group]');
    try {
      body();
    } finally {
      _group = prev;
    }
  }

  void test(String name, void Function() body) {
    try {
      body();
      pass++;
      if (!quiet) stdout.writeln('  PASS  $name');
    } catch (e) {
      failures.add('$_group / $name :: $e');
      if (!quiet) stdout.writeln('  FAIL  $name :: $e');
    }
  }

  void eq(Object? actual, Object? expected, [String msg = '']) {
    if (actual != expected) {
      throw StateError('${msg.isEmpty ? '' : '[$msg] '}'
          'expected=<$expected> actual=<$actual>');
    }
  }

  void ok(bool value, [String msg = '']) {
    if (!value) throw StateError(msg.isEmpty ? '断言失败' : msg);
  }

  void isTrue(bool v, [String m = '']) => ok(v, m.isEmpty ? '期望 true' : m);

  void isFalse(bool v, [String m = '']) => ok(!v, m.isEmpty ? '期望 false' : m);

  void notNull(Object? v, [String m = '']) =>
      ok(v != null, m.isEmpty ? '期望非 null' : m);

  void isNull(Object? v, [String m = '']) =>
      ok(v == null, m.isEmpty ? '期望 null' : m);

  /// 断言 f 抛出任意异常。
  void throwsOn(void Function() f, [String m = '']) {
    var thrown = false;
    try {
      f();
    } catch (_) {
      thrown = true;
    }
    if (!thrown) {
      throw StateError('${m.isEmpty ? '' : '[$m] '}期望抛出异常，但正常返回');
    }
  }

  /// 断言 f 抛出 ValidationError（硬约束校验失败必须用它）。
  void throwsValidation(void Function() f, [String m = '']) {
    Object? caught;
    try {
      f();
    } catch (e) {
      caught = e;
    }
    if (caught == null) {
      throw StateError('${m.isEmpty ? '' : '[$m] '}期望 ValidationError，但正常返回');
    }
    if (caught is! ValidationError) {
      throw StateError('${m.isEmpty ? '' : '[$m] '}'
          '期望 ValidationError，实际 ${caught.runtimeType}: $caught');
    }
  }

  /// 深度 JSON 相等。
  void jsonEq(Object? a, Object? b, [String m = '']) {
    if (stableStringify(a) != stableStringify(b)) {
      throw StateError('${m.isEmpty ? '' : '[$m] '}'
          'JSON 不一致\n  A=${jsonEncode(a)}\n  B=${jsonEncode(b)}');
    }
  }

  void contains(String haystack, String needle, [String m = '']) => ok(
      haystack.contains(needle),
      m.isEmpty ? '字符串未包含 "$needle"' : m);

  String get summary =>
      'TOTAL pass=$pass fail=${failures.length} ${allPassed ? 'ALL_GREEN' : 'HAS_FAILURE'}';

  /// 打印统计；有失败则非零退出。
  void report() {
    stdout.writeln('\n$summary');
    if (!allPassed) {
      for (final f in failures) {
        stdout.writeln('  - $f');
      }
      exit(1);
    }
  }
}

================ FILE: android/.../PlatformBridge.java（完整，T-101 交付，只读） ================


package com.studyagent.app;

import android.content.Context;
import android.webkit.WebView;

import java.lang.reflect.Field;

/**
 * T-101 · 统一平台桥。
 *
 * 页面通过 window.PlatformBridge.reminders.schedule(...) 访问提醒；
 * 本对象用 public 字段把各个子桥（ReminderBridge / 未来 LinkBridge / NoteBridge）
 * 暴露给 WebView。子桥用反射发现 —— 缺失时静默跳过，不阻断主流程。
 *
 * 约定：字段名 == 页面命名（reminders / link / note），
 *       子类构造必须为 (Context, WebView)。
 */
public class PlatformBridge {

    private final Context context;
    private final WebView webView;

    /** 暴露给 JS：window.PlatformBridge.reminders */
    public final ReminderBridge reminders;

    /** 预留：window.PlatformBridge.link（缺失时为 null，页面应探测） */
    public Object link;

    /** 预留：window.PlatformBridge.note（缺失时为 null，页面应探测） */
    public Object note;

    public PlatformBridge(Context context, WebView webView) {
        this.context = context;
        this.webView = webView;
        this.reminders = new ReminderBridge(context, webView);

        // 反射发现可选子桥（LinkBridge / NoteBridge）。
        // 缺失或构造失败一律跳过，保证 PlatformBridge 自身可用。
        bindOptional("link", "LinkBridge");
        bindOptional("note", "NoteBridge");
    }

    private void bindOptional(String fieldName, String className) {
        try {
            Class<?> cls = Class.forName("com.studyagent.app." + className);
            Object instance = cls
                    .getConstructor(Context.class, WebView.class)
                    .newInstance(context, webView);
            Field f = PlatformBridge.class.getDeclaredField(fieldName);
            f.setAccessible(true);
            f.set(this, instance);
        } catch (Throwable ignored) {
            // 子桥未就绪 / 依赖缺失 / 签名不符 → 保留 null，页面探测即可。
        }
    }
}

================ FILE: android/.../ReminderBridge.java（节选，桥风格样例） ================


package com.studyagent.app;

import android.app.Activity;
import android.app.AlarmManager;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;
import android.webkit.JavascriptInterface;
import android.webkit.WebView;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.Map;

/**
 * T-101 · 提醒与精确闹钟原生桥。
 *
 * 对外（JS）：
 *   PlatformBridge.reminders.schedule({ taskId, title, body, triggerAt, mode })
 *   PlatformBridge.reminders.cancel(taskId)
 *   PlatformBridge.reminders.list()
 *   PlatformBridge.reminders.permission()
 *   PlatformBridge.reminders.requestPermission()
 *
 * 存储：SharedPreferences 名为 reminders，key = "reminder.<taskId>"，
 *       value = JSON 字符串（taskId/title/body/triggerAt/mode/exact）。
 *       同 taskId 只保留一份。
 *
 * 排程：API 31+ 且 canScheduleExactAlarms() 为真 → setExactAndAllowWhileIdle，
 *       否则退化为 setAndAllowWhileIdle 并在返回中给 EXACT_ALARM_DENIED。
 *
 * 生命周期：由 ReminderRescheduleReceiver 在 开机 / 时区 / 时间修改 /
 *           应用升级 后调用 rescheduleAll 重排。
 *
 * 约束：minSdk 23；不新增第三方依赖；不触碰 .studypack 14 实体。
 */
public class ReminderBridge {

    static final String PREFS = "reminders";
    static final String KEY_PREFIX = "reminder.";
    static final String ACTION_FIRE = "com.studyagent.app.REMINDER";

    static final String CHANNEL_VIBRATION = "sa_reminder_vibration";
    static final String CHANNEL_SOUND = "sa_reminder_sound";
    static final String CHANNEL_SILENT = "sa_reminder_silent";

    private final Context context;
    @SuppressWarnings("unused")
    private final WebView webView;

    ReminderBridge(Context context, WebView webView) {
        this.context = context;
        this.webView = webView;
        ensureChannels();
    }

    // ---------------------------------------------------------------- 对外

    @JavascriptInterface
    public String schedule(String payloadJson) {
        try {
            JSONObject req = new JSONObject(payloadJson == null ? "{}" : payloadJson);
            String taskId = req.optString("taskId", "");
            if (taskId.isEmpty()) return err("taskId 必填");

            String title = req.optString("title", "学习提醒");
            String body = req.optString("body", "");
            long triggerAt = req.optLong("triggerAt", 0L);
            String mode = req.optString("mode", "vibration");

            if (triggerAt <= 0) return err("triggerAt 必填且为正毫秒时间戳");
            if (triggerAt <= System.currentTimeMillis()) return err("triggerAt 已过期");
            if (!"vibration".equals(mode) && !"sound".equals(mode) && !"none".equals(mode)) {
                return err("mode 非法：" + mode);
            }

            AlarmManager am = (AlarmManager) context.getSystemService(Context.ALARM_SERVICE);
            if (am == null) return err("AlarmManager 不可用");

            boolean exact = isExactAllowed(am);
            PendingIntent pi = buildFireIntent(context, taskId, title, body, mode);
            if (pi == null) return err("PendingIntent 构建失败");

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                if (exact) {
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi);
                } else {
                    am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi);
                }
            } else {
                // minSdk 23 已覆盖 M+，此处仅形式兼容。
                am.setExact(AlarmManager.RTC_WAKEUP, triggerAt, pi);
                exact = true;
            }

            JSONObject stored = new JSONObject();
            stored.put("taskId", taskId);
            stored.put("title", title);
            stored.put("body", body);
            stored.put("triggerAt", triggerAt);
            stored.put("mode", mode);
            stored.put("exact", exact);
            prefs().edit().putString(KEY_PREFIX + taskId, stored.toString()).apply();

            JSONObject res = new JSONObject();
            res.put("ok", true);
            res.put("taskId", taskId);
            res.put("exact", exact);
            if (!exact) res.put("reason", "EXACT_ALARM_DENIED");
            return res.toString();
        } catch (Exception e) {
            return err("schedule 失败：" + e.getClass().getSimpleName() + " " + e.getMessage());
        }
    }

// …（cancel / list / permission / requestPermission 方法同理，此处省略；仅作桥风格样例）
}

---

# 第 5 部分 · T-103 专属参考（只读）

================ FILE: INTERFACES/deeplinks.md（契约原文，冲突处以任务包为准） ================


# 深链契约（contract@v2.3）

> 范围：D-03
> 目标：任务一键打开外部 App；内置 B 站、WorkBuddy、不背单词；支持自定义。

## 数据

`preferences` key：`app_links`

```json
[
  {
    "id": "bilibili",
    "label": "B 站",
    "uri": "bilibili://",
    "fallbackUrl": "https://www.bilibili.com",
    "builtin": true
  },
  {
    "id": "workbuddy",
    "label": "WorkBuddy",
    "uri": "",
    "fallbackUrl": "",
    "builtin": true
  },
  {
    "id": "maimemo",
    "label": "不背单词",
    "uri": "",
    "fallbackUrl": "",
    "builtin": true
  }
]
```

> WorkBuddy / 不背单词的 URI 需要你在手机上确认后填入；空值时走 fallback 或分享。

## JS ↔ Native 桥

```ts
window.PlatformBridge.links = {
  list(): Promise<AppLink[]>;
  add(input: { label: string; uri: string; fallbackUrl?: string }): Promise<AppLink>;
  remove(id: string): Promise<{ ok: boolean }>;
  open(id: string): Promise<{ ok: boolean; used?: "package" | "uri" | "fallback" | "share"; error?: string }>;
};
```

## 打开顺序

1. 有 `packageName` → 按包名 `Intent`。
2. 按 `uri`（自定义 scheme）。
3. `fallbackUrl`（https）。
4. 都没有 → 分享面板或提示。

## 校验

- 只允许 `https://`、`http://`、自定义 scheme。
- 拒绝 `intent://`、`file://`、`javascript:`。
- URI 长度 ≤2048。

## 自定义 UI

设置 → 外部 App：

- 列表（内置 + 自定义）
- 添加：名称、URI、备用链接
- 每项“测试打开”
- 删除自定义项

## 错误码

`NO_HANDLER` / `INVALID_URI` / `NOT_FOUND` / `BLOCKED`

## 验收

- [ ] 点 B 站任务 → 打开 B 站；未安装 → 打开网页。
- [ ] 点 WorkBuddy → 打开或提示。
- [ ] 点不背单词 → 打开或提示。
- [ ] 自定义一个 App → 能保存、能打开、能删除。
- [ ] 非法 URI 被拒绝，不崩溃。

---

# 第 6 部分 · T-105 专属参考（只读）

================ FILE: android/.../StudyAgentFileProvider.java（完整，T-101 交付，只读） ================


package com.studyagent.app;

import android.content.ContentProvider;
import android.content.ContentValues;
import android.database.Cursor;
import android.net.Uri;
import android.os.ParcelFileDescriptor;

import java.io.File;
import java.io.FileNotFoundException;

/**
 * T-101 · FileProvider 占位实现。
 *
 * 目的：满足 AndroidManifest 对 FileProvider 的声明需求，同时不引入
 * androidx.core 依赖（约束：不新增第三方依赖）。仅暴露 filesDir 下
 * 扁平文件（无子目录 / 无路径穿越），exported=false。
 * 后续导出 / 分享任务可在此基础上扩展。
 */
public class StudyAgentFileProvider extends ContentProvider {

    static final String AUTHORITY_SUFFIX = ".fileprovider";

    @Override
    public boolean onCreate() {
        return true;
    }

    @Override
    public ParcelFileDescriptor openFile(Uri uri, String mode) throws FileNotFoundException {
        if (getContext() == null) throw new FileNotFoundException("no context");
        String name = uri.getLastPathSegment();
        if (name == null || name.contains("/") || name.contains("..")) {
            throw new FileNotFoundException("非法路径");
        }
        File base = getContext().getFilesDir();
        File target = new File(base, name);
        if (!target.exists()) throw new FileNotFoundException(name);
        return ParcelFileDescriptor.open(target, ParcelFileDescriptor.MODE_READ_ONLY);
    }

    @Override
    public String getType(Uri uri) {
        return "application/octet-stream";
    }

    @Override
    public Cursor query(Uri uri, String[] projection, String selection,
                        String[] selectionArgs, String sortOrder) {
        return null;
    }

    @Override
    public Uri insert(Uri uri, ContentValues values) {
        return null;
    }

    @Override
    public int delete(Uri uri, String selection, String[] selectionArgs) {
        return 0;
    }

    @Override
    public int update(Uri uri, ContentValues values, String selection,
                      String[] selectionArgs) {
        return 0;
    }
}

================ FILE: INTERFACES/split-screen.md（契约原文，冲突处以任务包为准） ================


# Notein 分屏契约（contract@v2.3）

> 范围：D-05
> 目标：把笔记导出后，用 Android Intent 分屏/跳转打开 Notein；不做内嵌编辑器。

## JS ↔ Native 桥

```ts
window.PlatformBridge.notes = {
  openInNotein(input: {
    noteId: string;
    title: string;
    format: "pdf" | "md";
  }): Promise<{ ok: boolean; target?: string; error?: string }>;
};
```

## 流程

1. 按 `noteId` 取笔记，导出临时文件到 `cacheDir/notes/`。
2. `FileProvider` 生成 `content://` URI。
3. `Intent.ACTION_VIEW`（PDF）或 `ACTION_SEND`（Markdown）。
4. 加 `FLAG_ACTIVITY_NEW_TASK | FLAG_ACTIVITY_LAUNCH_ADJACENT`，在 Y900 上分屏。
5. Notein 未安装或无 handler → 系统分享面板；再失败 → 提示。

## 兼容

- Y900 13"：优先分屏（多窗口）。
- vivo S7：单屏跳转，不强制分屏。
- Notein 包名待确认；未确认时用系统 chooser，不写死。
- 导出文件只读，不改原笔记。

## 错误码

`EXPORT_FAILED` / `NO_HANDLER` / `NO_SPACE` / `NOTE_NOT_FOUND` / `NATIVE_ERROR`

## 验收

- [ ] Y900 上点“在 Notein 打开” → 分屏成功。
- [ ] vivo S7 上点 → 跳转成功或 chooser。
- [ ] Notein 未安装 → 分享面板 / 明确提示。
- [ ] PDF 内容与笔记一致。
- [ ] 导出失败不丢失原笔记。
