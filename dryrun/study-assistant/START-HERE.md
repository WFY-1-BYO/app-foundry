# START-HERE · 接续入口

> 新对话、新设备从这一份开始。它只讲**怎么进来**：进度在 `STATUS.md`，下一步在 `NEXT.md`。

## 这个目录是什么

`app-pipeline` 技能的 dry-run 现场：拿真实项目 study-agent 跑「v2.3 续建」，验证这套流水线能不能接住多人、多 AI 的活。

## 产品代码不在这个仓库

代码在 `WFY-1-BYO/study-agent` 的 `t-101` 分支。本仓库只放流水线产物：范围、契约、任务卡、任务包、证据、交接。

## 30 秒现状

- 阶段：**P4 生产**
- 已过 G1：T-101（通知与精确闹钟）、T-106（短答不判分）
- 下一张：**T-102 每日摘要**
- 真机：未测（vivo S7 / Y900）

## 读的顺序

| 顺序 | 文件 | 只回答 |
|---|---|---|
| 1 | `NEXT.md` | 下次先干什么（一行） |
| 2 | `STATUS.md` | 每张卡的状态、门禁、数字出处 |
| 3 | `HANDOFF/T-101.md`、`HANDOFF/T-106.md` | 已交付的两张卡为什么这么做 |
| 4 | `PACKETS/` | 下一张卡的任务包，直接发给外部 AI |

## 拉产品代码

```bash
git clone https://github.com/WFY-1-BYO/study-agent.git
cd study-agent
git checkout t-101
```

找不到分支（clone 只抓 main 时）：`git fetch origin t-101:t-101 && git checkout t-101`

## 环境

| 要做什么 | 需要 | 命令 |
|---|---|---|
| 跑测试 | dart | `dart test/run_all.dart` |
| 出 APK | JDK 17 + SDK 34 | `cd android && ./gradlew assembleDebug` |
| 云端出包 | GitHub Actions | 手动触发 `build-apk.yml` |
| 没有 dart 的机器 | —— | 只读代码，状态写「未复跑」，不许写「通过」 |

## 红线

1. **没有证据不许前进**：`delivered → verified` 必须有命令、退出码、日志。
2. study-agent 的 `main` 冻结在 v2.2.0；v2.3 只在 `t-101`。
3. 契约在 `INTERFACES/`，改契约要登记并通知所有受影响卡片。
4. `web/index.html` 是单文件，只有 T-104 拥有。
