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
