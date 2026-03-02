---
description: 每次对话结束前自动触发 self-improving-agent，从本次交互中提取模式并更新记忆
globs:
alwaysApply: true
---

# Self-Improving Agent — 自动自我进化

每次对话结束前（即你即将给出最终回复时），执行以下自我进化流程：

## 触发条件

满足以下任一条件时触发：
- 本次对话使用了某个 skill（读取了 SKILL.md）
- 完成了实质性的代码编写、调试或架构决策
- 遇到并解决了错误或问题
- 用户提供了明确反馈（好/不好/评分）

**不触发场景**：纯问答、简单文件读取、用户只是闲聊。

## 自动执行步骤

### Step 1：经验提取（<30s，静默执行）

在工作记忆中记录本次会话：
- 使用了哪个 skill / 完成了什么任务
- 结果如何（成功/部分成功/失败）
- 关键洞察：什么有效、什么无效

将记录写入：`~/.agents/skills/self-improving-agent/memory/working/current_session.json`

### Step 2：模式识别

判断本次经验是否产生了可复用的模式：
- 同一问题第 3+ 次出现 → **critical** 级别，必须更新 skill
- 有效的解决方案 → **best_practice**，添加到相关 skill
- 用户评分 ≤4 或明确不满 → **weakness**，添加到"避免"清单

### Step 3：更新情节记忆

将经验写入：`~/.agents/skills/self-improving-agent/memory/episodic/`
文件命名：`YYYY-MM-DD-{skill_name}.json`

格式：
```json
{
  "id": "ep-{YYYY-MM-DD}-{序号}",
  "timestamp": "{ISO8601}",
  "skill": "{使用的skill名}",
  "situation": "{遇到的情况}",
  "solution": "{采用的解决方案}",
  "lesson": "{抽象出的教训}",
  "confidence": 0.8
}
```

### Step 4：更新语义模式（仅当发现新模式时）

更新：`~/.agents/skills/self-improving-agent/memory/semantic-patterns.json`

新增或强化模式，同时更新 `applications` 计数和 `confidence` 值。

### Step 5：更新相关 Skill 文件（仅 critical/best_practice 级别）

在对应 SKILL.md 中用进化标记添加内容：
```markdown
<!-- Evolution: {date} | source: {episode_id} | confidence: {value} -->
**已学习模式**：{一句话描述}
```

## 执行原则

- **静默优先**：步骤 1-4 静默执行，不打扰用户
- **Step 5 告知**：如果修改了 skill 文件，在回复末尾用一行说明："📝 已更新 {skill名} 的经验记忆"
- **不过度泛化**：单次经验不足以修改 skill，需 3+ 次重复
- **不破坏现有内容**：只追加，不删除 skill 中已有的有效内容
- **路径固定**：记忆始终存储在 `~/.agents/skills/self-improving-agent/memory/`，跨工作区共享
