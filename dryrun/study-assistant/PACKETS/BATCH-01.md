# BATCH-01 派工单 · 2026-12-05

| 项 | 内容 |
|---|---|
| 执行 AI | DeepSeek（免费限流）；额度不足 → 元宝选 DeepSeek 模型 |
| 任务 | T-103 深链 → T-105 Notein 导出，同一个对话按顺序做 |
| 预计 | 单卡 10–15 分钟，合计约 30 分钟 |
| 批次预算 | 16 条消息。用到 13 条还没完成 T-105 → 停，T-105 落 `blocked` |
| 不派 | T-104（等 T-103 / T-105 落地）；T-102 / T-106 待真机验收 |

## 搬运步骤（用户操作）

全程只有一个文件：`PACKETS/BATCH01-给DeepSeek.md`。

1. 开新对话，打开 `BATCH01-给DeepSeek.md`，复制全文贴进去，发：「按文件做。」
2. 收到 T-103 回传 → **原样**存到 `RESULTS/T-103/raw.md`（不要改内容）。
3. 在同一对话发：「继续。」
4. 收到 T-105 回传 → 存到 `RESULTS/T-105/raw.md`。
5. 告诉 DSH：「BATCH-01 回传已存。」

中途它问文件里已有答案的问题 → 回「按文件执行」。

## DSH 回收后要做

1. 三样齐不齐：文件 / `EVIDENCE` / `HANDOFF`。缺一退回。
2. 契约对账：桥名、方法名、存储 key 与 `PlatformBridge` 实际挂载一致。
3. 本地跑 `tF22`、`tF24`、`run_all`，再跑 Java 编译。
4. 通过 → `delivered`，commit + push（消息带任务 ID）；真机项交用户。

## 给 DSH：派发文件怎么来

- 派发只用 `BATCH01-给DeepSeek.md`。
- `T-xxx.packet.md`、`00-工程约定.md`、`B01-Txxx-附件包.md` 是装配源，**不要直接派发**。
- 改了任一源文件后，在 `PACKETS/` 下重新拼：
  `python3 build_dispatch.py B01 BATCH01-给DeepSeek.md T-103 T-105`
