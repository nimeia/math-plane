# 更新记录模板

**任务ID**: {{task.id}}
**任务类型**: {{task.type}}
**执行角色**: {{persona.name}}
**执行时间**: {{timestamp}}
**关联文件**:
{% for f in task.produces %}- {{ f }}{% endfor %}

## 摘要
{{summary}}

## 修改详情
{{changes}}

## 依赖与影响
{% for dep in task.depends_on %}- 影响: {{ dep }}{% endfor %}
