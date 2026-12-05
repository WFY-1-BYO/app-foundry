# acceptance — 测试与验收

> 上游：`dispatch`、`integration`
> 下游：无（终态）
> 产出：`ACCEPTANCE.md`、`EVIDENCE/*.json`

## 目的

测试不能降级、不能跳过；**写代码的 AI 不能自己判自己过**。

四条铁律：

1. 没有证据文件，状态不许前进。
2. 跑不了记 `blocked`，不许记 `passed`。
3. 删测试、改测试来通过 = 违规。
4. 回归通过后再改任何代码，G3 作废，重跑。

## 测试层级

| 层级 | 命令 | 通过标准 |
|---|---|---|
| 静态 | `flutter analyze` + `dart format --set-exit-if-changed .` | 0 issue，格式无 diff |
| 单元 | `flutter test` | 全绿 |
| 契约 | `dart run tool/check_contract.dart` | 路由/导出/token/字段检查全过 |
| 集成 | `flutter test integration_test` | 全绿 |
| 端到端 | `flutter drive` 或人工走查 | 主流程走通 |
| 构建 | `flutter build apk --release` 等 | 产物存在且可安装/运行 |
| 回归 | 以上全跑 | 全绿 |

> 编译统一交给 GitHub Actions；本地只运行、验证、看结果。

## 证据格式

`EVIDENCE/T-003.json`：

```json
{
  "task": "T-003",
  "command": "flutter test test/auth/login_page_test.dart",
  "exitCode": 0,
  "timestamp": "2026-12-05T10:00:00+08:00",
  "logPath": "EVIDENCE/T-003.log",
  "gitCommit": "abc1234",
  "screenshots": ["EVIDENCE/T-003.png"],
  "artifacts": []
}
```

规则：

- `logPath` 指向的日志必须存在，且内容与命令对得上。
- `exitCode` 必须是 0；非 0 只能记 `blocked` 或退回。
- `gitCommit` 必须是当前提交。
- 构建类任务把产物路径写进 `artifacts`。

## 执行剖面与 EVIDENCE 归属

EVIDENCE 由谁跑，取决于工人的执行剖面，不搞一刀切：

- **有 shell 的工人**（桌面 Harness、能跑 dart/javac 的环境）：默认自己跑验收命令、自己出 EVIDENCE，证据里 `runner: worker`。
- **无 shell 的工人**（手机对话，只能贴文本）：交不出 EVIDENCE 是正常的，不因此判 `blocked`，也不许它伪造 `exit: 0` / `TOTAL`。它只交 `文件 + HANDOFF`；EVIDENCE 由 DSH 在自己的执行环境代跑生成，证据里写明 `runner: DSH`、`worker: <名称>`、`workerVerified: false`。
- **判断方法**：看回传——工人明说「无法执行 dart / javac」，或 EVIDENCE 里 `dartTestsRun: false` / `exit: null`，即按无 shell 处理，不要反复追问。
- **优先工人**：只要工人能跑，就优先工人跑；DSH 代跑是兜底，不是默认。
- DSH 代跑的命令、退出码、日志必须真实；代跑只核验证据，不等于替工人写代码。

## G1 单功能

每个任务交付后立刻做，顺序不能变：

1. **收货三件套**：约定路径的文件、`EVIDENCE/T-xxx.json`、`HANDOFF/T-xxx.md`。无 shell 工人按上一节只交文件 + HANDOFF，EVIDENCE 由 DSH 代跑补齐。
2. **DSH 重跑**：自己跑一遍验收命令，不信任 AI 的“我测过了”。
3. **检查清单**：逐条对照任务卡的验收清单。
4. **写证据**：把命令、退出码、日志、截图写进 `EVIDENCE/`。
5. **提交**：`git add` → `git commit -m "feat(T-003): ..."` → `git push`。
6. **更新状态**：`STATUS.md` 改成 `verified`。

任何一步不过 → 退回或 `blocked`，不许进 `verified`。

## G2 拼装

全部任务 verified 后：

- [ ] 按 `integration` 的顺序拼装
- [ ] 跑一致性检查（路由、导出、token、字段、重复组件）
- [ ] `flutter analyze` 通过
- [ ] `flutter build apk --release` 通过
- [ ] 打基线：`git tag baseline-<n>`

## G3 整体

- [ ] 全量回归（静态 + 单元 + 集成 + 构建三端）
- [ ] 人工验收清单逐条打勾
- [ ] 打发布 tag：`git tag v1.0.0`
- [ ] 记录已知问题

## 反作弊

- 不许删除、跳过、注释掉测试来“通过”。
- 不许改测试的期望值来迁就错误实现。
- 不许把预期输出写死在代码里。
- 不许只写“测试通过”而没有日志。
- 不许把密钥、账号写进仓库。
- DSH 必须自己重跑，且随机抽查至少一条断言。

## 回归失效规则

以下任一发生，之前的 G3 作废，必须重跑：

- 任何代码改动。
- 契约升版本（受影响任务重验）。
- 依赖升级。
- 数据模型变更。

## 人工验收清单

```md
- [ ] 每个 v1 功能按 Given/When/Then 走通
- [ ] 空 / 加载 / 错误 / 成功四态都有
- [ ] 无崩溃、无明显卡顿
- [ ] 视觉与选定方向一致
- [ ] 明确不做的功能确实没做
- [ ] 三端产物都能打开
```

判定只有 `通过 / 不通过`，不写“差不多”“基本可以”。

## GitHub Actions（编译全部交给它）

```yaml
name: ci
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter analyze
      - run: flutter test
  build:
    needs: test
    strategy:
      matrix:
        include:
          - os: ubuntu-latest
            target: apk
          - os: windows-latest
            target: windows
          - os: ubuntu-latest
            target: web
    runs-on: ${{ matrix.os }}
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter build ${{ matrix.target }} --release
      - uses: actions/upload-artifact@v4
        with:
          name: ${{ matrix.target }}
          path: build/
```

## 完成定义（DoD）

- [ ] v1 功能全部通过
- [ ] G1 / G2 / G3 全过
- [ ] APK / Windows / Web 三个产物都存在
- [ ] 人工验收清单全勾
- [ ] `v1.0.0` tag 已打

## 待补

- [ ] `tool/check_contract.dart` 检查脚本
- [ ] 证据生成脚本
- [ ] 回归用例清单
