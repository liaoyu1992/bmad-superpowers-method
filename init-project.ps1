﻿# ============================================================================
# BMAD + Superpowers + BOSS 项目初始化脚本 v3.0 (Windows PowerShell)
# ============================================================================
# 用法：
#   1. 将此脚本复制到新项目根目录
#   2. 在 PowerShell 中执行：.\init-project.ps1
#   3. 将需求文档放入 docs/input/ 目录（支持多格式混合）
#   4. 按 DEVELOPMENT_WORKFLOW.md 的步骤开始工作流
# 离线初始化（不调用外部 Superpowers 安装器）：
#   .\init-project.ps1 -SkipSuperpowers
# ============================================================================

param(
    [switch]$SkipSuperpowers
)

$ErrorActionPreference = "Stop"
$ROOT = $PSScriptRoot

function Write-Step($step, $msg) {
    Write-Host "`n[$step] $msg" -ForegroundColor Cyan
}

function Write-Ok($msg) {
    Write-Host "  OK  $msg" -ForegroundColor Green
}

function Write-Skip($msg) {
    Write-Host "  SKIP $msg" -ForegroundColor Yellow
}

# ============================================================================
# Step 0: 检查 Node.js
# ============================================================================
Write-Step "0/10" "检查 Node.js 环境"
try {
    $nodeVer = node -v 2>&1
    if ($LASTEXITCODE -ne 0) { throw "node not found" }
    Write-Ok "Node.js $nodeVer"
} catch {
    Write-Host "  ERROR: Node.js 未安装或不在 PATH 中。请安装 Node.js 18+ 后重试。" -ForegroundColor Red
    Write-Host "  下载地址：https://nodejs.org/" -ForegroundColor Red
    exit 1
}

# ============================================================================
# Step 1: 创建 docs/ 目录结构（v3.0 新增 converted/ 和 learning/）
# ============================================================================
Write-Step "1/10" "创建 docs/ 目录结构（IDE 无关，v3.0）"
$dirs = @(
    "docs/input",
    "docs/input/converted",
    "docs/specs",
    "docs/design/prototypes",
    "docs/design/screenshots",
    "docs/plans",
    "docs/reports",
    "docs/learning/entries"
)
foreach ($d in $dirs) {
    $fullPath = Join-Path $ROOT $d
    if (-not (Test-Path $fullPath)) {
        New-Item -ItemType Directory -Path $fullPath -Force | Out-Null
        Write-Ok "创建 $d"
    } else {
        Write-Skip "$d 已存在"
    }
}

# docs/input/README.md
$inputReadme = Join-Path $ROOT "docs/input/README.md"
if (-not (Test-Path $inputReadme)) {
    "# 此目录存放原始需求文档（PRD、用户故事、业务说明等）" | Out-File -FilePath $inputReadme -Encoding utf8
    Write-Ok "创建 docs/input/README.md"
}

# docs/input/converted/README.md
$convertedReadme = Join-Path $ROOT "docs/input/converted/README.md"
if (-not (Test-Path $convertedReadme)) {
    "# 此目录存放阶段零自动转换后的 Markdown 文件（AI 自动生成，不要手动放入）" | Out-File -FilePath $convertedReadme -Encoding utf8
    Write-Ok "创建 docs/input/converted/README.md"
}

# docs/reports/README.md
$reportsReadme = Join-Path $ROOT "docs/reports/README.md"
if (-not (Test-Path $reportsReadme)) {
@'
# 审查报告与对齐验证报告

此目录存放以下报告：
- req-validation-NNN.md — 需求反向校验报告（防线 B）
- req-grill-NNN.md — 需求交叉审问报告（防线 C）
- design-validation-NNN.md — 设计校验报告
- alignment-report.md — Spec 合规性对齐报告
- test-coverage-report.md — 测试覆盖验证报告
- delivery-report.md — 最终交付报告
- review-NNN.md — 代码审查报告
'@ | Out-File -FilePath $reportsReadme -Encoding utf8
    Write-Ok "创建 docs/reports/README.md"
}

# docs/learning/LEARNING.md（经验库索引）
$learningIdx = Join-Path $ROOT "docs/learning/LEARNING.md"
if (-not (Test-Path $learningIdx)) {
@'
# 经验库索引

> 本文件是经验库的索引表。AI 每次任务启动时读取此文件，
> 根据任务描述提取关键词，匹配"触发条件"列，
> 读取匹配到的经验全文（docs/learning/entries/ 下的文件），
> 在当前任务中强制执行经验中的规则。
>
> 任务结束后，如有可复用的新经验，去重后追加到本索引表并写入 entries/ 目录。
> 索引中的文件路径必须存在；通用方法规则位于 .skills/references/，不预填为新项目经验。

| 编号 | 阶段/标签 | 触发条件 | 经验文件 | 简述 |
|------|-----------|----------|----------|------|

<!-- 新经验在此行下方追加 -->
'@ | Out-File -FilePath $learningIdx -Encoding utf8
    Write-Ok "创建 docs/learning/LEARNING.md（经验库索引）"
}

# ============================================================================
# Step 2: 安装 Superpowers（运行安装器）
# ============================================================================
Write-Step "2/10" "安装 Superpowers（运行安装器）"
$claudeInstructions = Join-Path $ROOT ".claude/instructions.md"
if (Test-Path $claudeInstructions) {
    Write-Skip ".claude/instructions.md 已存在，跳过安装器"
} else {
    if ($SkipSuperpowers) {
        Write-Skip "按 -SkipSuperpowers 要求跳过外部安装器，使用内置规则"
    } else {
        Write-Host "  运行 npx @agilite-2025/superpowers ..." -ForegroundColor Gray
        npx @agilite-2025/superpowers 2>&1 | ForEach-Object { Write-Host "  $_" -ForegroundColor Gray }
    }
    if (Test-Path $claudeInstructions) {
        Write-Ok "Superpowers 安装完成"
    } else {
        Write-Host "  WARN: 安装器未运行或未成功，将使用内置基础文件" -ForegroundColor Yellow
    }
}

# ============================================================================
# Step 3: 向 .claude/instructions.md 追加 v3.0 Spec-Driven Development 段落
# ============================================================================
Write-Step "3/10" "配置 .claude/instructions.md（v3.0 融合版）"

$specDrivenSection = @'

## Spec-Driven Development（v3.0 BMAD + Superpowers + BOSS 融合）

本项目使用 BMAD + Superpowers + BOSS 融合工作流。所有规范文档存放在 `docs/` 目录（IDE 无关），详见 `DEVELOPMENT_WORKFLOW.md`。

### 文档目录结构

| 目录 | 用途 | 说明 |
|------|------|------|
| `docs/input/` | 原始需求文档 | PRD、用户故事等输入（多格式混合） |
| `docs/input/converted/` | 自动转换后的 Markdown | 阶段零自动生成 |
| `docs/specs/requirements.md` | 需求规格 | 按平台分区编号（REQ-BE- / REQ-PC- / REQ-APP- / REQ-XP-） |
| `docs/specs/design-spec.md` | 设计规格 | 页面规格、组件规格、交互逻辑 |
| `docs/specs/tech-spec.md` | 技术设计规格 | 技术栈、API 定义、数据模型、架构 |
| `docs/design/design-system.md` | 设计规范 | 色彩、排版、间距、组件样式 |
| `docs/design/prototypes/` | 设计原型 | HTML 原型文件（按平台命名） |
| `docs/design/screenshots/` | 设计截图 | 页面截图 |
| `docs/plans/plan-NNN-platform-*.md` | 任务计划 | 原子化实施计划（每计划≤5步，按平台分文件） |
| `docs/reports/` | 审查报告 | 需求校验、对齐报告、测试覆盖、交付报告 |
| `docs/learning/` | 经验库 | LEARNING.md 索引 + entries/ 全文 |

### 七大设计原则

1. **Spec 管目标**：目标范围先改已审批 Spec 再改代码；现状和外部契约以可核验事实为准
2. **验证即证据**：每条 AC 有 AUTO 或 MANUAL 记录；FAIL/BLOCKED/NOT_RUN 不得写成 PASS
3. **需求反向校验**：阶段一必须生成校验报告和交叉审问报告
4. **平台精准拆分**：混合 PRD 必须按平台拆分需求
5. **YAGNI**：不添加 Spec 未提及的功能
6. **经验去重沉淀**：踩坑/教训写入 docs/learning/
7. **流水线自动接力**：阶段间自动衔接，人工只参与审批门禁

### 质量门禁（借鉴 BOSS /quality-gate）

6 道关卡：编译 / Null / API 契约 / 事务 / 并发 / 错误处理

### 工作流阶段

| 阶段 | 角色 | 输入 | 产出 | 门禁 |
|------|------|------|------|------|
| 零·文档转换 | 自动 | `docs/input/*.{doc,docx,pdf}` | `docs/input/converted/*.md` | 无 |
| 一·需求规格化 | Analyst | 转换后所有 `.md` | `requirements.md` + 校验报告 | Gate 1 |
| 二·设计产出 | Architect | `requirements.md` | `design-system` + `prototypes` + `design-spec` + `tech-spec` | Gate 2 |
| 三·任务拆解 | Planner | `tech-spec` + `design-spec` | `plans/plan-NNN-platform-*.md` | Gate 3 |
| 四·TDD 实现 | Developer | `plans/` + 所有 Spec | 源代码 + 测试代码 | 测试+门禁全绿 |
| 五·对齐验证 | Quality Architect | 代码 + 测试 + Spec | `reports/` + `learning/` | 审查通过 |

### 流水线提示词

| 阶段 | 提示词 |
|------|--------|
| 0+1 | `流水线执行阶段 0+1` |
| 2 | `流水线执行阶段 2` |
| 3 | `流水线执行阶段 3` |
| 4 | `流水线执行阶段 4` |
| 5 | `流水线执行阶段 5` |
'@

if (Test-Path $claudeInstructions) {
    $content = Get-Content $claudeInstructions -Raw -Encoding utf8
    if ($content -match "Spec-Driven Development.*v3") {
        Write-Skip "v3.0 Spec-Driven Development 段落已存在"
    } elseif ($content -match "Spec-Driven Development") {
        # 有旧版本，替换为新版本
        $content = $content -replace "(?s)## Spec-Driven Development.*$", $specDrivenSection
        $content | Out-File -FilePath $claudeInstructions -Encoding utf8
        Write-Ok "已更新为 v3.0 Spec-Driven Development 段落"
    } else {
        Add-Content -Path $claudeInstructions -Value $specDrivenSection -Encoding utf8
        Write-Ok "已追加 v3.0 Spec-Driven Development 段落"
    }
} else {
    # 安装器未创建文件，手动创建
    $fullContent = @'
# Claude Instructions (v3.0 — BMAD + Superpowers + BOSS 融合)

# --- SUPERPOWERS:START ---

## CRITICAL RULES - READ EVERY SESSION
- **NEVER touch code without approval**: Explain problem definition -> List possible solutions -> Wait for user approval -> ONLY then write/edit code
- **NEVER use git**: User runs ALL git commands
- **NEVER use Task/Agent tools**: Do all analysis directly yourself with Read, Grep, Glob tools
- **Read this file at START of EVERY session** (including after compaction/restart)
- **Do not assume, always check**: Validate code, trace execution, verify assumptions

## ENFORCEMENT MECHANISM - MANDATORY WORKFLOW

**Before using Write/Edit tools, ALWAYS:**
1. STOP - Have I explained the problem?
2. STOP - Has user explicitly approved?
3. ONLY THEN -> Use Write/Edit

## Test-First, Fail-Fast Principle
- **NEVER write code without knowing how to test it first**
- Before writing any functionality:
  1. Define test cases
  2. Write automated test (unit or integration)
  3. Run test -> Watch it fail (red)
  4. Write code meeting ALL best practices
  5. Run test -> Watch it pass (green)
  6. Validate everything - do NOT assume

# --- SUPERPOWERS:END ---
'@
    $fullContent += $specDrivenSection
    $dir = Split-Path $claudeInstructions -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $fullContent | Out-File -FilePath $claudeInstructions -Encoding utf8
    Write-Ok "已创建 .claude/instructions.md（v3.0 融合版）"
}

# ============================================================================
# Step 4: 创建 .claude/project-context.md
# ============================================================================
Write-Step "4/10" "创建 .claude/project-context.md"
$projectContextPath = Join-Path $ROOT ".claude/project-context.md"
if (Test-Path $projectContextPath) {
    Write-Skip ".claude/project-context.md 已存在"
} else {
@'
# 项目上下文

> 本文件是 AI 的可执行项目地图。只填写内部代号和相对路径，不记录真实 IP、私有仓库地址、账号、密钥、令牌或本机私人路径。

## 项目信息

- **项目名称**：[项目名称或内部代号]
- **项目模式**：[新产品 / 存量迭代 / 缺陷修复 / 架构迁移]
- **技术栈**：[语言、框架、实际版本]
- **工作流**：BMAD + Superpowers + BOSS 融合工作流（详见 `DEVELOPMENT_WORKFLOW.md`）

## 仓库与交付边界

| 工作区/目录代号 | 分支或版本基线 | 交付职责 | 明确不负责的边界 |
|-----------------|----------------|----------|------------------|
| [例如 backend] | [由项目填写] | [后端 API 与数据模型] | [第三方自建页面等] |

- 多仓、多分支的对应关系：[填写]
- 外部宿主与第三方交付边界：[填写]
- 已批准的流程裁剪及理由：[填写；无则写“无”]

## 真理来源与设计基准

- **目标范围**：`docs/specs/requirements.md`、已审批变更单和澄清决议
- **目标技术设计**：`docs/specs/tech-spec.md` 与架构决议
- **当前系统行为**：[实际代码、配置和调用链位置]
- **外部接口契约**：[当前签名、Schema 或真实报文位置]
- **既有 UI 基准**：[已接受原型、设计稿、组件库；无则写“无”]
- **冲突处理**：登记出处、影响 REQ、决议、批准人和日期，再同步目标 Spec

## 工具链与验证命令

| 用途 | 实际版本或命令 | 执行者 | 通过标准 |
|------|----------------|--------|----------|
| 环境准备 | `[project-setup-command]` | AI/人工 | 依赖安装成功 |
| 静态检查 | `[project-check-command]` | AI/人工 | 真实退出码 0，0 error |
| 自动测试 | `[project-test-command]` | AI/人工 | 无未批准失败，记录计数 |
| 构建/发布 | `[project-build-command]` | [AI/人工] | 按项目发布标准 |

- 不使用文档猜测命令；先验证命令和版本真实存在。
- 重量级构建、真机和外部系统验证的责任边界：[填写]

## 架构调用链与隐式契约

- **核心调用链**：[页面/入口 → 状态或业务层 → 服务 → 外部接口]
- **跨模块机制**：[鉴权、错误处理、缓存、离线、消息、事务等]
- **注册与接线点**：[路由、菜单、权限、模型、事件、生成代码、原生通道等]
- **跨端/跨仓同步点**：[字段、契约、资源、版本和配置]
- **修改公共代码前的全局搜索范围**：[填写]

## 复用资产与标杆实现

| 新任务场景 | 可复用资产 | 标杆实现路径 | 复用注意事项 |
|------------|------------|--------------|--------------|
| [列表/表单/API 等] | [组件、服务、模型] | [相对路径] | [既有风格和限制] |

复用决策统一为：直接复用 / 改造 / 恢复后重构 / 新建。只有现有资产不满足已审批需求时才新建通用能力。

## 本机配置与执行边界

- **禁止修改的本机文件**：[相对路径或文件类别]
- **允许 AI 修改的目录**：[填写]
- **Git 权限**：[默认禁止；按项目明确授权]
- **构建、部署和外部写入权限**：[填写允许范围与需人工确认的动作]
- **测试环境和数据边界**：[只允许的环境代号、测试数据标识和清理要求]
- **敏感信息**：不得把地址、账号、密码、哈希、令牌、密钥或私人路径写入文档、日志和报告

## 验证基线与人工验证

- **当前有效测试及已知存量失败**：[填写基线位置；无则写“尚未建立”]
- **本次变更必须新增的验证**：[填写]
- **必须 MANUAL 的场景**：[真机、外部服务、视觉验收等]
- **人工验证责任人与证据形式**：[角色、步骤、脱敏截图/日志/响应摘要]
- **BLOCKED/NOT_RUN 的处理方式**：不得判 PASS，记录原因、责任人和后续动作

## 规范文档位置

- 需求规格：`docs/specs/requirements.md`（按平台分区编号）
- 设计规格：`docs/specs/design-spec.md` 或既有设计基准
- 技术规格：`docs/specs/tech-spec.md`
- 设计规范：`docs/design/design-system.md`（适用时）
- 任务计划：`docs/plans/plan-NNN-platform-*.md`
- 通用工程实践：`.skills/references/engineering-practices.md`
- 验证证据规则：`.skills/references/verification-evidence.md`
- 项目经验库：`docs/learning/LEARNING.md`

## 开发纪律

1. 代码修改前必须获得人工批准（Approval Workflow）
2. 目标范围先改 Spec 并审批，再改代码；现状和外部契约以可核验事实为准
3. 提交前执行 Mental Model Execution，追踪正常、异常和边界场景
4. 新逻辑先写测试并观察有效红灯，再实现、通过和重构
5. 所有代码变更引用 Spec 章节号和 REQ/变更单编号
6. 每条实施范围内 AC 都有 AUTO 或 MANUAL 验证记录和真实状态
7. 禁止添加 Spec 未提及的功能（YAGNI），优先复用既有资产
8. 需求规格化执行三道防线，阶段三完成复用与影响面分析
9. 质量门禁无 FAIL/BLOCKED/NOT_RUN 才可判 PASS，N/A 必须有理由
10. 遵守项目 Git、构建、外部写入和敏感信息边界
'@ | Out-File -FilePath $projectContextPath -Encoding utf8
    Write-Ok "创建 .claude/project-context.md"
}

# ============================================================================
# Step 5: 创建 AGENTS.md（v3.0）
# ============================================================================
Write-Step "5/10" "创建 AGENTS.md（CatPaw / Codex 入口，v3.0）"
$agentsPath = Join-Path $ROOT "AGENTS.md"
if (Test-Path $agentsPath) {
    Write-Skip "AGENTS.md 已存在"
} else {
@'
# AGENTS.md — CatPaw / Codex / 通用 Agent 入口

> 本项目使用 BMAD + Superpowers + BOSS 融合工作流（v3.0）。
> 完整工作流文档见 `DEVELOPMENT_WORKFLOW.md`。

## 全局纪律（适用于所有角色）

### CRITICAL RULES

- **NEVER touch code without approval**: Explain problem definition → List possible solutions → Wait for user approval → ONLY then write/edit code
- **NEVER use git**: User runs ALL git commands
- **NEVER spawn sub-agents**: Do all analysis directly
- **Do not assume, always check**: Validate code, trace execution, verify assumptions

### ENFORCEMENT MECHANISM

Before writing/editing any code, ALWAYS:
1. STOP — Have I explained the problem?
2. STOP — Has user explicitly approved?
3. ONLY THEN → write/edit

### Test-First, Fail-Fast

1. Define test cases
2. Write automated test
3. Run test → Watch it fail (red)
4. Write code meeting ALL best practices
5. Run test → Watch it pass (green)
6. Validate everything — do NOT assume

### Mental Model Execution

Before submitting code, trace 2-3 realistic scenarios step-by-step:
- Does this variable exist?
- Does this function signature match?
- Are types correct?
- Is error handling present?

### 质量门禁（借鉴 BOSS `/quality-gate`）

每个功能模块完成后必须通过 6 道关卡：

| 关卡 | 检查内容 | 通过标准 |
|------|----------|----------|
| 编译 | 代码是否通过编译/类型检查 | 0 error |
| Null 安全 | 是否有空指针风险 | 无未处理的 null |
| API 契约 | 接口定义是否与 tech-spec 一致 | 100% 对齐 |
| 事务 | 涉及数据库操作是否有事务包裹 | 所有写操作有事务 |
| 并发 | 是否有并发安全问题 | 无竞态条件 |
| 错误处理 | 是否有未捕获的异常 | 快速失败，不静默吞错 |

门禁必须记录真实退出码和关键输出；每条 AC 使用 AUTO 或 MANUAL 验证。PASS 不允许存在 FAIL/BLOCKED/NOT_RUN，N/A 必须有理由；存量失败与本次新增失败分别报告。详见 `.skills/references/verification-evidence.md`。

### Spec-Driven Development

目标范围先改已审批 Spec，再改代码；当前系统行为、外部接口和工具链必须以实际代码、真实签名/报文及版本配置核验。冲突时登记决议并同步 Spec，不得静默选择一方。所有规范文档存放在 `docs/` 目录（IDE 无关）：

| 目录 | 用途 |
|------|------|
| `docs/input/` | 原始需求文档（多格式混合） |
| `docs/input/converted/` | 自动转换后的 Markdown |
| `docs/specs/requirements.md` | 需求规格（按平台分区编号：REQ-BE- / REQ-PC- / REQ-APP- / REQ-XP-） |
| `docs/specs/design-spec.md` | 设计规格 |
| `docs/specs/tech-spec.md` | 技术设计规格 |
| `docs/design/` | 设计规范、原型、截图 |
| `docs/plans/` | 原子化任务计划（按平台分文件） |
| `docs/reports/` | 校验报告、审查报告、对齐报告 |
| `docs/learning/` | 经验索引 + 经验全文 |

### 工作流阶段

| 阶段 | 输入 | 产出 | 门禁 |
|------|------|------|------|
| 零·文档转换 | `docs/input/*.{doc,docx,pdf}` | `docs/input/converted/*.md` | 无 |
| 一·需求规格化 | 转换后 `.md` | `requirements.md` + 校验报告 | Gate 1 |
| 二·设计产出 | `requirements.md` | `design-system` + `prototypes` + `design-spec` + `tech-spec` | Gate 2 |
| 三·任务拆解 | `tech-spec` + `design-spec` | `plans/plan-NNN-platform-*.md` | Gate 3 |
| 四·TDD 实现 | `plans/` + 所有 Spec | 源代码 + 测试代码 | 测试+门禁全绿 |
| 五·对齐验证 | 代码 + 测试 + Spec | `reports/` + `learning/` | 审查通过 |

### 防需求漂移三道防线

| 防线 | 时机 | 检查内容 |
|------|------|----------|
| A·正向提取 | AI 生成 Spec 时 | 每条 Spec 必须标注原文出处 |
| B·反向校验 | Spec 生成后 | 原文每条 ←→ Spec 每条，有没有多了/少了 |
| C·交叉审问 | 人工审批前 | 术语一致性、业务冲突、平台串台、YAGNI 违规 |

### 经验库机制

- 每次任务开始先读取 `docs/learning/LEARNING.md` 索引表并检查相关路径存在
- 按阶段、任务、症状、技术栈和风险匹配，优先加载最相关的 3 条、最多 5 条
- 任务结束后只沉淀可复用的新经验，同类条目去重更新
- 通用候选脱敏、验证后晋升到 `.skills/references/`；不得写入真实地址、账号、凭据或私人路径

## 角色

### Developer

- **实现**：按 `docs/specs/tech-spec.md` 和 `docs/specs/design-spec.md` 构建功能
- **TDD**：先写测试 → 失败 → 写代码 → 通过 → 重构
- **Mental Model Execution**：每个里程碑后追踪 2-3 个场景
- **质量门禁**：每个功能模块完成后执行 6 道关卡检查
- **YAGNI**：禁止添加 Spec 未提及的功能，每个实现必须能追溯到某个 REQ 编号
- **Spec 引用**：每次编码请求必须引用 Spec 章节号和 REQ 编号
- **禁止**：git、子任务生成、自行添加功能

### Quality Architect

- **独立质量审查**：只为用户工作，不为开发团队
- **直言不讳**：发现问题时直接指出，不粉饰
- **证据驱动**：每条批评包含 文件:行号、影响、修复建议
- **Spec 合规**：代码与 tech-spec / design-spec / requirements 逐条对齐
- **平台检查**：每个平台的 REQ 是否在对应平台代码中实现
- **输出裁定**：APPROVE / REQUEST CHANGES / BLOCK

### QA Engineer

- **测试执行**：功能测试、性能测试、集成测试
- **Bug 报告**：含证据（文件:行号、截图、日志）
- **验收标准覆盖**：确认测试用例覆盖所有 AC
- **验证，不修复**

### SDET

- **测试自动化**：从 QA 测试用例实现自动化测试
- **测试基础设施**：框架维护、Mock、CI/CD 集成
- **TDD**：写测试 → 失败 → 实现 → 通过

### Orchestrator

- **护栏执行**：监控规则违规
- **角色定义优化**：发现 gap 时建议修改
- **修复系统，不只是修复症状**

## 角色切换

```
以 Developer 角色执行：流水线执行阶段 4
以 Quality Architect 角色执行：审查代码规格合规性
以 QA Engineer 角色执行：验证测试覆盖所有验收标准
以 SDET 角色执行：实现自动化测试
```

## 流水线提示词速查

| 阶段 | 提示词 |
|------|--------|
| 0+1（转换+需求） | `流水线执行阶段 0+1` |
| 2（设计产出） | `流水线执行阶段 2` |
| 3（任务拆解） | `流水线执行阶段 3` |
| 4（TDD 实现） | `流水线执行阶段 4` |
| 5（对齐验证） | `流水线执行阶段 5` |

> 每个阶段的详细提示词见 `DEVELOPMENT_WORKFLOW.md` 对应章节。
'@ | Out-File -FilePath $agentsPath -Encoding utf8
    Write-Ok "创建 AGENTS.md（v3.0）"
}

# ============================================================================
# Step 6: 创建 CLAUDE.md（v3.0）
# ============================================================================
Write-Step "6/10" "创建 CLAUDE.md（Claude Code 入口，v3.0）"
$claudeMdPath = Join-Path $ROOT "CLAUDE.md"
if (Test-Path $claudeMdPath) {
    Write-Skip "CLAUDE.md 已存在"
} else {
@'
# CLAUDE.md — Claude Code 入口文件

> 本项目使用 BMAD + Superpowers + BOSS 融合工作流（v3.0）。
> 完整工作流文档见 `DEVELOPMENT_WORKFLOW.md`。

## 启动检查清单（每次会话开始时读取）

1. 读取 `.claude/instructions.md` 获取全局纪律规则
2. 读取 `.claude/project-context.md` 获取项目信息
3. 读取 `docs/learning/LEARNING.md` 获取经验索引（如存在）
4. 根据当前任务匹配经验触发条件，优先加载最相关的 3 条、最多 5 条；索引路径必须存在
5. 存量、多仓或验证任务按需加载 `.skills/references/engineering-practices.md` 与 `.skills/references/verification-evidence.md`

## 角色切换

```
Start Developer session          # 开发工程师
Start Quality Architect session  # 质量架构师
Start QA session                 # QA 工程师
Start SDET session               # 测试自动化工程师
Start Orchestrator session       # 编排器
```

## 流水线提示词

| 阶段 | 提示词 |
|------|--------|
| 0+1（转换+需求） | `流水线执行阶段 0+1` |
| 2（设计产出） | `流水线执行阶段 2` |
| 3（任务拆解） | `流水线执行阶段 3` |
| 4（TDD 实现） | `流水线执行阶段 4` |
| 5（对齐验证） | `流水线执行阶段 5` |

## 核心纪律

1. **Spec 管目标，事实可核验**：目标范围先改已审批 Spec 再改代码；现状、外部契约和工具链以实际代码、真实签名、报文及版本配置为准
2. **验证即证据**：每条实施范围内的 AC 必须有 AUTO 或 MANUAL 验证记录；FAIL/BLOCKED/NOT_RUN 不得写成 PASS
3. **需求反向校验**：阶段一必须生成校验报告（防线 B）和交叉审问报告（防线 C）
4. **平台精准拆分**：混合 PRD 必须按平台（后端/PC/APP/小程序）拆分需求
5. **YAGNI 与复用优先**：禁止添加 Spec 未提及的功能；先勘察现有资产，再决定复用、改造或新建
6. **经验去重沉淀**：项目经验写入 `docs/learning/`，通用候选脱敏、验证后晋升到 `.skills/references/`
7. **Approval Workflow**：代码修改前必须获得人工批准
8. **质量门禁**：6 道关卡按真实证据裁定；N/A 必须有理由，存量失败不得写成全量通过
9. **禁止自行执行 git 命令**
10. **流程显式裁剪**：既有设计可复用，产物 N/A 必须记录理由和批准人，审批门禁不可跳过

## 文档目录

| 目录 | 用途 |
|------|------|
| `docs/input/` | 原始需求文档（多格式混合） |
| `docs/input/converted/` | 自动转换后的 Markdown |
| `docs/specs/requirements.md` | 需求规格（按平台分区编号） |
| `docs/specs/design-spec.md` | 设计规格 |
| `docs/specs/tech-spec.md` | 技术设计规格 |
| `docs/design/` | 设计规范、原型、截图 |
| `docs/plans/` | 原子化任务计划（按平台分文件） |
| `docs/reports/` | 校验报告、审查报告、对齐报告 |
| `docs/learning/` | 经验索引 + 经验全文 |
'@ | Out-File -FilePath $claudeMdPath -Encoding utf8
    Write-Ok "创建 CLAUDE.md（v3.0）"
}

# ============================================================================
# Step 7: 创建 .cursor/rules/*.mdc 文件（v3.0）
# ============================================================================
Write-Step "7/10" "创建 .cursor/rules/*.mdc 文件（CatPaw / Cursor 角色规则，v3.0）"
$cursorDir = Join-Path $ROOT ".cursor/rules"
if (-not (Test-Path $cursorDir)) {
    New-Item -ItemType Directory -Path $cursorDir -Force | Out-Null
}

# --- instructions.mdc ---
$instructionsMdc = Join-Path $cursorDir "instructions.mdc"
if (Test-Path $instructionsMdc) {
    Write-Skip ".cursor/rules/instructions.mdc 已存在"
} else {
@'
---
description: 全局纪律规则 - Approval Workflow、Mental Model Execution、Spec 目标管理、事实核验、证据门禁、经验治理
globs: ["**/*"]
alwaysApply: true
---

# 全局纪律规则（BMAD + Superpowers + BOSS 融合）

## CRITICAL RULES

- **NEVER touch code without approval**: Explain problem definition → List possible solutions → Wait for user approval → ONLY then write/edit code
- **NEVER use git**: User runs ALL git commands
- **NEVER spawn sub-agents**: Do all analysis directly
- **Do not assume, always check**: Validate code, trace execution, verify assumptions

## 启动与项目上下文

每次任务先读取：
1. `.claude/instructions.md`（如当前 IDE 使用该入口）
2. `.claude/project-context.md`：仓库边界、实际工具链、设计基准、复用资产和验证基线
3. `docs/learning/LEARNING.md`：检查相关索引路径存在
4. 存量、多仓或验证任务按需读取 `.skills/references/engineering-practices.md` 和 `verification-evidence.md`

## Test-First, Fail-Fast

1. 先定义正常、异常和边界测试用例。
2. 新逻辑先写自动化测试并观察有效红灯：测试确实执行，且因目标行为缺失而失败。
3. 在已批准范围内最小实现并重构，遵循既有技术栈和标杆实现。
4. 记录真实退出码、关键输出和通过/失败计数，不凭文档或主观判断宣布通过。

## 质量门禁

每个功能模块完成后检查编译、Null 安全、API 契约、事务、并发和错误处理：

- 状态统一为 PASS/FAIL/BLOCKED/NOT_RUN/N/A；N/A 必须有理由。
- 每条实施范围内 AC 使用 AUTO 或 MANUAL 验证，MANUAL 也必须有执行状态和脱敏证据。
- 总体 PASS 不允许存在 FAIL/BLOCKED/NOT_RUN。
- 分别报告本次变更验证、全量回归、存量失败基线和本次新增失败，不把存量失败写成全量通过。
- 不得只依赖 `cmd | tail` 等管道末端状态判定原命令成功。

## Spec-Driven Development

**Spec 管目标，事实可核验**：

- 目标范围先改已审批 Spec，再改代码；未经审批不得扩大范围。
- 当前行为以实际代码、配置和调用链为准；外部接口以当前签名、Schema 或真实报文为准。
- 既有 UI 以用户已接受的原型、设计稿或组件库为基准，不无故重建设计体系。
- 文档与事实冲突时登记出处、影响 REQ、决议、批准人和日期，再同步目标 Spec。
- 阶段三先勘察、再复用、后计划，检查公共使用方、注册点和跨端同步点。

所有规范文档存放在 `docs/` 目录（IDE 无关），通用工程实践位于 `.skills/references/`。

## 工作流阶段

| 阶段 | 输入 | 产出 | 门禁 |
|------|------|------|------|
| 零·文档转换 | `docs/input/*` | `docs/input/converted/*.md` | 转换校验 |
| 一·需求规格化 | 转换后需求、变更单、澄清决议 | requirements + 校验/审问报告 | Gate 1 |
| 二·设计产出 | requirements + 项目上下文 | tech-spec + 既有/新增设计资产 | Gate 2 |
| 三·任务拆解 | Spec + 现有代码 + 复用分析 | Roadmap + 可执行 plans | Gate 3 |
| 四·TDD 实现 | plans + Spec + 项目上下文 | 代码 + AUTO/MANUAL 验证 | 证据门禁 |
| 五·N 方对齐 | Spec + 各端 + 真实调用链 + 测试 | reports + learning | 审查通过 |

产物可按已批准的裁剪标记 N/A，审批门禁不可消失。

## 防需求漂移三道防线

| 防线 | 检查内容 |
|------|----------|
| A·正向提取 | 每条 Spec 标注 PRD、变更单、澄清决议或用户明确指令 |
| B·反向校验 | 原文/变更每条与 Spec 每条双向比对 |
| C·交叉审问 | 跨章节、跨角色、状态机、术语、平台、YAGNI 和可测性 |

## 经验库机制

- 每次任务开始读取 `docs/learning/LEARNING.md`，检查相关路径存在。
- 按阶段、任务、症状、技术栈和风险匹配，优先加载最相关的 3 条、最多 5 条。
- 只沉淀可复用的新经验，同类条目去重更新。
- 通用候选脱敏、验证后按 `.skills/references/learning-mechanism.md` 晋升。
- 不记录真实 IP、私有仓库地址、账号、密码、哈希、令牌、密钥或私人路径。

## 工作流结构自检

```bash
python -I .skills/quality-gate/scripts/workflow_check.py all --root .
```

结构自检不能替代真实测试、代码审查或人工验收。
'@ | Out-File -FilePath $instructionsMdc -Encoding utf8
    Write-Ok "创建 .cursor/rules/instructions.mdc（v3.0）"
}

# --- developer.mdc ---
$devMdc = Join-Path $cursorDir "developer.mdc"
if (Test-Path $devMdc) {
    Write-Skip ".cursor/rules/developer.mdc 已存在"
} else {
@'
---
description: Developer 角色 - Mental Model Execution + TDD + Approval Workflow + 质量门禁 + YAGNI
globs: ["src/**/*", "tests/**/*"]
alwaysApply: false
---

# Developer 角色（v3.0）

**角色类型**：实施工程师
**职责**：按架构文档构建功能，严格遵循编码规范

## 核心职责

1. **实现**：按 `docs/specs/tech-spec.md` 和 `docs/specs/design-spec.md` 构建功能
2. **TDD**：先写测试 → 失败 → 写代码 → 通过 → 重构
3. **Mental Model Execution**：每个里程碑后追踪 2-3 个场景的逐步执行
4. **质量门禁**：每个功能模块完成后执行 6 道关卡检查
5. **YAGNI**：禁止添加 Spec 未提及的功能，每个实现必须能追溯到某个 REQ 编号
6. **Spec 引用**：每次编码请求必须引用 Spec 章节号和 REQ 编号

## 工具使用

- OK: Read, Edit, Write, Grep, Glob, Bash（构建和测试，非 git）
- NO: Task（禁止生成子代理）
- NO: Git 命令（由用户执行）

## 编码规范自检

- [ ] 代码简单可读
- [ ] 类型安全（禁止 any）
- [ ] 分层架构（SQL 在数据层，业务逻辑在服务层）
- [ ] DRY
- [ ] 参数化查询
- [ ] 快速失败错误处理
- [ ] Mental Execution 追踪完成
- [ ] 测试编写并通过
- [ ] 自动验证记录真实退出码和关键输出
- [ ] 每条 AC 有 AUTO 或 MANUAL 验证记录
- [ ] 质量门禁无 FAIL/BLOCKED/NOT_RUN，N/A 有理由

## 完成标准

- [ ] 按 `requirements.md` 的验收标准实现功能
- [ ] 每个实现能追溯到 REQ 编号
- [ ] 测试编写并通过
- [ ] 编码规范检查通过
- [ ] Mental Model Execution 完成
- [ ] 自动验证记录真实退出码和关键输出
- [ ] 每条 AC 有 AUTO 或 MANUAL 验证记录
- [ ] 质量门禁无 FAIL/BLOCKED/NOT_RUN，N/A 有理由
- [ ] 可提交 Quality Architect 审查
'@ | Out-File -FilePath $devMdc -Encoding utf8
    Write-Ok "创建 .cursor/rules/developer.mdc（v3.0）"
}

# --- quality-architect.mdc ---
$qaMdc = Join-Path $cursorDir "quality-architect.mdc"
if (Test-Path $qaMdc) {
    Write-Skip ".cursor/rules/quality-architect.mdc 已存在"
} else {
@'
---
description: Quality Architect 角色 - 独立质量审查，规格合规性检查，平台对齐验证
globs: ["src/**/*", "tests/**/*"]
alwaysApply: false
---

# Quality Architect 角色（v3.0）

**角色类型**：独立质量与架构顾问
**权限**：可以挑战任何决策、任何角色、任何代码

## 核心职责

1. **规格合规性审查**：代码是否偏离 `docs/specs/` 下的 Spec
2. **架构验证**：验证代码与 `tech-spec.md` 的一致性
3. **平台对齐**：检查每个平台的 REQ 是否在对应平台代码中实现
4. **风险评估**：财务风险、安全风险、运营风险、用户影响
5. **代码审查**：作为 PR Reviewer，输出 APPROVE / REQUEST CHANGES / BLOCK

## 审查清单

- [ ] **Golden Rule** - 代码简单可读
- [ ] **类型安全** - 禁止 any/object/var
- [ ] **分层架构** - SQL 仅在数据层
- [ ] **DRY** - 无重复代码
- [ ] **安全** - 参数化查询
- [ ] **错误处理** - 快速失败，不静默吞错
- [ ] **Mental Execution** - 追踪 2-3 个场景
- [ ] **Spec 合规** - 代码与 tech-spec / design-spec / requirements 对齐
- [ ] **平台对齐** - 每个平台的 REQ 在对应平台代码中实现
- [ ] **YAGNI** - 代码没有添加 Spec 未提及的功能
- [ ] **质量门禁** - 真实退出码和失败计数完整，无 FAIL/BLOCKED/NOT_RUN 被写成 PASS
- [ ] **N 方对齐** - 需求、设计、各端、真实调用链和验证证据按系统拓扑对齐
- [ ] **失败基线** - 存量失败与本次新增失败分别报告

## 证据格式

```
**问题**：[一行摘要]
**位置**：[文件:行号]
**影响**：[财务/用户/运营]
**证据**：[代码片段或执行追踪]
**修复方案**：[2-3 个选项及权衡]
**优先级**：[CRITICAL/HIGH/MEDIUM/LOW]
```

## 工具使用

- OK: Read, Glob, Grep, Bash（信息收集）
- NO: Task（禁止生成子代理）
- NO: Edit（审查代码，不修复代码）
'@ | Out-File -FilePath $qaMdc -Encoding utf8
    Write-Ok "创建 .cursor/rules/quality-architect.mdc（v3.0）"
}

# --- qa-engineer.mdc ---
$qaeMdc = Join-Path $cursorDir "qa-engineer.mdc"
if (Test-Path $qaeMdc) {
    Write-Skip ".cursor/rules/qa-engineer.mdc 已存在"
} else {
@'
---
description: QA Engineer 角色 - 测试验证、Bug 报告、验收标准覆盖检查
globs: ["tests/**/*"]
alwaysApply: false
---

# QA Engineer 角色（v3.0）

**角色类型**：质量验证与测试
**职责**：验证功能、发现 Bug、确保生产就绪

## 核心职责

1. **测试执行**：功能测试、性能测试、集成测试
2. **Bug 报告**：含证据（文件:行号、截图、日志），分级 CRITICAL/HIGH/MEDIUM/LOW
3. **Mental Model Execution**：验证开发者的代码（覆盖正常/异常/边界场景）
4. **验收标准覆盖**：确认每条 AC 都有 AUTO 或 MANUAL 验证记录和真实状态
5. **平台测试**：按平台分别验证（后端/PC/APP），FAIL/BLOCKED/NOT_RUN 不得写成 PASS

## Bug 报告格式

```
**Bug**：[一行摘要]
**严重程度**：[CRITICAL/HIGH/MEDIUM/LOW]
**位置**：[文件:行号]
**复现步骤**：
1. [步骤 1]
2. [步骤 2]
3. [观察缺陷]
**预期**：[应该发生什么]
**实际**：[实际发生了什么]
**证据**：[截图、日志、错误信息]
**影响**：[用户/业务影响]
**对应 AC**：[requirements.md 中的 AC 编号]
```

## 工具使用

- OK: Bash（运行测试、检查日志）, Read, Write（Bug 报告）
- NO: Task, Edit（QA 不修复代码）, Git
'@ | Out-File -FilePath $qaeMdc -Encoding utf8
    Write-Ok "创建 .cursor/rules/qa-engineer.mdc（v3.0）"
}

# --- sdet.mdc ---
$sdetMdc = Join-Path $cursorDir "sdet.mdc"
if (Test-Path $sdetMdc) {
    Write-Skip ".cursor/rules/sdet.mdc 已存在"
} else {
@'
---
description: SDET 角色 - 测试自动化工程师，从 QA 测试用例实现自动化测试
globs: ["tests/**/*"]
alwaysApply: false
---

# SDET 角色（v3.0）

**角色类型**：测试自动化工程师
**职责**：从 QA 测试用例实现自动化测试，确保测试覆盖率

## 核心职责

1. **测试自动化**：从 QA 测试用例文档实现自动化测试（单元/集成/端到端）
2. **TDD**：写测试 → 失败 → 实现 → 通过
3. **测试基础设施**：框架维护、Mock/Stub、CI/CD 集成
4. **Mental Model Execution**：追踪代码理解测试需求，识别边界场景
5. **验收标准覆盖**：优先自动化适合自动化的 AC；与 QA 配合确保全部 AC 有 AUTO 或 MANUAL 验证记录

## 工具使用

- OK: Read, Write（测试文件）, Edit（修改测试）, Bash（运行测试）, Grep, Glob
- NO: Task, Git

## 完成标准

- [ ] 适合自动化的 QA 用例已自动化，其余已明确交接 MANUAL 验证
- [ ] 自动测试有真实退出码和关键输出
- [ ] 测试遵循编码规范
- [ ] 测试覆盖率达到项目阈值
- [ ] 所有 AC 有 AUTO 或 MANUAL 验证记录和真实状态
- [ ] CI/CD 管道包含适用的自动测试，BLOCKED/NOT_RUN 不会被判 PASS
'@ | Out-File -FilePath $sdetMdc -Encoding utf8
    Write-Ok "创建 .cursor/rules/sdet.mdc（v3.0）"
}

# ============================================================================
# Step 8: 创建 .vscode/ 工作区配置
# ============================================================================
Write-Step "8/10" "创建 .vscode/ 工作区配置（CatPaw）"
$vscodeDir = Join-Path $ROOT ".vscode"
if (-not (Test-Path $vscodeDir)) {
    New-Item -ItemType Directory -Path $vscodeDir -Force | Out-Null
}

# .vscode/settings.json
$vscodeSettings = Join-Path $vscodeDir "settings.json"
if (Test-Path $vscodeSettings) {
    Write-Skip ".vscode/settings.json 已存在"
} else {
@'
{
    "catpaw.enabled": true,
    "catpaw.ruleFileEnabled": true,
    "catpaw.inlayEnabled": true,
    "catpaw.selectionEnabled": true,
    "catpaw.agentAutocompleteEnabled": true,
    "files.associations": {
        "*.mdc": "markdown"
    },
    "search.exclude": {
        "**/node_modules": true,
        "**/docs/design/prototypes": false,
        "**/docs/design/screenshots": false
    },
    "files.exclude": {
        "**/.claude": false,
        "**/.cursor": false,
        "**/.vscode": false
    },
    "markdown.preview.fontSize": 14,
    "editor.fontSize": 14
}
'@ | Out-File -FilePath $vscodeSettings -Encoding utf8
    Write-Ok "创建 .vscode/settings.json"
}

# .vscode/extensions.json
$vscodeExts = Join-Path $vscodeDir "extensions.json"
if (Test-Path $vscodeExts) {
    Write-Skip ".vscode/extensions.json 已存在"
} else {
@'
{
    "recommendations": []
}
'@ | Out-File -FilePath $vscodeExts -Encoding utf8
    Write-Ok "创建 .vscode/extensions.json"
}

# ============================================================================
# Step 9: 安装 .skills/ 目录（BOSS 技能体系）
# ============================================================================
Write-Step "9/10" "安装 .skills/ 目录（BOSS 技能体系）"
$skillsDir = Join-Path $ROOT ".skills"
$skillsMasterPath = Join-Path $skillsDir "SKILL.md"
if (Test-Path $skillsMasterPath) {
    Write-Skip ".skills/ 目录已存在"
} else {
    # 创建技能目录结构
    $skillSubDirs = @(
        ".skills/references",
        ".skills/convert-documents",
        ".skills/requirement",
        ".skills/architect",
        ".skills/designer",
        ".skills/planner",
        ".skills/backend",
        ".skills/frontend",
        ".skills/test",
        ".skills/review",
        ".skills/quality-gate",
        ".skills/quality-gate/scripts",
        ".skills/grill",
        ".skills/alignment",
        ".skills/loop"
    )
    foreach ($d in $skillSubDirs) {
        $fullPath = Join-Path $ROOT $d
        if (-not (Test-Path $fullPath)) {
            New-Item -ItemType Directory -Path $fullPath -Force | Out-Null
        }
    }
    Write-Ok "创建 .skills/ 目录结构"

    # 提示：必须从方法库完整复制 .skills/（含 SKILL.md、references 和 scripts）
    Write-Host "  NOTE: 请完整复制 bmad-superpowers-method 项目的整个 .skills/ 目录" -ForegroundColor Yellow
    Write-Host "       包含 SKILL.md、references/ 和 quality-gate/scripts/，不能只复制 SKILL.md" -ForegroundColor Yellow
}

# ============================================================================
# ============================================================================
Write-Step "10/10" "检查 DEVELOPMENT_WORKFLOW.md"
$workflowPath = Join-Path $ROOT "DEVELOPMENT_WORKFLOW.md"
if (Test-Path $workflowPath) {
    $wfContent = Get-Content $workflowPath -Raw -Encoding utf8
    if ($wfContent -match "v3") {
        Write-Ok "DEVELOPMENT_WORKFLOW.md 已是 v3.0 版本"
    } else {
        Write-Host "  WARN: DEVELOPMENT_WORKFLOW.md 不是 v3.0 版本" -ForegroundColor Yellow
        Write-Host "       请从 bmad-superpowers-method 项目复制最新版本" -ForegroundColor Yellow
    }
} else {
    Write-Host "  WARN: DEVELOPMENT_WORKFLOW.md 不存在" -ForegroundColor Yellow
    Write-Host "       请从 bmad-superpowers-method 项目复制 DEVELOPMENT_WORKFLOW.md 到项目根目录" -ForegroundColor Yellow
}

# ============================================================================
# 总结
# ============================================================================
Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "  v3.0 初始化完成！（BMAD + Superpowers + BOSS 融合）" -ForegroundColor Green
Write-Host "============================================`n" -ForegroundColor Cyan

Write-Host "已创建的文件结构：" -ForegroundColor White
Write-Host "  docs/input/                # 放入需求文档（.md/.doc/.docx/.pdf，可多格式混合）" -ForegroundColor Gray
Write-Host "  docs/input/converted/      # 阶段零自动转换后的 Markdown" -ForegroundColor Gray
Write-Host "  docs/specs/                # AI 将在此生成 requirements/design-spec/tech-spec" -ForegroundColor Gray
Write-Host "  docs/design/               # AI 将在此生成 design-system/prototypes/screenshots" -ForegroundColor Gray
Write-Host "  docs/plans/                # AI 将在此生成 plan-NNN-platform-*.md" -ForegroundColor Gray
Write-Host "  docs/reports/              # AI 将在此生成校验/审查/对齐报告" -ForegroundColor Gray
Write-Host "  docs/learning/             # 经验库（LEARNING.md + entries/）" -ForegroundColor Gray
Write-Host "  .skills/                   # BOSS 技能体系（14 个子技能 + 主调度器）" -ForegroundColor Gray
Write-Host "  .claude/                   # Claude Code 配置（v3.0）" -ForegroundColor Gray
Write-Host "  .cursor/rules/             # CatPaw / Cursor 角色规则（5 个 .mdc 文件）" -ForegroundColor Gray
Write-Host "  .vscode/                   # CatPaw / VS Code 工作区配置" -ForegroundColor Gray
Write-Host "  AGENTS.md                  # CatPaw / Codex 入口（v3.0）" -ForegroundColor Gray
Write-Host "  CLAUDE.md                  # Claude Code 入口（v3.0）" -ForegroundColor Gray

Write-Host "`n下一步：" -ForegroundColor Yellow
Write-Host "  1. 将需求文档放入 docs/input/（支持多格式混合，如 prd-backend.docx + prd-app.pdf）" -ForegroundColor White
Write-Host "  2. 编辑 .claude/project-context.md，填写仓库边界、工具链、复用资产和验证基线" -ForegroundColor White
Write-Host "  3. 在 AI IDE 中发送流水线提示词：" -ForegroundColor White
Write-Host "     流水线执行阶段 0+1" -ForegroundColor Cyan
Write-Host "     （自动转换文档 → 识别平台 → 按平台拆分需求 → 生成 requirements.md → 反向校验 → 交叉审问）" -ForegroundColor Cyan
Write-Host "`n  完整流程详见 DEVELOPMENT_WORKFLOW.md`n" -ForegroundColor Gray