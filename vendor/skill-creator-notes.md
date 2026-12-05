# 外部参考：Anthropic skill-creator

> 来源：https://github.com/anthropics/skills/tree/main/skills/skill-creator
> 许可：Apache-2.0
> 快照日期：2026-12-05

## 我们借了什么

1. **渐进披露**：元数据（name + description）常驻；SKILL.md 触发时加载；references 按需读。
2. **description 是触发器**：写清“做什么 + 什么时候用”，必要时稍微“推”一点，避免不触发。
3. **SKILL.md < 500 行**，超了分层；大于 300 行的 reference 加目录。
4. **测试用例**：2–3 个真实会说的话；有客观标准的才做自动断言。
5. **迭代循环**：草稿 → 跑测试 → 人评 → 改 → 再跑。
6. **描述优化**：20 条触发/不触发查询，训练/测试分开，防止过拟合。
7. **目录结构**：`scripts/` 确定性任务、`references/` 按需文档、`assets/` 输出素材。

## 我们没借什么

- `eval-viewer`、`run_loop.py`、`package_skill.py`：绑定 Claude Code / `claude -p`，DSH 用不上。
- 大规模并行子代理跑分：成本高，先人工评审 + dry-run。
- `.skill` 打包格式：DSH 直接读目录，不需要。

## 结论

**不整体安装**。把上面的原则吸收进本仓库；需要时再单独实现一个轻量 `skill-forge` 检查表。

## 备注

- DSH 的 SKILL.md 与 Anthropic 的格式兼容：YAML frontmatter 必填 `name` + `description`，可选 `whenToUse`、`metadata`、`disable-model-invocation`、`user-invocable`。
- DSH 额外支持目录式 skill 与根目录散装 `.md`；发现根见 `README.md` 的安装说明。
