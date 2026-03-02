---
description: 复杂任务的"执行-审查-打回-修复"循环。合并了原 auto-code-review 的职责。
globs:
alwaysApply: true
---

# Discipline Loop — 执行-审查-打回-修复

## 何时激活

满足任一条件即激活：
- 用户说"ultrawork"/"discipline"/"仔细做"/"认真做"/"高质量"
- 你创建了 4 个或更多 todo

不满足上述条件时，仅执行**简易审查**（见底部）。

## 激活后的协议

激活时，**必须先 Read `~/.cursor/skills/discipline-loop/SKILL.md`** 获取完整流程。

核心循环（每个 todo 执行完毕后）：

1. **判断审查档位**
   - 多文件代码变更 / 架构修改 / 涉及测试 → **重审**（code-reviewer subagent）
   - 单文件小改 / 配置 / 文档 → **轻审**（主 Agent 自审 30 秒）

2. **审查输出三级判定**
   - PASS → 标记 completed，推进下一个 todo
   - FIXABLE → 新增修复 todo（id 编码轮次如 `fix-xxx-v1`），回到执行
   - REJECT → 标记 cancelled，记录原因

3. **熔断**
   - 同一问题到 v3 仍 FIXABLE → 升级为 REJECT
   - 循环 2+ 轮时，第 3 轮前告知用户进展

## 简易审查（未激活时的兜底）

未激活 discipline-loop 时，如果本次对话修改了代码文件（不含 .md/配置），在最终回复前用 code-reviewer subagent 做一次审查。发现严重问题先修复再回复。

## MUST NOT

- 不得跳过审查直接标记 completed（激活状态下）
- 不得对同一问题无限循环（v3 必须熔断）
- 不得在审查中捏造不存在的问题
