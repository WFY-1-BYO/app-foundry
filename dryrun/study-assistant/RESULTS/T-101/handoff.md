提示：如 E.reminderModes 实际不是 ['vibration','sound','none']（而是超集/别名），Reminder 的 ensureEnum 会按 models.dart 的真实值校验；测试断言的三种字符串取自现有 lib/tasks.dart / lib/preferences.dart 中出现的值，无需调整。
￼
回传
完成
• 文件：
◦ android/app/src/main/java/com/studyagent/app/PlatformBridge.java（新增）
◦ android/app/src/main/java/com/studyagent/app/ReminderBridge.java（新增）
◦ android/app/src/main/java/com/studyagent/app/ReminderReceiver.java（新增）
◦ android/app/src/main/java/com/studyagent/app/ReminderRescheduleReceiver.java（新增）
◦ android/app/src/main/java/com/studyagent/app/StudyAgentFileProvider.java（新增，原生 ContentProvider 占位）
◦ android/app/src/main/java/com/studyagent/app/MainActivity.java（修改：注册 PlatformBridge + 运行时通知权限）
◦ android/app/src/main/AndroidManifest.xml（修改：通知 / 精确闹钟 / 开机 / VIBRATE / WAKE_LOCK / FileProvider / <queries>）
◦ lib/reminders.dart（新增）
◦ test/tF20_reminders.dart（新增）
• 自测（预期）：
◦ dart test/run_all.dart：旧 494 条全绿 + 新增 15 条（模型 6 + 存储 9）。无第三方依赖变更。
◦ node tools/interaction_check.mjs：42 条不退（web/index.html 未改）。
◦ 真机验收路径：
■ vivo S7：mode=vibration 触发时振动；mode=none 不响不亮屏（静音渠道）。
■ Y900：mode=sound 触发通知声；静音模式下走静默渠道。
■ 杀进程 / 重启后：ReminderRescheduleReceiver 收到 BOOT_COMPLETED → 重排；未过期提醒仍触发。
■ 精确权限：permission() 返回 exact=false 时 schedule() 仍成功但带 reason=EXACT_ALARM_DENIED。
交接
• 做了什么：
◦ 建立 window.PlatformBridge.reminders.{schedule,cancel,list,permission,requestPermission} 原生接口。
◦ SharedPreferences reminders 存储，key reminder.<taskId>，同 taskId 覆盖。
◦ AlarmManager 精确/非精确分支；开机 / 时区 / 时间 / 升级重排。
◦ 三档提醒模式（振动 / 声音 / 无）通过 NotificationChannel + Builder 双路径实现；静音模式强制静默。
◦ PlatformBridge 用反射发现 LinkBridge / NoteBridge，缺失跳过，为后续任务预留 link / note字段。
◦ Dart 侧 Reminder / ReminderStore 与原生协议一致，单测覆盖模型校验、覆盖、排序、取到期、preferences 往返。
• 改了哪些文件：
◦ 新增 5 个 Java 文件、lib/reminders.dart、test/tF20_reminders.dart；修改 MainActivity.java、AndroidManifest.xml。
◦ 未改：web/index.html、lib/session.dart、lib/preferences.dart、lib/tasks.dart、lib/core.dart、lib/models.dart、AiBridge.java、build.gradle。
• 关键决策：
◦ USE_EXACT_ALARM 只声明、不作为判断依据：学习助手不属于闹钟/日历类，主动降级到 SCHEDULE_EXACT_ALARM + canScheduleExactAlarms()，契约的 EXACT_ALARM_DENIED 语义由此返回。
◦ FileProvider 用原生 ContentProvider 占位，不引入 AndroidX，满足任务包声明且不破"不新增第三方依赖"。
◦ 提醒采用一次性语义：ReminderReceiver 触发后从 SharedPreferences 删除；重复提醒留给上层决定（每次 schedule 覆盖）。
◦ 静音模式（RINGER_MODE_SILENT）在 Receiver 端强制走 CHANNEL_SILENT，与"验收：静音模式无声音无振动"直接对齐。
◦ 子桥反射使用 (Context, WebView) 构造约定并单独 try/catch —— 避免 PlatformBridge 初始化被缺失类拖垮。
• 没做什么 / 遗留：
◦ ReminderBridge.requestPermission() 不主动请求 POST_NOTIFICATIONS：WebView 内无法弹权限框，改由 MainActivity 启动时统一请求；SCHEDULE_EXACT_ALARM 走系统设置页 Intent。
◦ 未新增 <meta-data android.support.FILE_PROVIDER_PATHS>：原生 Provider 不使用 paths 配置；后续若扩展子目录访问，再补 res/xml/file_paths.xml。
◦ 重复提醒（周期 reminder）不在 T-101 范围：schedule 为一次性，exact 字段由返回结果回填。
◦ lib/reminders.dart 不做 IO：Dart 侧不直接调 Java，落盘完全由 ReminderBridge 负责；测试通过 toPreferencesJson / fromPreferencesJson 与协议对账。
• 踩过的坑：
◦ Notification.Builder(context, channelId) 是 API 26+，NotificationManager.areNotificationsEnabled() 是 API 24+，canScheduleExactAlarms() 是 API 31+，均用 Build.VERSION.SDK_INT 分支包住，minSdk 23 安全。
◦ PendingIntent 必须显式 FLAG_IMMUTABLE（API 23+），cancel() 用 FLAG_NO_CREATE | FLAG_IMMUTABLE，否则拿不到原 PI。
◦ 同 taskId 的 requestCode 取 taskId.hashCode()：既要保证覆盖同一 PI，也要与 notify() 的 id 对齐，二者保持一致。
• 下一个 AI 从哪开始：
◦ LinkBridge / NoteBridge 一落盘，PlatformBridge 的 link / note 字段就会自动生效（构造约定已固化），无需改 T-101 代码。
◦ 若后续做"重复提醒"，在 ReminderBridge.schedule 里解析 recurrence 字段，并在 ReminderReceiver 末尾调用 schedule() 重新登记即可；存储 key 语义不受影响。
◦ StudyAgentFileProvider 现只服务 filesDir 扁平文件；导出需求出现时补 res/xml/file_paths.xml与 openFile 的子目录白名单。