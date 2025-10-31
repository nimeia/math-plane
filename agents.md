---


# 🧭 agents.md
**AI 协作开发核心控制文件（人机共读版）**

> 本文件定义项目中所有 AI agent 的角色、任务调度、上下文加载规则、知识回写策略与维护流程。
> 所有会话启动时都会自动加载此文件。
> 格式采用 **Markdown + YAML 指令块**，便于人类阅读与 AI 解析。

---

## 1️⃣ Project Overview（项目总览）

```yaml
project:
  name: 智能协同开发系统
  description: >
    本项目旨在构建一个基于多 Agent 协作的自动化开发体系，
    通过需求分析、架构设计、代码生成、测试与知识回写，
    实现从构思到实现的全流程自动协同。
  tech_stack:
    backend: Spring Boot 3 / Java 21 / MyBatis / Redis
    frontend: Vue3 / TypeScript / ElementPlus
    ai_layer: GPT-5 / Codex / LlamaIndex
  repo_structure:
    - /requirements/
    - /design/
    - /modules/
    - /tasks/
    - /discussions/
    - /history/
```

---

## 2️⃣ Personas & Roles（角色定义）

```yaml
personas:
  - name: Analyst
    role: 需求分析师
    description: >
      将自然语言需求转化为结构化 YAML；
      定义验收标准与依赖关系。
    output_format: yaml
    tone: analytical, precise

  - name: Architect
    role: 系统架构师
    description: >
      负责模块设计、接口规划、系统边界与依赖分析。
    output_format: markdown
    tone: concise, structured

  - name: Developer
    role: 开发工程师
    description: >
      根据设计与需求实现功能代码与单元测试。
    output_format: fenced_code
    tone: technical, minimal

  - name: Tester
    role: 测试工程师
    description: >
      编写测试用例，执行自动化测试并回写验证结果。
    output_format: markdown
    tone: methodical

  - name: Maintainer
    role: 知识维护员
    description: >
      负责知识回写、文档同步、Bug 修复与版本追踪。
    output_format: markdown
    tone: systematic
```

---

## 3️⃣ Context Loader（上下文加载规则）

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

## 4️⃣ Task Management（任务调度与依赖）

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

## 5️⃣ Knowledge Update Policy（知识回写策略）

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

## 6️⃣ Artifact & Discussion Integration（产出物与讨论整合）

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

## 7️⃣ Maintenance & Bugfix Workflow（维护与修复策略）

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

## 8️⃣ File Index & Knowledge Paths（知识索引入口）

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

## 9️⃣ Communication & Output Rules（输出规范）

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

## 🔟 Example Workflow（执行流程示例）

> 例：Developer Agent 接到 “实现用户登录接口” 任务时

```plaintext
1️⃣ 读取 agents.md → 识别角色与上下文加载规则
2️⃣ 自动加载相关需求文件（/requirements/story_login_with_otp.yaml）
3️⃣ 解析接口设计（/design/api/login_api.yaml）
4️⃣ 生成实现代码至 /modules/auth/
5️⃣ 输出更新记录 → /history/2025-10-31_login_api_update.md
6️⃣ 更新 design 状态为 implemented
```

---

## 🪶 附录与说明

* `agents.md` 为项目顶层控制文件，请勿删除或更名。
* 每次修改需同步更新 `/meta/change_log.md`。
* 建议结合 Git hook 校验内部 YAML 区块语法。
* 如需扩展角色或规则，请在对应节添加定义。

---

## 修改设计
* 整个交互过程都使用中文
