<#
.SYNOPSIS
  初始化 AI 协作项目目录结构并自动加入 Git 管理

.DESCRIPTION
  - 如果提供 -Path 参数，则在该路径下创建目录
  - 如果未提供参数，则在当前脚本所在目录创建
  - 自动生成标准 agents.md 项目结构
  - 自动为每个空目录添加 .keep 文件
  - 自动执行 git 初始化与首次提交（如未安装 git 则提示错误）

.EXAMPLE
  .\init-ai-project.ps1
  在当前目录创建项目并初始化 git

.EXAMPLE
  .\init-ai-project.ps1 -Path "D:\AI_Project"
  在指定目录创建项目并初始化 git
#>

param(
    [string]$Path
)

# ===========================
# 1. 确定项目根目录
# ===========================
if ([string]::IsNullOrEmpty($Path)) {
    $projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Definition
    Write-Host "未指定路径，使用当前目录: $projectRoot" -ForegroundColor Cyan
} else {
    $projectRoot = (Resolve-Path $Path).Path
    Write-Host "使用指定路径: $projectRoot" -ForegroundColor Cyan
}

# ===========================
# 2. 创建目录函数
# ===========================
function New-DirIfNotExist($path) {
    if (-not (Test-Path $path)) {
        New-Item -ItemType Directory -Path $path | Out-Null
        Write-Host "已创建目录: $path"
    } else {
        Write-Host "目录已存在: $path"
    }

    # 为目录添加 .keep 文件（保证 Git 可跟踪）
    $keepFile = Join-Path $path ".keep"
    if (-not (Test-Path $keepFile)) {
        New-Item -ItemType File -Path $keepFile | Out-Null
    }
}

# ===========================
# 3. 定义目录结构
# ===========================
$dirs = @(
    "$projectRoot",
    "$projectRoot\requirements",
    "$projectRoot\design",
    "$projectRoot\architecture",
    "$projectRoot\modules",
    "$projectRoot\tasks",
    "$projectRoot\discussions",
    "$projectRoot\experiments",
    "$projectRoot\tests",
    "$projectRoot\history",
    "$projectRoot\logs",
    "$projectRoot\meta"
)

foreach ($dir in $dirs) {
    New-DirIfNotExist $dir
}

# ===========================
# 4. 创建核心文件
# ===========================
$files = @(
    "$projectRoot\agents.md",
    "$projectRoot\tasks\task.yml",
    "$projectRoot\context-graph.json",
    "$projectRoot\meta\update_summary_template.md",
    "$projectRoot\meta\change_log.md",
    "$projectRoot\requirements\index.yaml",
    "$projectRoot\design\index.yaml",
    "$projectRoot\discussions\index.yaml",
    "$projectRoot\README.md"
)

foreach ($file in $files) {
    if (-not (Test-Path $file)) {
        New-Item -ItemType File -Path $file | Out-Null
        Write-Host "已创建文件: $file"
    }
}

# ===========================
# 5. 写入默认模板内容
# ===========================
@"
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
"@ | Set-Content "$projectRoot\meta\update_summary_template.md" -Encoding UTF8

@"
# AI 协作项目初始化完成

本目录结构遵循 agents.md 智能开发规范，
支持需求分析、设计、实现、测试与知识回写的全流程自动化。

> 目录结构:
> - requirements/     → 需求定义
> - design/           → 设计规范与接口定义
> - modules/          → 模块源码
> - tasks/            → 任务索引文件
> - discussions/      → 设计讨论记录
> - history/          → 知识回写与版本记录
> - meta/             → 模板与配置文件
"@ | Set-Content "$projectRoot\README.md" -Encoding UTF8

# ===========================
# 6. Git 初始化与提交
# ===========================
Write-Host ""
Write-Host "检查 Git 状态..." -ForegroundColor Cyan

try {
    git --version | Out-Null
} catch {
    Write-Host "未检测到 Git，请先安装 Git 后重新运行脚本。" -ForegroundColor Red
    exit 1
}

Set-Location $projectRoot

if (-not (Test-Path "$projectRoot\.git")) {
    Write-Host "初始化 Git 仓库..." -ForegroundColor Yellow
    git init | Out-Null
} else {
    Write-Host "已存在 Git 仓库，跳过初始化。" -ForegroundColor Green
}
try {
    git add . | Out-Null
    git commit -m "Initial project structure with agents.md framework" | Out-Null
    Write-Host "已自动将文件加入 Git 并提交。" -ForegroundColor Green
} catch {
    Write-Host "提交失败，请检查 Git 状态。" -ForegroundColor Red
}


# ===========================
# 7. 结果提示
# ===========================
Write-Host ""
Write-Host "项目初始化完成！" -ForegroundColor Green
Write-Host "路径: $projectRoot" -ForegroundColor Cyan
Write-Host "已创建所有目录与文件 (含 .keep) 并加入 Git 管理" -ForegroundColor Green
