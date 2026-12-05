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
