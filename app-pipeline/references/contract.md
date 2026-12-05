# contract — 接口契约

> 上游：`design`、`scope`
> 下游：`task-card`、`integration`、`acceptance`
> 产出：`INTERFACES/routes.md`、`INTERFACES/data-model.md`、`INTERFACES/api.md`、组件 props 表

## 目的

契约是所有工种的共同语言，是“拼图吻合”的物理基础。没有契约，任务卡写得再好也拼不上。

**一条规则：先定契约，再派实现。** 契约没定清楚，任务卡不许发。

## 棕地增量契约

已有项目只写**增量接口**；已有契约以代码为准，不重写。新能力统一走平台适配层，业务代码不直接调原生。

## 五类接口

### 1. 路由

```md
| 路径 | 名称 | 页面 | 参数 | 守卫 |
|---|---|---|---|---|
| /login | login | LoginPage | - | 公开 |
| /home | home | HomePage | - | 需登录 |
| /detail/:id | detail | DetailPage | id: string | 需登录 |
```

规则：

- 路径小写 + 短横线；名称 camelCase。
- 参数必须写类型和是否必填。
- 守卫只写“公开 / 需登录 / 需完成引导”，不写实现。

### 2. 数据模型

```md
## Transaction
| 字段 | Dart 类型 | JSON key | 必填 | 约束 |
|---|---|---|---|---|
| id | String | id | 是 | uuid |
| amount | int | amount | 是 | 单位：分，> 0 |
| category | String | category | 是 | 枚举：food/transport/other |
| createdAt | DateTime | created_at | 是 | ISO8601，UTC |
| note | String? | note | 否 | ≤100 字 |
```

规则：

- 金额一律用 `int` 分，不用 double。
- 时间用 UTC ISO8601，展示时再转本地。
- 枚举用字符串，不用序号。
- 可空字段标 `?`。

### 3. API / 仓储

本地优先的应用，用仓储接口：

```dart
abstract class TransactionRepository {
  Future<List<Transaction>> list();
  Future<void> add(Transaction tx);
  Future<void> delete(String id);
}
```

有远程接口时：

```md
## POST /api/transactions
请求：{ amount: int, category: string, created_at: string }
200：{ id: string }
400：{ error: "INVALID_AMOUNT" | "INVALID_CATEGORY" }
```

规则：

- 方法名用动词：list / add / update / delete。
- 错误码用大写下划线，不用自然语言。
- 每个接口写清成功与失败两种返回。

### 4. 组件接口

```md
## AmountInput
props:
- controller: TextEditingController
- onChanged: ValueChanged<int>
- errorText: String?
状态：default / focused / error / disabled
```

规则：

- 组件只暴露 props，不直接读全局状态。
- 每个组件写清四态。
- 样式只取 `DESIGN-SYSTEM.md` 的 token。

### 5. 状态机

页面状态：

```text
idle → loading → success
              ↘ empty
              ↘ error
```

任务状态：

```text
todo → doing → delivered → verified → integrated → regression → accepted
异常：blocked
```

非法转移一律拒绝。

## 平台能力适配

跨端 App 必须单列这张表；没有适配方案就不许排任务。

| 能力 | Android | Windows | Web | 方案 |
|---|---|---|---|---|
| 本地通知 | 本地通知 | 托盘通知 / 无 | 浏览器通知 | 平台适配层 |
| 后台执行 | WorkManager / 前台服务 | 无 | Service Worker | 降级 |
| 文件导出 | SAF | 文件选择器 | 下载 | 统一 `ExportService` |
| 深链跳转 | Intent | 默认浏览器 | window.open | `UrlService` |
| 本地数据库 | SQLite | SQLite | IndexedDB / WASM | `drift` |

规则：平台差异只允许出现在适配层，业务代码不许直接判断平台。

## 命名规范

| 对象 | 规则 | 例子 |
|---|---|---|
| 文件 | snake_case | `amount_input.dart` |
| 类 / 枚举 | PascalCase | `AmountInput` |
| 变量 / 方法 | camelCase | `onChanged` |
| 路由路径 | lower-kebab | `/transaction-detail` |
| JSON key | camelCase | `createdAt` |
| 数据库列 | snake_case | `created_at` |
| 功能 ID | F-01 | `F-01 记一笔` |
| 组件 ID | C-01 | `C-01 AmountInput` |
| 任务 ID | T-001 | `T-001 登录页` |

## 版本与变更

- 契约带版本：`contract@v1`，每次改都升版本。
- 变更请求 `CR-xxx`：

```md
## CR-001
- 改什么：
- 为什么：
- 影响任务：
- 迁移方式：
```

- 已发出的任务包不追改；受影响任务重发新版本包。
- 变更必须登记在 `CHANGELOG.md`。

## 一致性检查（G2 用）

- [ ] `flutter analyze` 通过
- [ ] 每个路由都在 `router.dart` 注册
- [ ] 组件都从统一的 `exports.dart` 导出
- [ ] 没有硬编码颜色/字号，全部取 token
- [ ] 数据字段与 JSON key 一致
- [ ] 没有重复组件
- [ ] 接口实现与契约签名一致
- [ ] 平台能力适配层已实现

## 示例：登录切片

```md
### 路由
/login → LoginPage（公开）

### 数据模型
## Session
| token | String | token | 是 |
| userId | String | userId | 是 |

### 仓储
abstract class AuthRepository {
  Future<Session> login(String phone, String code);
}
```

## 待补

- [ ] 自动检查脚本（路由注册 / 导出 / token 硬编码）
- [ ] 从契约生成 Dart 模型的脚本
