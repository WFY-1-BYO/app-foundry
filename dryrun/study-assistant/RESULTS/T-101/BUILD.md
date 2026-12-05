# T-101 / T-106 Android 编译结果

- 工作流：`build-apk.yml`
- 分支：`t-101`
- 运行：**成功**
- Run：https://github.com/WFY-1-BYO/study-agent/actions/runs/47510707127
- 产物：`study-agent-v2.0.0-apk`（52 KB，debug APK）

## 说明

- 第一次构建失败：Gradle wrapper 8.0 < AGP 8.7.2 要求的 8.9；本地修 `b4881b1`，重跑成功。
- 这只证明 **Java/Dart 能编译、APK 能产出**；通知、精确闹钟、振动/声音/无仍要在 vivo S7 / Y900 上真机验收。
- T-106 的 patch 也包含在这次构建里。
