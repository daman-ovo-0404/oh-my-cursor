---
name: init-deep
description: "自动分析项目结构并在各层目录生成 AGENTS.md 上下文文件，让 Agent 自动理解项目。触发词：init-deep、初始化项目、生成 AGENTS.md、分析项目结构、deep init、项目上下文初始化。"
---

# Init Deep — 项目上下文自动初始化

灵感来源：oh-my-opencode 的 `/init-deep` 命令。

在项目各层目录生成层级化的 `AGENTS.md` 文件，让 Agent 自动读取相关上下文，无需手动维护。

## 何时使用

- 第一次在新项目中使用 Cursor Agent
- 接手一个不熟悉的代码库
- 项目结构发生重大变更后刷新上下文
- 用户说"init-deep"、"初始化项目"、"生成 AGENTS.md"

## 执行流程

### Phase 1：结构扫描

1. 用 Glob 扫描项目根目录，获取整体文件树（最多 3 层深度）
2. 识别以下关键信号：
   - 包管理文件：`package.json`、`pyproject.toml`、`Cargo.toml`、`go.mod`、`Gemfile` 等
   - 框架配置：`next.config.*`、`vite.config.*`、`tsconfig.json`、`tailwind.config.*` 等
   - 入口文件：`main.*`、`index.*`、`app.*`、`server.*`
   - CI/CD：`.github/workflows/`、`Dockerfile`、`docker-compose.*`
   - 已有的 `AGENTS.md`、`CLAUDE.md`、`CURSOR.md`（避免覆盖）
3. 读取 `package.json` / `pyproject.toml` 等获取依赖列表和脚本

### Phase 2：目录职责推断

对每个一级和关键二级目录，通过文件命名模式推断职责：

| 目录模式 | 推断职责 |
|---|---|
| `src/`、`lib/` | 核心源码 |
| `components/`、`ui/` | UI 组件 |
| `api/`、`routes/`、`controllers/` | API 层 |
| `hooks/`、`composables/` | 共享逻辑 |
| `utils/`、`helpers/`、`lib/` | 工具函数 |
| `types/`、`interfaces/` | 类型定义 |
| `services/`、`repositories/` | 业务/数据层 |
| `config/`、`constants/` | 配置 |
| `tests/`、`__tests__/`、`spec/` | 测试 |
| `scripts/`、`bin/` | 脚本工具 |
| `public/`、`static/`、`assets/` | 静态资源 |
| `docs/` | 文档 |

### Phase 3：生成 AGENTS.md

#### 3a. 根目录 AGENTS.md

在项目根目录生成（或更新）`AGENTS.md`，包含：

```markdown
# [项目名] — Agent 上下文

> 由 init-deep 自动生成于 YYYY-MM-DD，可手动编辑补充。

## 项目概述
[一句话描述：这是什么项目，用什么技术栈]

## 技术栈
- 语言：[从包管理文件推断]
- 框架：[从配置文件推断]
- 关键依赖：[列出 5-10 个最重要的依赖，不要全列]

## 目录结构
[树形结构，附简要说明]

## 开发命令
- 启动：[从 scripts 推断]
- 测试：[从 scripts 推断]
- 构建：[从 scripts 推断]

## 编码规范
[从 eslint/prettier/editorconfig 等推断，没有就写"未检测到，建议补充"]

## 禁止事项
- 不要修改自动生成的文件（如 lock 文件、.generated 目录）
- [根据项目类型补充]
```

#### 3b. 子目录 AGENTS.md

对每个有实质内容的一级子目录（`src/`、`packages/` 等），生成局部 `AGENTS.md`：

```markdown
# [目录名] — Agent 上下文

## 职责
[该目录做什么，1-2 句话]

## 关键文件
[列出 3-5 个最重要的文件及其作用]

## 命名规范
[从现有文件名推断：PascalCase 组件、camelCase 工具等]

## 依赖关系
[该目录依赖哪些其他目录，被谁依赖]

## 注意事项
[该目录特有的约束或陷阱]
```

### Phase 4：报告

生成完毕后，向用户报告：
1. 创建了哪些 `AGENTS.md` 文件（列表）
2. 检测到的技术栈摘要
3. 建议用户手动补充的部分（如有）

## 重要约束

- **不覆盖**：如果 `AGENTS.md` 已存在，读取现有内容，合并新信息，保留用户手写部分
- **不猜测**：无法确定的信息标注"[待补充]"，不要编造
- **精简**：每个 AGENTS.md 控制在 50 行以内，Agent 不需要小说，需要速查表
- **只生成一、二级**：不要递归到 `src/components/atoms/Button/` 这种层级
- **忽略**：`node_modules/`、`.git/`、`dist/`、`build/`、`__pycache__/`、`.next/` 等构建产物
