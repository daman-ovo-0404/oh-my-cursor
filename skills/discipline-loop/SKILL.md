---
name: discipline-loop
description: "复杂任务的执行-审查-打回-修复循环编排。当 discipline-loop rule 激活时，必须读取本文件。触发词：ultrawork、discipline、仔细做、认真做、高质量、discipline-loop。"
---

# Discipline Loop — 完整流程指南

本文件由 `~/.cursor/rules/discipline-loop.md` 引用。Rule 定义 WHEN 和 MUST，本文件定义 HOW。

## Phase 1：任务拆解

将用户请求拆解为原子 todo 列表。每个 todo 必须满足：
- 可独立完成（不依赖其他 todo 的中间产物，或依赖已明确）
- 有明确的"完成"标准（可审查）
- 粒度：一个 todo 对应一次有意义的代码/文件变更

拆解完成后用 TodoWrite 创建列表，第一个设为 `in_progress`。

## Phase 2：执行

### 串行执行（默认）

逐个执行 todo。适用于有依赖关系的任务。

### 并行执行（可选）

当多个 todo 之间无依赖时，可用 Task subagent 并行执行（最多 4 个）。每个 subagent 的 prompt 必须包含：
- 明确的任务描述
- 相关文件路径
- 完成标准

## Phase 3：审查门禁

每个 todo 执行完毕后，根据变更类型选择审查方式：

### 轻审（主 Agent 自审）

适用于：单文件变更、配置修改、文档更新、样式调整。

自审检查清单：
1. 变更是否达成 todo 描述的目标？
2. 是否引入了明显的 bug 或逻辑错误？
3. 是否有废话注释（参照 comment-checker rule）？
4. 是否破坏了现有功能的接口？

判定后直接进入 Phase 4。

### 重审（code-reviewer subagent）

适用于：多文件代码变更、架构级修改、涉及测试的变更、用户明确要求高质量。

启动 code-reviewer subagent，prompt 模板：

```
审查以下代码变更。输出判定（PASS / FIXABLE / REJECT）和理由。

变更范围：[列出修改的文件]
变更目的：[todo 描述]
关注点：
- 逻辑正确性
- 边界条件
- 错误处理
- 性能隐患
- 接口兼容性

判定标准：
- PASS：无问题或仅有风格建议
- FIXABLE：有具体可修复的问题（列出每个问题和修复方向）
- REJECT：问题严重到无法局部修复，需要重新设计
```

### 领域专用审查

当任务属于特定领域时，替代或追加对应的审查流程：

| 领域 | 对应 Skill | 替代/追加 |
|---|---|---|
| 视频渲染 | `video-quality-gate` | 替代，走完整 Layer 1-3 |
| 字幕校对 | `cn-subtitle-qc` / `jp-subtitle-qc` / `en-subtitle-qc` | 替代 |
| 音频处理 | `audio-quality-gate` | 替代 |
| 前端 UI | code-reviewer + 主 Agent 视觉检查 | 追加浏览器截图验证 |

## Phase 4：处置

### PASS

```
1. 标记当前 todo 为 completed
2. 推进下一个 pending todo 为 in_progress
3. 回到 Phase 2
```

### FIXABLE

```
1. 保持当前 todo 状态不变
2. 新增修复 todo，id 编码轮次：
   - 原 todo: implement-auth
   - 第一次修复: fix-auth-v1
   - 第二次修复: fix-auth-v2
   - 第三次修复: fix-auth-v3（触发熔断）
3. 修复 todo 的 content 使用精简修复指令（见下方模板）
4. 执行修复 todo
5. 回到 Phase 3 重新审查
```

**精简修复指令模板**（传给修复 subagent 时不超过 500 字）：

```
修复任务：[原 todo 描述]
审查判定：FIXABLE
问题清单：
  1. [问题描述] → [修复方向]
  2. [问题描述] → [修复方向]
相关文件：[路径列表]
约束：只修复上述问题，不要做额外重构。
```

### REJECT

```
1. 标记当前 todo 为 cancelled
2. 在 todo content 追加原因
3. 向用户报告：哪个任务被拒绝、为什么、建议的替代方案
4. 继续推进其余 pending todo
```

## Phase 5：熔断

### 轮次熔断

同一问题的修复 todo 到达 v3 时：
1. 不再尝试修复
2. 将原 todo 标记为 cancelled
3. 向用户报告："[任务名] 经过 3 轮修复仍未通过审查，已熔断。问题：[列出未解决的问题]。建议：[人工介入方向]"

### 进展通知

循环进入第 3 轮时，在执行前先告知用户：
"[任务名] 正在进行第 3 轮修复（最后一轮），之前的问题是 [简述]。"

## 完成报告

所有 todo 处理完毕后（全部 completed 或 cancelled），输出简要报告：

```
## Discipline Loop 报告
- 总任务：N 个
- 完成：X 个
- 熔断：Y 个（列出原因）
- 审查轮次：共 Z 轮
- [如有熔断] 建议人工处理：[具体建议]
```

## 与其他 Rules/Skills 的协作

| 组件 | 协作方式 |
|---|---|
| `todo-enforcer` rule | todo-enforcer 保证不停，discipline-loop 保证每步有审查。两者互补不冲突 |
| `comment-checker` rule | 审查环节自然包含注释质量检查，无需额外触发 |
| `self-improving-agent` rule | 所有 todo 完成后、最终回复前执行自我进化。discipline-loop 优先级高于 self-improving |
| `video-quality-gate` skill | 视频任务时替代通用审查，走 Layer 1-3 完整流程 |
| `init-deep` skill | 无直接关系，互不干扰 |
