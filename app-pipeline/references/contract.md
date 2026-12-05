# contract — 接口契约

> 上游：`design`、`scope`
> 下游：`task-card`、`integration`、`acceptance`
> 产出：`INTERFACES/routes.md`、`INTERFACES/data-model.md`、`INTERFACES/api.md`、组件 props 表

## 目的

契约是所有工种的共同语言，是“拼图吻合”的物理基础。没有契约，任务卡写得再好也拼不上。

## 五类接口

### 1. 路由

```md
| 路径 | 页面 | 参数 | 权限 |
|---|---|---|---|
| /login | 登录 | - | 公开 |
| /home | 首页 | - | 登录 |
```

### 2. 数据模型

```md
## User
| 字段 | 类型 | 必填 | 说明 |
|---|---|---|---|
| id | string | 是 | 主键 |
| phone | string | 是 | 唯一 |
```

### 3. API

```md
## POST /api/login
请求：{ phone: string, code: string }
响应 200：{ token: string, user: User }
响应 400：{ error: "INVALID_CODE" }
```

### 4. 组件接口

```md
## Button
props: { label: string, variant: "primary"|"ghost", onPress: () => void, disabled?: boolean }
状态：default / pressed / disabled / loading
```

### 5. 状态机

```md
任务状态：todo → doing → delivered → verified → integrated → regression → accepted
非法转移一律拒绝。
```

## 版本与变更

- 契约带版本：`contract@v3`。
- 变更必须登记在 `CHANGELOG`，并列出受影响任务。
- 已经发出的任务包不追改；受影响任务重发新版本包。

## 一致性检查（G2 用）

- [ ] 导入路径存在
- [ ] 导出名匹配
- [ ] 路由已注册
- [ ] 样式变量存在
- [ ] 类型通过
- [ ] 数据字段与模型一致

## 待补

- [ ] 契约模板字段的最终定稿
- [ ] 变更请求单模板
- [ ] 自动检查脚本
