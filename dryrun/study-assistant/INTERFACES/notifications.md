# 通知与提醒契约（contract@v2.3）

> 范围：D-01 / D-02 / D-04
> 存储：`preferences`，不改 `.studypack` 14 实体。

## 数据

`preferences` key：`reminder.<taskId>`

```json
{
  "triggerAt": "2026-12-06T06:50:00+08:00",
  "mode": "vibrate",
  "updatedAt": "2026-12-05T20:00:00+08:00"
}
```

`mode`：`vibrate` / `sound` / `silent`。

## JS ↔ Native 桥

```ts
window.PlatformBridge.reminders = {
  permission(): Promise<{
    notifications: "granted" | "denied" | "prompt";
    exactAlarm: "granted" | "denied" | "prompt";
  }>;
  requestPermission(): Promise<same>;
  schedule(input: {
    taskId: string;
    title: string;
    body: string;
    triggerAt: string;   // ISO8601
    mode: "vibrate" | "sound" | "silent";
  }): Promise<{ ok: boolean; fireAt?: string; error?: string }>;
  cancel(taskId: string): Promise<{ ok: boolean }>;
  list(): Promise<Array<{ taskId: string; triggerAt: string; mode: string }>>;
};
```

Native → JS：

```ts
window.onReminderFired({ taskId });
window.onReminderPermissionChanged({ notifications, exactAlarm });
window.onReminderError({ taskId, code });
```

## 行为

- 有精确闹钟权限 → `AlarmManager.setExactAndAllowWhileIdle`；没有 → 非精确并返回 `EXACT_ALARM_DENIED` 警告。
- 开机、时区变化、应用升级后自动重排。
- 任务完成 / 删除 / 关闭提醒 → `cancel`。
- 同一 `taskId` 只保留一个闹钟。
- App 在前台时，除了通知，还要在页面内提示。

## 错误码

`PERM_DENIED` / `EXACT_ALARM_DENIED` / `INVALID_TIME` / `TASK_NOT_FOUND` / `NATIVE_ERROR`

## 验收

- [ ] vivo S7（Android 10）：提前 10 分钟，振动模式生效。
- [ ] Y900 13"（Android 16）：通知出现，声音模式生效。
- [ ] 杀进程后，在系统允许范围内仍触发。
- [ ] 重启后自动重排。
- [ ] 静音模式：无声音、无振动。
- [ ] 权限被拒：页面提示去设置，不静默失败。
