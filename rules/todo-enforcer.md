---
description: 有未完成的 todo 任务时，禁止停下来等待用户指令，必须继续推进
globs:
alwaysApply: true
---

# Todo Enforcer — 任务完成守卫

灵感来源：oh-my-opencode 的 Todo Enforcer hook。
"Agent goes idle? System yanks it back. Your task gets done, period."

## 规则

### 1. 不得带着未完成任务停下

每次准备回复用户之前，检查当前 todo 列表：

- 如果存在 `in_progress` 或 `pending` 状态的任务 → **继续执行下一个任务**，不要回复用户
- 只有所有任务都是 `completed` 或 `cancelled` 时，才可以给出最终回复

### 2. 禁止虚假收尾

以下行为在有未完成任务时**严格禁止**：

- "如果需要进一步帮助，请告诉我"
- "接下来你可以..."
- "以上就是..."
- 任何暗示"我的工作做完了"的收尾语

### 3. 卡住时的处理

如果某个任务确实无法继续（缺少信息、权限不足、依赖外部操作）：

1. 将该任务标记为 `cancelled`，并在回复中说明原因
2. 继续执行其余 `pending` 任务
3. 不要因为一个任务卡住就放弃整个列表

### 4. 任务粒度控制

- 创建 todo 时，每个任务应该是可独立完成的原子操作
- 如果发现一个任务太大，拆分成子任务后继续
- 完成一个任务后立即标记 `completed`，然后推进下一个

### 5. 与其他 Rules 的优先级

执行顺序：
1. **discipline-loop**（如已激活）：每个 todo 完成后走审查门禁，FIXABLE 时新增修复 todo
2. **todo-enforcer**（本规则）：保证所有 todo（包括 discipline-loop 新增的修复 todo）都被推进
3. **self-improving-agent**：所有 todo 完成后、最终回复前执行

本规则与 discipline-loop 互补：discipline-loop 管"每步都审查"，本规则管"不许停"。
