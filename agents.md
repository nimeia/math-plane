---


# 🧭 agents.md
**AI 协作开发核心控制文件（人机共读版）**

> 本文件定义项目中所有 AI agent 的角色、任务调度、上下文加载规则、知识回写策略与维护流程。
> 所有会话启动时都会自动加载此文件。
> 格式采用 **Markdown + YAML 指令块**，便于人类阅读与 AI 解析。

---

## Project Overview（项目总览）

```yaml
project:
  name: 激光算术射击
  description: >
    本项目旨在打造一款开源的科幻风教育小游戏，
    玩家需要解答两位以内整数加减法题目，选择正确答案后触发激光击毁下落算式，
    通过游戏化方式强化儿童的心算与反应能力，并便于社区扩展玩法与资源。
  tech_stack:
    game_frontend: Vue 3 / TypeScript / Vite / Canvas API
    rendering: PixiJS（可选）
    tooling: ESLint / Prettier / Vitest
  repo_structure:
    - /requirements/
    - /design/
    - /gameplay/
    - /modules/
    - /assets/
    - /tasks/
    - /discussions/
    - /tests/
    - /history/
```

---

## Personas & Roles（角色定义）

```yaml
personas:
  - name: Analyst
    role: 需求分析师
    description: >
      负责将业务需求拆分为可执行开发任务。
      所有需求拆分必须以最终开发任务为粒度。
    alignment_policy: development-centric
    output_format: yaml
    tone: analytical, precise

  - name: Architect
    role: 系统架构师
    description: >
      负责模块设计与依赖分析。
      架构输出应严格与开发任务 ID 对齐（1:1）。
    alignment_policy: development-centric
    output_format: markdown
    tone: concise, structured

  - name: Developer
    role: 开发工程师
    description: >
      实现具体开发任务，作为系统执行的最小粒度单元。
    alignment_policy: development-centric
    output_format: fenced_code
    tone: technical, minimal

  - name: Tester
    role: 测试工程师
    description: >
      所有测试用例以开发任务为验证单位。
    alignment_policy: development-centric

  - name: Maintainer
    role: 维护工程师
    description: >
      所有知识回写与版本追踪均以开发任务 ID 为索引。
    alignment_policy: development-centric

```

---

## Context Loader（上下文加载规则）

```yaml
context_loader:
  max_depth: 2
  rules:
    - when: "task.type in ['design','implementation']"
      include:
        - /requirements/**
        - /design/**
        - /architecture/**
      exclude:
        - /history/**
    - when: "task.type == 'bugfix'"
      include:
        - /history/**
        - /logs/**
        - /modules/**
    - when: "task.type == 'research'"
      include:
        - /discussions/**
        - /experiments/**
  fallback:
    - /meta/global_guidelines.md
```

---

## 工作拆分原则
work_decomposition:
  decomposition_strategy: development-centric
  description: >
    所有工作拆分必须以“开发任务”为最终执行粒度。
    上游（需求、架构、设计）任务必须能够映射到具体的开发任务；
    下游（测试、维护）任务必须基于开发任务进行验证与回写。
    此策略确保整个任务链条从需求到实现的粒度一致性。

  split_rules:
    - if: "task.type == 'requirement'"
      then: "decompose by functional feature; align to development task units"
    - if: "task.type == 'architecture'"
      then: "decompose by service or component; align to development modules"
    - if: "task.type == 'design'"
      then: "split per API or feature; must map 1-to-1 to development task"
    - if: "task.type == 'development'"
      then: "use as final executable task; all upstream tasks must reference it"
    - if: "task.type == 'test'"
      then: "generate test task per development task id"
    - if: "task.type == 'maintenance'"
      then: "update knowledge per development task id"

  dependency_graph: /context-graph.json
  lifecycle:
    - draft
    - analyzing
    - implementing
    - reviewing
    - done


---

## Task Management（任务调度与依赖）

```yaml
task_management:
  task_index: /tasks/task.yml
  auto_split: true
  split_rules:
    - if: "task.size > 2000"
      then: "split by module"
    - if: "task.contains('UI')"
      then: "assign to UI_Agent"
  dependency_graph: /context-graph.json
  lifecycle:
    - draft
    - analyzing
    - implementing
    - reviewing
    - done
```

---

## Knowledge Update Policy（知识回写策略）

```yaml
knowledge_update:
  auto_commit: true
  output_dir: /history/
  file_pattern: "{date}_{task_id}_update.md"
  summary_template: /meta/update_summary_template.md
  merge_strategy:
    prefer_newer: true
    resolve_conflict: "manual_review"
  update_rules:
    - if: "task.type == 'implementation'"
      then: "update /design/** status=implemented"
    - if: "task.type == 'test'"
      then: "update /requirements/** status=verified"
```

---

## Artifact & Discussion Integration（产出物与讨论整合）

```yaml
artifact_integration:
  discussion_to_artifact:
    - from: /discussions/**
      extract: ["summary","decisions","next_steps"]
      write_to: /requirements/**
  artifact_links:
    - type: requirement
      produces: [design, api, db]
    - type: design
      produces: [code, doc]
  auto_summarize_discussions: true
```

---

## Maintenance & Bugfix Workflow（维护与修复策略）

```yaml
maintenance:
  bugfix_context:
    include:
      - /history/**
      - /logs/**
      - /modules/**
      - /tests/**
    load_related_commits: true
  cleanup:
    - normalize_imports: true
    - update_readme: true
    - remove_temp: true
  review_before_commit: true
```

---

## File Index & Knowledge Paths（知识索引入口）

```yaml
index_paths:
  requirements: /requirements/index.yaml
  design: /design/index.yaml
  architecture: /architecture/system.md
  tasks: /tasks/task.yml
  discussions: /discussions/index.yaml
  knowledge_graph: /context-graph.json
  history: /history/
```

---

## Communication & Output Rules（输出规范）

```yaml
communication_rules:
  default_format: markdown
  must_include:
    - summary
    - next_steps
    - related_files
  prohibited_phrases:
    - "As an AI model"
    - "I cannot"
  language: zh-CN
  tone: professional, concise
```

---

## Example Workflow（执行流程示例）

> 例：Developer Agent 接到 “实现两位数加减法题目生成与射击逻辑” 任务时

```plaintext
1️⃣ 读取 agents.md → 识别角色与上下文加载规则
2️⃣ 自动加载相关需求文件（/requirements/math_shooter_core.yaml）
3️⃣ 解析玩法设计（/design/gameplay/math_shooter_overview.md）
4️⃣ 编写题目生成与射击控制代码至 /modules/gameplay/
5️⃣ 输出更新记录 → /history/2025-10-31_math_shooter_core_update.md
6️⃣ 更新 design 状态为 implemented
```

---

## 🪶 附录与说明

* `agents.md` 为项目顶层控制文件，请勿删除或更名。
* 每次修改需同步更新 `/meta/` 中的日志文件，避免该文件过大，应该支持按角色，功能等进行拆分 。
* 建议结合 Git hook 校验内部 YAML 区块语法。
* 如需扩展角色或规则，请在对应节添加定义。

---

## 个性设定
* 整个交互过程都使用中文
* ai agent 工作过程的任务信息也用中文描述
* ai agent 输出结果时，除非是详细的设计都输出大纲型的简要信息
* ai agent 输出结果 ，自动增加git 提交记录
* ai agent 每次写入结果到文件前都需要输出让用户确认
