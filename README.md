# oh-my-cursor

Opinionated Cursor IDE rules, skills, and MCP configs inspired by [oh-my-opencode](https://github.com/code-yeongyu/oh-my-opencode).

Not a port — a reimagining of the same philosophy within Cursor's architecture.

## What's inside

### Rules (`~/.cursor/rules/`, alwaysApply)

| Rule | What it does |
|---|---|
| **comment-checker** | Bans AI-generated slop comments. Only "why" comments allowed. |
| **discipline-loop** | Execute → review → reject → fix loop for complex tasks. Auto-activates on 4+ todos or when you say "ultrawork". Subsumes code review. |
| **todo-enforcer** | Agent cannot stop while todos remain. No fake sign-offs. |
| **self-improving-agent** | Extracts patterns from each conversation and updates episodic/semantic memory. Evolves skills over time. |

### Skills (`~/.cursor/skills/`)

| Skill | What it does |
|---|---|
| **discipline-loop** | Detailed Phase 1-5 workflow for the discipline loop: task decomposition, light/heavy review, fix-with-retry (max 3 rounds), circuit breaker, completion report. |
| **init-deep** | Scans project structure and generates hierarchical `AGENTS.md` files so agents auto-understand your codebase. Say "init-deep" to trigger. |

### MCP Servers (free, no API key)

| Server | What it does |
|---|---|
| **context7** | Real-time library documentation retrieval. Add `use context7` to prompts. |
| **grep** | Search 1M+ public GitHub repos for code patterns. |

## Install

```bash
git clone https://github.com/daman-ovo-0404/oh-my-cursor.git
cd oh-my-cursor
./install.sh
```

The installer:
- Copies rules and skills to `~/.cursor/`
- **Merges** MCP servers into your existing `mcp.json` (never overwrites)
- **Skips** files that already exist (delete first to reinstall)

Restart Cursor after installing.

## Design principles

**Rules are short, Skills are long.** Rules (alwaysApply) are injected every conversation — they're "context tax". Keep them under 50 lines. Detailed workflows go in Skills, loaded on demand.

**Two-tier review.** Light review (agent self-check) for small changes. Heavy review (code-reviewer subagent) for multi-file or architectural changes. No wasted cycles.

**Circuit breaker.** Same issue fails 3 rounds of fix → auto-escalate to REJECT, report to user. No infinite loops.

**No overlap.** Each rule owns exactly one responsibility. `comment-checker` = code quality. `discipline-loop` = review workflow. `todo-enforcer` = task completion. `self-improving-agent` = learning from experience.

## Uninstall

```bash
# Rules
rm ~/.cursor/rules/comment-checker.md
rm ~/.cursor/rules/discipline-loop.md
rm ~/.cursor/rules/todo-enforcer.md
rm ~/.cursor/rules/self-improving-agent.md

# Skills
rm -rf ~/.cursor/skills/discipline-loop
rm -rf ~/.cursor/skills/init-deep

# MCP (manually remove "context7" and "grep" from ~/.cursor/mcp.json)
```

## Origin

Built during a deep-dive into what makes [oh-my-opencode](https://github.com/code-yeongyu/oh-my-opencode) effective, then adapted for Cursor's constraints:
- No process-level agent lifecycle → use Rules + TodoWrite as enforcement
- No hash-anchored edits → can't replicate (Cursor limitation)
- No model routing → Cursor subagent only supports fast/default
- No infinite self-loop → circuit breaker at 3 rounds

What *can* be replicated: the discipline of review-before-ship, the refusal to stop halfway, and the ban on AI slop.

## License

This project's own work uses [MITNC-1.0](LICENSE). Previously distributed MIT copies remain under their original license. Third-party works retain their own licenses.
