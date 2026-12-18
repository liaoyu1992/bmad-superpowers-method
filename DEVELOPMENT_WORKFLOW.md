# 规范驱动开发工作流 v3（BMAD + Superpowers + BOSS 融合版）

> **适用场景**：已有需求文档（PRD / 用户故事 / 业务说明），需要系统化地产出设计、规范、需求和设计的 Spec，然后通过 TDD 实现功能，且最终代码必须与设计和需求 Spec 严格对齐。
>
> **核心理念**：Superpowers 的纪律性（Approval Workflow、TDD、Mental Model Execution）+ BMAD 的流程性（角色体系、Spec 驱动）+ BOSS 的工具化（自动转换、质量门禁、经验沉淀、流水线自动化）。

---

## 目录

- [0. 快速启动](#0-快速启动)
- [1. 核心理念与设计原则](#1-核心理念与设计原则)
- [2. 项目目录结构](#2-项目目录结构)
- [3. 前置条件与环境配置](#3-前置条件与环境配置)
- [4. 工作流总览](#4-工作流总览)
- [5. 阶段零：需求文档自动转换](#5-阶段零需求文档自动转换)
- [6. 阶段一：需求规格化（含多平台拆分 + 防漂移校验）](#6-阶段一需求规格化)
- [7. 阶段二：设计产出](#7-阶段二设计产出)
- [8. 阶段三：任务拆解](#8-阶段三任务拆解)
- [9. 阶段四：TDD 驱动实现](#9-阶段四tdd-驱动实现)
- [10. 阶段五：对齐验证与交付](#10-阶段五对齐验证与交付)
- [11. 流水线自动化运行机制](#11-流水线自动化运行机制)
- [12. 多 IDE 适配指南](#12-多-ide-适配指南)
- [13. 命令速查表](#13-命令速查表)
- [14. 技能体系](#14-技能体系)
- [15. 最佳实践](#15-最佳实践)
- [16. 故障排查](#16-故障排查)

---

## 0. 快速启动

### 0.1 一键初始化

```bash
# Windows (PowerShell)
.\init-project.ps1

# Mac / Linux
chmod +x init-project.sh && ./init-project.sh

# 离线模式：只使用内置规则，不调用外部 Superpowers 安装器
.\init-project.ps1 -SkipSuperpowers
./init-project.sh --skip-superpowers
```

脚本自动完成：创建 `docs/` 目录结构 → 生成 IDE 配置文件 → 创建经验库索引 → 检查工作流文档。

### 0.2 初始化后的下一步

1. 编辑 `.claude/project-context.md`，填写仓库与交付边界、实际工具链、复用资产、设计基准、执行权限和验证基线；不要写入真实环境地址、账号或凭据
2. 将需求文档放入 `docs/input/`（支持 `.md` / `.doc` / `.docx` / `.pdf` / `.txt`，**多个文档可混合放入**）
3. 在 AI IDE 中发送**阶段零+一联合提示词**（见 [§5](#5-阶段零需求文档自动转换) 和 [§6](#6-阶段一需求规格化)）：

```
流水线执行阶段 0+1：
1. 自动检测 docs/input/ 下所有需求文档，将 .doc/.docx/.pdf 转换为 .md
2. 读取转换后的所有需求文档
3. 识别需求涉及的平台（后端/PC客户端/APP/小程序等），按平台拆分需求
4. 生成需求规格写入 docs/specs/requirements.md
5. 生成需求反向校验报告写入 docs/reports/req-validation-NNN.md
```

4. 人工审批 Gate 1 后，发送 `流水线执行阶段 2` 即可自动接力设计产出阶段。

> **关键改进**：除了 3 个人工审批门禁（Gate 1/2/3），其余步骤均可流水化自动运行。详见 [§11](#11-流水线自动化运行机制)。

---

## 1. 核心理念与设计原则

### 1.1 三层融合体系

| 治理层 | 来源 | 真理来源 | 管什么 |
|--------|------|----------|--------|
| **BMAD Method** | 角色体系 + Spec 文档 | `docs/` 目录的 Markdown 文档 | 做什么（需求、设计、架构） |
| **Superpowers** | 纪律规则 | 测试用例 + IDE 角色配置 | 怎么做（TDD、审批、审查、Mental Model） |
| **BOSS 工具化** | 经验沉淀 + 质量门禁 + 自动流水线 | `docs/learning/` + 门禁检查 | 怎么做对（防漂移、防遗漏、自动校验） |

### 1.2 七大设计原则

| # | 原则 | 说明 | 解决的问题 |
|---|------|------|------------|
| 1 | **Spec 管目标，事实可核验** | 目标范围先改已审批 Spec 再改代码；现状、外部契约和工具链以代码、真实签名、报文及版本配置为准 | 目标漂移、过期文档误导 |
| 2 | **验证即证据** | 每条实施范围内的 AC 都有 AUTO 或 MANUAL 验证记录和真实状态，代码通过所有应执行验证 | 功能不完整、结果虚报 |
| 3 | **需求反向校验** | AI 理解完需求后，必须反向校验：原文每条需求是否都有对应 Spec 条目？Spec 是否有原文未提及的内容？ | ❌ 需求多了/少了 |
| 4 | **平台精准拆分** | 混合 PRD 必须按平台（后端/PC/APP/小程序）拆分需求，每个平台独立编号 | ❌ 不同平台需求串台 |
| 5 | **YAGNI 严格执行** | 禁止添加 Spec 未提及的功能，禁止"顺便"实现需求文档中没有的东西 | ❌ 需求被擅自发挥 |
| 6 | **经验去重沉淀** | 项目经验去重写回 `docs/learning/`，通用候选脱敏、验证后晋升；按需限量加载 | 知识不流失、规则不过载 |
| 7 | **流水线自动接力** | 阶段间自动衔接，人工只参与审批门禁，其余全自动 | 效率最大化 |

### 1.3 防需求漂移机制（核心创新）

> 这是对"需求不对齐，多了或者少了"问题的系统性解决方案。

```
原始需求文档 ──→ [AI 理解] ──→ 需求规格 Spec
       │                              │
       │         ←──[反向校验]───     │
       │                              │
       └──[逐条比对]──→ 校验报告
            原文每条 ←→ Spec 每条
            多了？少了？平台归属对吗？
```

**三道防线：**

| 防线 | 时机 | 检查内容 | 输出 |
|------|------|----------|------|
| **防线 A：正向提取** | AI 生成 Spec 时 | 每条 Spec 必须标注原文出处段落 | Spec 中每条 REQ 附 `> 来源：prd.md §3.2 原文第 3 段` |
| **防线 B：反向校验** | Spec 生成后立即 | 逐条扫描原文，检查是否有需求未被 Spec 覆盖 | `docs/reports/req-validation-001.md` |
| **防线 C：交叉审问** | 人工审批前 | 用原始需求"审问"Spec：领域模型是否冲突？术语是否一致？平台归属是否正确？ | `docs/reports/req-grill-001.md` |

### 1.4 真理来源分域与冲突处理

“文档即真理”用于约束**目标范围**，不能替代对现状和外部事实的核验。不同决策域使用不同权威来源：

| 决策域 | 权威来源 | 规则 |
|--------|----------|------|
| 目标范围与验收标准 | 已审批 requirements、变更单、澄清决议 | 未经审批不得扩大或缩小 |
| 目标技术设计 | 已审批 tech-spec、design-spec、架构决议 | 先改目标 Spec，再改实现 |
| 当前系统行为 | 实际代码、配置、数据库迁移和调用链 | 不用过期文档推断现状 |
| 外部接口契约 | 当前接口签名、Schema、真实报文和运行时结果 | 旧文档、旧客户端只作语义参考 |
| 既有 UI 基准 | 用户已接受的原型、设计稿和组件库 | 不无故重建设计体系 |
| 工具链与验证命令 | 实际版本配置、锁文件和可执行命令 | 执行前先验证真实存在 |

发生冲突时，必须登记冲突内容、出处、影响 REQ、决议、批准人和日期，再同步目标 Spec。不得静默选择方便的一方，也不得伪造 REQ 为纯技术约束提供来源。

### 1.5 项目模式与流程裁剪

开始阶段二前，在 `.claude/project-context.md` 声明项目模式、仓库边界、设计基准、验证基线和执行权限：

| 场景 | 推荐策略 |
|------|----------|
| 新产品、无既有设计 | 完整执行设计规范、原型和技术设计 |
| 已有接受的原型或组件库 | 复用既有基准，仅补缺失页面和交互 |
| 纯后端、既有页面接线 | 视觉设计可 N/A，技术设计仍必须完成 |
| 小缺陷修复 | 使用轻量变更单，保留问题单到测试的追踪 |
| 存量迁移或大型改造 | 先勘察现状、兼容性、复用资产和回归基线 |

**产物可以 N/A，门禁不能消失。** 每次跳过必须记录理由、影响范围和批准人。通用实践详见 `.skills/references/engineering-practices.md`，验证裁定详见 `.skills/references/verification-evidence.md`，业务主键、缓存、幂等和降级设计详见 `.skills/references/domain-and-state-invariants.md`。已有项目升级按 `UPGRADE.md` 非破坏执行。所有通用文档和报告只使用内部代号与相对路径，不记录真实环境地址、私有仓库地址、账号或凭据。

---

## 2. 项目目录结构

```
project-root/
│
├── docs/                              # ★ 所有规范文档（IDE 无关，项目级）
│   ├── input/                         # 原始需求文档（PRD、用户故事等）
│   │   ├── prd-backend.docx           #   后端需求（Word）
│   │   ├── prd-app.pdf                #   APP 需求（PDF）
│   │   ├── prd-pc.md                  #   PC 客户端需求（Markdown）
│   │   └── converted/                 #   自动转换后的 Markdown（不手动放）
│   │       ├── prd-backend.md
│   │       ├── prd-app.md
│   │       └── prd-pc.md
│   │
│   ├── specs/                         # 规格文档（"绝对真理"层）
│   │   ├── requirements.md            # 需求规格（按平台分区编号）
│   │   ├── design-spec.md             # 设计规格
│   │   └── tech-spec.md              # 技术设计规格
│   │
│   ├── design/                        # 设计产出物
│   │   ├── design-system.md           # 设计规范
│   │   ├── prototypes/                # HTML 原型
│   │   │   └── *.html
│   │   └── screenshots/              # 设计截图
│   │       └── *.png
│   │
│   ├── plans/                         # 原子化任务计划（按平台分文件）
│   │   ├── plan-001-backend-xxx.md
│   │   ├── plan-002-pc-xxx.md
│   │   ├── plan-003-app-xxx.md
│   │   └── ...
│   │
│   ├── reports/                       # 审查报告与对齐验证报告
│   │   ├── req-validation-001.md      #   需求反向校验报告
│   │   ├── req-grill-001.md           #   需求交叉审问报告
│   │   ├── alignment-report.md        #   Spec 对齐报告
│   │   ├── test-coverage-report.md    #   测试覆盖报告
│   │   └── delivery-report.md         #   交付报告
│   │
│   └── learning/                      # ★ 经验库（BOSS 式知识沉淀）
│       ├── LEARNING.md                #   经验索引表（触发条件 + 文件路径）
│       └── entries/                  #   经验全文
│           ├── platform-split-traps.md
│           └── ...
│
├── .claude/                           # Claude Code 专用配置（可选）
│   ├── instructions.md                #   全局规则与纪律
│   ├── project-context.md             #   项目上下文
│   └── roles/                         #   角色定义文件
│
├── .cursor/rules/                     # Cursor / CatPaw 角色规则
├── CLAUDE.md                          # Claude Code 入口
├── AGENTS.md                          # Codex / CatPaw 入口
├── DEVELOPMENT_WORKFLOW.md            # 本文档
└── src/                               # 项目源代码
```

### 2.1 目录职责说明

| 目录 | 职责 | 谁写入 | IDE 依赖 |
|------|------|--------|----------|
| `docs/input/` | 存放原始需求文档（支持多格式多平台混合） | 人工 | 无 |
| `docs/input/converted/` | 自动转换后的 Markdown | AI 自动生成 | 无 |
| `docs/specs/` | 需求/设计/技术 Spec（真理层） | AI 生成 + 人工审批 | 无 |
| `docs/design/` | 设计规范、原型、截图 | AI 生成 + 人工审批 | 无 |
| `docs/plans/` | 原子化任务计划（按平台分文件） | AI 生成 + 人工确认 | 无 |
| `docs/reports/` | 校验报告、审查报告、对齐报告 | AI 自动生成 | 无 |
| `docs/learning/` | 经验索引 + 经验全文 | AI 自动沉淀 + 人工补充 | 无 |
| `.claude/` 等 | 角色定义、纪律规则 | 安装器或人工 | 绑定特定 IDE |

---

## 3. 前置条件与环境配置

### 3.1 通用前置条件

1. **Node.js 18+** 已安装（运行 `node -v` 确认）
2. **已有需求文档**（支持 `.md` / `.doc` / `.docx` / `.pdf` / `.txt` / `.ppt` / `.xlsx`，**可多文档多格式混合**）
3. **AI 编码 IDE** 已安装（CatPaw / Claude Code / Cursor / Codex / Windsurf / GitHub Copilot 等任选其一）
4. **（推荐）anydoc 已安装**（用于自动转换 Word/PDF/PPT/Excel 等 25+ 格式转 Markdown）
   ```bash
   npx skills add firecrawl/anydoc
   ```
5. **（可选）pandoc 已安装**（anydoc 不可用时的降级方案，下载地址：https://pandoc.org/installing.html）

### 3.2 安装 BMAD Method（可选，推荐）

```bash
# 克隆 BMAD Method 仓库到项目中
git clone https://github.com/bmad-code-org/BMAD-METHOD.git .bmad-temp
# 按照仓库中的安装说明，将 agents 目录复制到项目中
# BMAD 的 agent 文件通常位于：src/bmm/agents/ 或 _bmad/bmm/agents/ 或 .bmad/agents/
```

> BMAD 提供完整角色体系（Analyst / Architect / PM / Dev / QA），推荐安装。未安装时 Superpowers 以独立模式运行。

### 3.3 安装 Superpowers

```bash
npm install -g @agilite-2025/superpowers
npx @agilite-2025/superpowers   # 在项目根目录运行安装器
```

### 3.4 初始化项目文档结构

```bash
mkdir -p docs/input/converted docs/specs docs/design/prototypes docs/design/screenshots docs/plans docs/reports docs/learning/entries
```

---

## 4. 工作流总览

```mermaid
flowchart TD
    A["docs/input/<br/>多格式多平台需求文档"] --> B0

    subgraph B0["阶段零：自动转换"]
        B0a["检测所有文档格式"] --> B0b[".doc/.docx/.pdf → 自动转 .md"]
        B0b --> B0c["存入 docs/input/converted/"]
    end
    B0 --> B

    subgraph B["阶段一：需求规格化（含三道防线）"]
        B1["读取所有转换后文档"] --> B2["识别平台<br/>后端/PC/APP/小程序"]
        B2 --> B3["按平台拆分需求<br/>生成 requirements.md<br/>每条标注原文出处"]
        B3 --> B4["防线 B：反向校验<br/>原文每条 ←→ Spec 每条"]
        B4 --> B5["防线 C：交叉审问<br/>用原文挑战 Spec"]
    end
    B --> G1{"人工审批<br/>Gate 1<br/>看校验报告"}

    G1 -- "通过" --> C

    subgraph C["阶段二：设计产出"]
        C1["读取 requirements.md"] --> C2["生成 tech-spec.md"]
        C2 --> C3["生成 design-system.md"]
        C3 --> C4["生成 prototypes/ + screenshots/"]
        C4 --> C5["生成 design-spec.md"]
    end
    C --> G2{"人工审批<br/>Gate 2"}

    G2 -- "通过" --> D

    subgraph D["阶段三：任务拆解"]
        D1["读取 tech-spec + design-spec"] --> D2["按平台拆分计划<br/>plan-NNN-platform-*.md"]
    end
    D --> G3{"人工确认<br/>Gate 3"}

    G3 -- "确认" --> E

    subgraph E["阶段四：TDD 驱动实现"]
        E1["按 plan 执行"] --> E2["红：写测试"]
        E2 --> E3["绿：最小实现"]
        E3 --> E4["重构：优化代码"]
        E4 --> E5["Mental Model<br/>Execution 追踪"]
        E5 --> E6["质量门禁检查<br/>6 道关卡"]
    end
    E --> G4{"测试 + 门禁<br/>通过?"}

    G4 -- "否" --> E2
    G4 -- "是" --> F

    subgraph F["阶段五：对齐验证与交付"]
        F1["Spec 合规性检查"] --> F2["Quality Architect 审查"]
        F2 --> F3["回归测试"]
        F3 --> F4["对齐报告"]
        F4 --> F5["经验去重沉淀"]
    end
    F --> G5{"审查通过?"}

    G5 -- "拒绝" --> E2
    G5 -- "通过" --> DONE["✅ 交付完成"]
```

### 阶段总览表

| 阶段 | 名称 | 输入 | 产出 | 角色 | 门禁 | 自动化 |
|------|------|------|------|------|------|--------|
| 零 | 文档转换 | `docs/input/*.{doc,docx,pdf}` | `docs/input/converted/*.md` | 自动 | 无 | ✅ 全自动 |
| 一 | 需求规格化 | 转换后所有 `.md` | `requirements.md` + 校验报告 | Analyst | Gate 1 | ⚡ 除审批外自动 |
| 二 | 设计产出 | `requirements.md` | `design-system` + `prototypes` + `design-spec` + `tech-spec` | Architect | Gate 2 | ⚡ 除审批外自动 |
| 三 | 任务拆解 | `tech-spec` + `design-spec` | `plans/plan-NNN-platform-*.md` | Planner | Gate 3 | ⚡ 除审批外自动 |
| 四 | TDD 实现 | `plans/` + 所有 Spec | 源代码 + 测试代码 | Developer | 测试+门禁全绿 | ⚡ 循环自动 |
| 五 | 对齐验证 | 代码 + 测试 + Spec | `reports/` + `learning/` | Quality Architect | 审查通过 | ⚡ 除审批外自动 |

---

## 5. 阶段零：需求文档自动转换

### 5.1 目标

将 `docs/input/` 下的所有非 Markdown 需求文档自动转换为 Markdown，**无需人工干预**。

### 5.2 前置：安装 anydoc

```bash
# 安装 anydoc（优先推荐，支持 25+ 格式转 Markdown）
npx skills add firecrawl/anydoc
```

> anydoc 是基于 firecrawl 的文档转换 MCP 工具，支持 PDF/Word/PPT/Excel/HTML 等 25+ 格式转 Markdown，效果优于 pandoc 和 markitdown。

### 5.3 自动转换逻辑

```
扫描 docs/input/ 目录下所有文件：
  ├── .md 文件 → 直接使用，跳过转换
  ├── .doc / .docx 文件 → 优先使用 anydoc 转换，降级到 pandoc
  ├── .pdf 文件 → 优先使用 anydoc 转换，降级到 pymupdf / pandoc
  ├── .ppt / .pptx 文件 → 优先使用 anydoc 转换，降级到 markitdown
  ├── .xls / .xlsx 文件 → 优先使用 anydoc 转换，降级到 markitdown
  ├── .txt 文件 → 复制为 .md
  └── 其他格式 → 优先使用 anydoc，降级到 markitdown

工具优先级：anydoc（首选） → pandoc（降级1） → mammoth/markitdown/pymupdf（降级2） → AI 直接读取（兜底）

转换结果存入 docs/input/converted/ 目录
如果包含图片，提取到 docs/input/converted/media/
```

### 5.4 流水线提示词

```
流水线阶段 0：自动转换需求文档

请执行以下操作：
1. 扫描 docs/input/ 目录下所有文件（不含 converted/ 子目录）
2. 对每个非 .md 文件，自动转换为 Markdown：
   - 优先使用 anydoc（如已安装）转换所有格式
   - .doc/.docx → anydoc 或 pandoc 转换
   - .pdf → anydoc 或 pymupdf / pandoc 转换
   - .ppt/.pptx → anydoc 或 markitdown 转换
   - .xls/.xlsx → anydoc 或 markitdown 转换
   - .txt → 直接复制为 .md
3. 转换结果存入 docs/input/converted/ 目录，保持原文件名但扩展名改为 .md
4. 如文档包含图片，提取到 docs/input/converted/media/
5. 生成转换清单写入 docs/input/converted/CONVERSION_LOG.md，记录：
   - 原始文件名 → 转换后文件名
   - 格式 → 格式
   - 是否包含图片 → 图片数量
   - 使用的工具（anydoc / pandoc / markitdown / 其他）
   - 转换状态（成功/失败/跳过）
6. 如 anydoc 未安装，提示安装命令（npx skills add firecrawl/anydoc）但继续尝试 pandoc/markitdown

完成后自动进入阶段一。
```

### 5.5 转换后验证

转换完成后，自动检查：
- 转换后的 `.md` 文件是否非空
- 是否有图片丢失
- 中文是否乱码

如发现问题，记录到 `CONVERSION_LOG.md` 的警告部分，不阻断流程但提示人工检查。

---

## 6. 阶段一：需求规格化

### 6.1 目标

将转换后的需求文档转化为结构化的**需求规格说明书**，包含：
- 按平台（后端/PC客户端/APP/小程序等）精准拆分需求
- 用户故事、验收标准、边界场景
- 每条需求标注原文出处
- 通过三道防线校验，防止需求多了/少了

### 6.2 产出物

| 文件 | 说明 |
|------|------|
| `docs/specs/requirements.md` | 需求规格（按平台分区编号） |
| `docs/reports/req-validation-001.md` | 需求反向校验报告（防线 B） |
| `docs/reports/req-grill-001.md` | 需求交叉审问报告（防线 C） |

### 6.3 流水线提示词

```
流水线阶段 1：需求规格化（含三道防线）

你是需求分析师（Analyst）。请严格按以下步骤执行：

═══════════════════════════════════════
步骤 1：读取所有需求文档
═══════════════════════════════════════
读取 docs/input/converted/ 目录下所有 .md 文件。
记录每个文件的来源和平台属性。

═══════════════════════════════════════
步骤 2：识别平台并拆分需求
═══════════════════════════════════════
识别需求文档涉及的目标平台。常见平台包括：
- 后端（Backend）：API、服务端逻辑、数据库
- PC 客户端（PC）：桌面端页面、PC 专属功能
- APP（Mobile）：移动端页面、移动端专属功能
- 小程序（MiniProgram）：微信/支付宝小程序
- 其他平台

规则：
- 如果一个功能同时涉及多个平台，在每个平台分区都列出，但标注"跨平台共享需求"
- 后端 API 如果同时服务 PC 和 APP，在后端需求下列出，PC/APP 分区只列前端消费行为
- 不确定平台归属时，列入"待确认平台"分区，不要擅自归类

═══════════════════════════════════════
步骤 3：生成需求规格
═══════════════════════════════════════
写入 docs/specs/requirements.md，格式要求：

A. 平台分区编号：
   - 后端需求：REQ-BE-001, REQ-BE-002, ...
   - PC 需求：REQ-PC-001, REQ-PC-002, ...
   - APP 需求：REQ-APP-001, REQ-APP-002, ...
   - 跨平台共享：REQ-XP-001, ...

B. 每条需求的用户故事格式：
   作为[角色]，我想要[功能]，以便[价值]

C. 每条需求的验收标准（GWT 格式）：
   AC-BE-001-01：Given [前置] When [操作] Then [结果]

D. 覆盖正常流程、异常流程和边界场景

E. 【防线 A】每条 REQ 必须标注原文出处：
   > 来源：prd-backend.md §3.2 "用户管理" 第 2 段
   > 来源：prd-app.md §5.1 "登录功能"

F. 禁止使用"待定"、"TBD"等模糊表述
G. 如信息不足，在"待确认问题清单"中列出
H. 【YAGNI】禁止添加需求文档中未提及的任何功能

═══════════════════════════════════════
步骤 4：防线 B —— 反向校验
═══════════════════════════════════════
生成 docs/reports/req-validation-001.md，执行以下校验：

校验 1：需求遗漏检查
  - 逐条扫描每个原始需求文档的每个段落
  - 检查该段落的需求数是否在 requirements.md 中有对应条目
  - 输出格式：
    | 原文位置 | 原文摘要 | 对应 Spec 编号 | 状态 |
    | prd-backend.md §1.1 | "用户注册" | REQ-BE-001 | ✅ 已覆盖 |
    | prd-app.md §3.2 | "指纹登录" | — | ❌ 未覆盖 |

校验 2：需求多余检查
  - 逐条扫描 requirements.md 中的每个 REQ
  - 检查该 REQ 是否能在原始需求文档中找到依据
  - 输出格式：
    | Spec 编号 | Spec 摘要 | 原文依据 | 状态 |
    | REQ-BE-003 | "导出Excel" | prd-backend.md §4.1 | ✅ 有依据 |
    | REQ-PC-005 | "暗色模式" | — | ⚠️ 原文未提及，可能多余 |

校验 3：平台归属检查
  - 检查每条 REQ 的平台分类是否正确
  - 例如：API 定义应归后端，不应归 PC
  - 输出格式：
    | Spec 编号 | 当前平台 | 建议平台 | 理由 |

═══════════════════════════════════════
步骤 5：防线 C —— 交叉审问
═══════════════════════════════════════
生成 docs/reports/req-grill-001.md，用原始需求"审问"Spec：

审问维度：
1. 术语一致性：Spec 中的术语是否与原文一致？（如原文叫"工单"，Spec 不应写成"任务单"）
2. 业务规则冲突：Spec 中是否有两条需求互相矛盾？
3. 平台串台：APP 专属功能是否被误放到 PC 分区？
4. 范围溢出：Spec 是否添加了原文没有的功能？（YAGNI 违规）
5. 范围缺失：原文明确要求但 Spec 遗漏的功能？
6. 验收标准可测性：每条 AC 是否可以用测试用例验证？

每条审问结果格式：
  **问题**：[一行摘要]
  **原文依据**：[原文段落引用]
  **Spec 位置**：[requirements.md 中的 REQ 编号]
  **审问结论**：[通过 / 需修改]
  **修改建议**：[如需修改，具体建议]

═══════════════════════════════════════
步骤 6：加载经验库
═══════════════════════════════════════
读取 docs/learning/LEARNING.md 索引表。
如果存在与"需求分析"或"平台拆分"相关的经验条目，
读取全文并在生成 Spec 时遵循。
如有可复用的新经验，先与同类条目去重，再追加到 LEARNING.md 或更新既有 entries/；通用候选脱敏、验证后晋升。

完成后等待人工审批 Gate 1。
```

### 6.4 人工审批（Gate 1）

**审批时必须查看的文件：**

1. `docs/specs/requirements.md` — 需求规格本身
2. `docs/reports/req-validation-001.md` — **重点看**：有没有 ❌ 未覆盖、⚠️ 可能多余
3. `docs/reports/req-grill-001.md` — **重点看**：有没有"需修改"的审问结论

**审批检查清单：**

- [ ] 需求规格是否按平台正确拆分？
- [ ] 校验报告中有没有"未覆盖"的需求？（少了）
- [ ] 校验报告中有没有"可能多余"的需求？（多了）
- [ ] 交叉审问有没有发现术语不一致或平台串台？
- [ ] 待确认问题清单是否需要现在解决？

**门禁规则**：审批通过前，不得进入阶段二。如有修改，直接编辑 `requirements.md` 或要求 AI 修正后重新审批。

### 6.5 需求规格文档模板

```markdown
# 需求规格（Requirement Spec）

> 来源文档：docs/input/converted/prd-backend.md, prd-app.md, prd-pc.md
> 状态：[ ] 草稿 → [ ] 已审批 → [x] 已锁定
> 最后更新：YYYY-MM-DD
> 校验报告：docs/reports/req-validation-001.md
> 审问报告：docs/reports/req-grill-001.md

## 1. 概述
### 1.1 项目目标
### 1.2 范围与约束
### 1.3 平台清单
- 后端（Backend）
- PC 客户端（PC）
- 移动端 APP（APP）

## 2. 后端需求

### REQ-BE-001：[功能名称]
**用户故事**：作为[角色]，我想要[功能]，以便[价值]

**验收标准**：
- AC-BE-001-01：Given [前置] When [操作] Then [结果]
- AC-BE-001-02：Given [前置] When [操作] Then [结果]

**边界场景**：
- [边界场景 1]
- [边界场景 2]

> 来源：prd-backend.md §3.2 "用户管理" 第 2 段

### REQ-BE-002：[功能名称]
...

## 3. PC 客户端需求

### REQ-PC-001：[功能名称]
...

## 4. 移动端 APP 需求

### REQ-APP-001：[功能名称]
...

## 5. 跨平台共享需求

### REQ-XP-001：[功能名称]
> 同时影响 PC 和 APP 的需求

## 6. 非功能需求
### 6.1 性能要求
### 6.2 安全要求
### 6.3 兼容性要求

## 7. 待确认问题清单
- [ ] 问题 1：[描述]
- [ ] 问题 2：[描述]
```

---

## 7. 阶段二：设计产出

### 7.1 设计基准与流程裁剪

先读取 `.claude/project-context.md`，确认是否存在用户已接受的原型、设计稿或组件库：

- 有既有设计基准时，沿用其风格、布局、图标和交互，不重建 design-system；仅补缺失页面、状态和导航登记。
- 无新增视觉设计的纯后端或既有页面接线模块，可将 design-system/prototypes 标记 N/A，但必须记录理由和批准人。
- design-spec 允许直接引用既有设计基准，但仍需建立 REQ/AC 到页面、组件、交互和异常状态的映射。
- Gate 2 始终保留，审批时同时检查裁剪理由、技术设计和设计校验报告。

### 7.2 目标

基于需求规格，产出以下四类设计资产。

### 7.3 产出物

| 产出物 | 路径 | 说明 |
|--------|------|------|
| 技术 Spec | `docs/specs/tech-spec.md` | 技术栈、架构、API 定义、数据模型 |
| 设计规范 | `docs/design/design-system.md` | 色彩、字体、间距、组件规范 |
| 设计原型 | `docs/design/prototypes/*.html` | 页面布局原型（按平台区分） |
| 设计 Spec | `docs/specs/design-spec.md` | 页面规格、组件规格、交互逻辑 |

### 7.4 流水线提示词

```
流水线阶段 2：设计产出

请按以下顺序自动执行（阶段间无需人工确认）：

【步骤 0：确认设计基准与裁剪】
- 读取 .claude/project-context.md 中的项目模式和既有 UI 基准
- 已有用户接受的原型/设计稿/组件库时直接复用，仅补缺失页面、状态和导航登记
- 无新增视觉设计的模块将对应产物标记 N/A，记录理由、影响和批准人
- 产物可裁剪，Gate 2、技术设计、REQ/AC 映射和设计校验不可跳过

═══════════════════════════════════════
步骤 1：生成技术 Spec
═══════════════════════════════════════
读取 docs/specs/requirements.md，生成 docs/specs/tech-spec.md

要求：
- 技术栈选型与版本（明确指定版本号）
- 按平台划分技术方案（后端/PC/APP 可能技术栈不同）
- API 接口定义（请求/响应 JSON Schema），标注服务于哪些平台的 REQ
- 数据模型（表结构 / ER 关系 / TypeScript 类型定义）
- 模块划分与职责边界
- 非功能需求（性能指标、安全策略、可扩展性方案）
- 每个章节编号（如 §4.2.3），便于后续代码引用对齐
- 禁止"待定"、"后续实现"等模糊表述
- 每个技术决策必须能追溯到 requirements.md 中的某个 REQ

═══════════════════════════════════════
步骤 2：生成设计规范
═══════════════════════════════════════
读取 requirements.md + tech-spec.md，生成 docs/design/design-system.md

要求：
- 色彩系统（主色、辅助色、语义色，含 HEX/RGB 值）
- 排版系统（字体族、字号梯度、行高、字重）
- 间距系统（基准间距单位和梯度）
- 组件规范（按钮、输入框、卡片、导航等核心组件的状态与样式）
- 按平台区分设计规范（PC 和 APP 的规范可能不同）
- 响应式断点定义
- 暗色/亮色模式（如适用）

═══════════════════════════════════════
步骤 3：生成设计原型
═══════════════════════════════════════
基于 requirements.md + tech-spec.md + design-system.md，
为每个核心页面生成独立的 HTML 原型文件，放入 docs/design/prototypes/。

要求：
- 文件名格式：{平台}-{页面名}.html（如 pc-login.html, app-home.html）
- 内联 CSS（使用 design-system.md 中定义的样式变量）
- 展示完整的页面布局和组件排布
- 包含交互状态演示（hover、active、disabled 等）
- 使用真实数据的占位内容（非 lorem ipsum）
- 可直接在浏览器中打开预览
- 每个原型必须标注对应的 REQ 编号

═══════════════════════════════════════
步骤 4：生成设计 Spec
═══════════════════════════════════════
读取 requirements.md + tech-spec.md + design-system.md，
生成 docs/specs/design-spec.md

要求：
- 按平台分区（后端 API 规格 / PC 页面规格 / APP 页面规格）
- 页面规格：每个页面的布局结构、组件构成、数据展示规则
- 组件规格：每个组件的 Props、状态、事件、样式约束
- 交互逻辑：用户操作流程、状态流转图、异常处理展示规则
- 响应式适配：各断点下的布局变化
- 每个章节编号，便于后续代码引用对齐
- 【关键】与 requirements.md 中的验收标准逐条对应
- 每个 design-spec 条目标注对应的 REQ 编号

═══════════════════════════════════════
步骤 5：自动校验
═══════════════════════════════════════
生成 docs/reports/design-validation-001.md，检查：
1. requirements.md 中每个 REQ 是否在 tech-spec 和 design-spec 中都有对应设计？
2. tech-spec 中的 API 是否标注了服务的 REQ 编号？
3. design-spec 中的页面/组件是否标注了对应的 REQ 编号？
4. 原型文件是否覆盖了所有需要界面的平台页面？

完成后等待人工审批 Gate 2。
```

### 7.5 人工审批（Gate 2）

逐项审核：
- [ ] `.claude/project-context.md`：项目模式、既有设计基准和裁剪决议明确
- [ ] `docs/specs/tech-spec.md`：技术选型有事实依据、API 定义完整、无模糊表述
- [ ] `docs/design/design-system.md`：适用时规范完整；N/A 时有理由和批准记录
- [ ] `docs/design/prototypes/` 或既有原型：覆盖本次需要界面的页面与状态
- [ ] `docs/specs/design-spec.md`：与需求逐条对应，可直接引用已接受的既有设计基准
- [ ] `docs/reports/design-validation-001.md`：校验无遗漏，文档与代码/真实契约冲突已立案

---

## 8. 阶段三：任务拆解

本阶段遵循 **先勘察、再复用、后计划**。不得在未阅读现有代码和项目上下文的情况下，从空白假设生成实施计划。

### 8.1 流水线提示词

```
流水线阶段 3：任务拆解

读取以下文件：
1. .claude/project-context.md（仓库边界、工具链、隐式契约、复用资产、验证基线）
2. docs/specs/tech-spec.md
3. docs/specs/design-spec.md 或既有设计基准
4. docs/specs/requirements.md

【步骤 0：现状勘察与复用分析】
- 搜索同类页面、Service、Model、组件、测试和基础设施
- 每项资产标记：直接复用 / 改造 / 恢复后重构 / 新建
- 为相似任务指定标杆实现；修改公共代码前搜索全部使用方
- 生成 docs/reports/code-reuse-analysis.md
- 文档与代码、真实接口签名或工具链冲突时先立案，不按过期文档拆计划

【步骤 1：分层拆解】
大型模块先形成 Roadmap（模块边界、依赖、风险、顺序），再按平台 + 可独立验收的变更单元生成执行计划，写入 docs/plans/。

原子化原则：
- 每个执行计划必须能独立验证和交付；过大时按依赖与验收边界继续拆分
- 步骤数量和估时用于识别复杂度，不使用统一的"2～5 分钟"硬门禁
- 按实际依赖排序，不机械规定后端永远优先
- 严格遵循 YAGNI，只有现有资产不满足已审批需求时才新建通用能力
- 文件名格式：plan-NNN-{平台}-{功能名}.md（如 plan-001-backend-user-api.md）
- 每个步骤必须包含：
  ▸ 目标文件路径（精确到文件名）
  ▸ 要完成的具体代码描述（禁止 TBD/TODO/占位符）
  ▸ 验证命令或 MANUAL 检查步骤
  ▸ 引用的 Spec 章节和 REQ/AC 编号
- 计划之间标注依赖关系

【步骤 2：接线与影响面】
每个执行计划必须单独列出：
- 注册/路由/菜单/权限/生成代码
- 跨端或跨仓同步点
- 公共代码使用方
- 需要全局搜索的旧 key、旧路径或旧字段
- 数据迁移、反向兼容性和存量测试基线

完成后等待人工确认 Gate 3。
```

### 8.2 计划文件模板

```markdown
# 实施计划：plan-001-backend-user-api

> 平台：后端（Backend）
> 依赖：无
> 对应 Spec：tech-spec §4.2 / design-spec §3.1 / requirements REQ-BE-001
> 状态：[ ] 待执行 → [ ] 进行中 → [x] 已完成

## Step 1: 创建 User 数据模型
- **目标文件**：`src/models/user.ts`
- **操作**：创建 User 数据模型，包含 id/email/name/createdAt 字段
- **验证**：`npm test -- --grep "User model"`
- **Spec 引用**：tech-spec §4.2.1, REQ-BE-001, AC-BE-001-01

## Step 2: 实现 GET /api/users/:id 接口
- **目标文件**：`src/api/userRoutes.ts`
- **操作**：实现接口，返回 User 数据
- **验证**：`npm test -- --grep "GET /api/users"`
- **Spec 引用**：tech-spec §4.2.3, REQ-BE-001, AC-BE-001-02

## ...（按独立验收边界组织；计划过大时继续拆分）
```

### 8.3 人工确认（Gate 3）

- [ ] 已完成现状勘察和代码复用分析，明确直接复用/改造/恢复重构/新建
- [ ] 每个执行计划可独立验收，依赖和顺序合理
- [ ] 注册、跨端同步、公共使用方和批量替换影响面已列出
- [ ] 验证命令真实存在，存量测试基线和 MANUAL 场景明确
- [ ] 计划覆盖实施范围内全部 REQ/AC，无 YAGNI 溢出
- [ ] 确认后发送 `流水线执行阶段 4` 开始 TDD

---

## 9. 阶段四：TDD 驱动实现

### 9.1 核心纪律（由 Superpowers 自动注入）

| 纪律 | 说明 | 触发时机 |
|------|------|----------|
| **Approval Workflow** | 代码修改前必须：解释问题 → 列出方案 → 等待批准 → 才可写代码 | 每次 Write/Edit 前 |
| **Mental Model Execution** | 提交前追踪 2-3 个真实场景的逐步执行 | 每个里程碑 |
| **Guardrails** | 禁止自行执行 git；禁止生成子任务；保持简洁 | 全程 |
| **Test-First** | 先写测试（红），再写实现（绿），最后重构 | 每个步骤 |
| **质量门禁** | 6 道关卡全绿才可提交 | 每个功能模块完成后 |

### 9.2 质量门禁（借鉴 BOSS `/quality-gate`）

| 关卡 | 检查内容 | 通过标准 |
|------|----------|----------|
| 编译 | 代码是否通过编译/类型检查 | 0 error |
| Null 安全 | 是否有空指针风险 | 无未处理的 null |
| API 契约 | 接口定义是否与 tech-spec 一致 | 100% 对齐 |
| 事务 | 涉及数据库操作是否有事务包裹 | 所有写操作有事务 |
| 并发 | 是否有并发安全问题 | 无竞态条件 |
| 错误处理 | 是否有未捕获的异常 | 快速失败，不静默吞错 |

#### 9.2.1 证据化门禁裁定

详细规则见 `.skills/references/verification-evidence.md`，强制执行：

- 验证方式分 `AUTO` 与 `MANUAL`；MANUAL 仍需记录 PASS/FAIL/BLOCKED/NOT_RUN 和脱敏证据。
- 自动命令记录真实退出码、关键输出和通过/失败计数，不得仅凭 `cmd | tail` 等管道末端状态判成功。
- N/A 必须说明理由；FAIL、BLOCKED、NOT_RUN 均不能折算成 PASS；WARN 是否阻断必须预定义。
- 分别报告本次变更验证、全量回归、存量失败基线和本次新增失败。存量失败不能被写成“全量测试通过”。
- 每条实施范围内 AC 都必须有验证记录；真机、外部服务和视觉验收可使用 MANUAL，但未执行或阻塞不得通过。
- 总体 PASS 仅表示所有适用检查均 PASS，且无 FAIL/BLOCKED/NOT_RUN。豁免必须独立审批，不能修改原始执行结果。

#### 9.2.2 自动结构校验

项目根目录可执行：

```bash
# 全量：经验索引 + docs/reports + AC 矩阵 + 敏感字面量
python -I .skills/quality-gate/scripts/workflow_check.py all --root .

# 单项：learning / report / ac / sensitive
python -I .skills/quality-gate/scripts/workflow_check.py learning --root .
python -I .skills/quality-gate/scripts/workflow_check.py report docs/reports/quality-gate-001.md
python -I .skills/quality-gate/scripts/workflow_check.py ac docs/reports/test-coverage-matrix.md
```

退出码：`0=通过`、`1=校验违规`、`2=输入或用法错误`。自动检查只识别结构矛盾，不替代真实测试和人工验收；没有报告不等于质量通过。阶段五生成报告后应再次执行 `all`，详见 `.skills/references/verification-evidence.md`。

### 9.3 流水线提示词

```
流水线阶段 4：TDD 驱动实现

以 Developer 角色执行。请按照 docs/plans/ 中的计划文件逐个执行 TDD。

对每个计划文件执行红/绿/重构循环：

【红】先写测试：
- 根据 plan 中 Step 的验证命令和 Spec 引用，编写单元测试
- 测试必须覆盖对应的 AC（验收标准）
- 运行测试，确认失败

【绿】最小实现：
- 编写最小代码使测试通过
- 严格按 tech-spec.md 和 design-spec.md 的规格实现
- 不得添加 Spec 未提及的功能（YAGNI）
- 每个实现必须能追溯到某个 REQ 编号

【重构】优化：
- 在测试保持绿色的前提下优化代码质量
- 检查类型安全、DRY、分层架构

【质量门禁】每个功能模块完成后执行：
1. 编译检查：npm run typecheck / mvn compile
2. Null 安全：扫描所有可空类型使用
3. API 契约：对照 tech-spec 中的 API 定义逐字段检查
4. 事务：检查所有数据库写操作
5. 并发：检查共享状态访问
6. 错误处理：检查所有 catch/except 块

【Mental Model Execution】追踪：
对刚完成的代码追踪 2-3 个场景的逐步执行：
- 正常流程（happy path）
- 异常流程（error path）
- 边界场景

【验证证据】每个模块完成后记录：
- AUTO 命令的真实退出码、关键输出、通过/失败计数
- MANUAL 场景的步骤、执行状态和脱敏证据
- 本次变更验证、全量回归、存量失败基线和本次新增失败
- FAIL/BLOCKED/NOT_RUN 不得写成 PASS；N/A 必须有理由

6 道门禁全绿 + 测试全绿 → 自动进入下一个计划文件。
如有门禁不过 → 修正后重跑，直到全绿。
全部计划完成后 → 自动进入阶段五。
```

### 9.4 显式引用 Spec

在每次编码请求中，必须引用 Spec 章节编号：
```
根据 tech-spec.md §4.2.3 和 design-spec.md §3.1.2，实现用户登录接口。
对应需求：requirements.md REQ-BE-002（AC-BE-002-01, AC-BE-002-03）。
```

### 9.5 开启新对话（清洁上下文）

每完成一个平台的功能模块后，**开启全新的 IDE 对话**，只加载必要的 Spec 和计划文件：
```
新对话加载清单：
- docs/specs/tech-spec.md（§相关章节）
- docs/specs/design-spec.md（§相关章节）
- docs/plans/plan-NNN-platform-xxx.md（当前计划）
- docs/learning/LEARNING.md（经验索引）
```

---

## 10. 阶段五：对齐验证与交付

### 10.1 N 方对齐与证据等级

按实际系统拓扑执行 **N 方对齐**，不局限于“代码 + 测试 + Spec”：

```text
需求/变更单 × 目标设计 × 原型/既有基准 × 各前端 × 后端 × 外部宿主 × 测试 × 运行环境
```

每条实现结论区分五个证据等级：

1. 文件或端点存在
2. 页面、调用方或注册项已接线
3. 真实接口已接入，不是静态数据、Mock 或假提交
4. 正常、异常和边界业务闭环完成
5. AUTO 或 MANUAL 验证通过并保留脱敏证据

多仓、多分支项目必须在报告头部记录各交付单元的内部代号、分支/版本基线和验证环境代号。“未实现”属于强结论，作出前应检查所有实际交付单元和适用分支；增量复审保留结论变化及原因。通用报告不得写入私有仓库地址、真实 IP、账号或凭据。

### 10.2 流水线提示词

```
流水线阶段 5：对齐验证与交付

请自动按以下步骤执行：

═══════════════════════════════════════
步骤 1：Spec 合规性检查
═══════════════════════════════════════
以 Quality Architect 角色执行：

1. 需求对齐：逐一检查 requirements.md 中每个 REQ 和 AC，确认代码已实现
2. 设计对齐：逐一检查 design-spec.md 中的页面/组件规格，确认代码一致
3. 技术对齐：逐一检查 tech-spec.md 中的 API 定义、数据模型，确认代码一致
4. 平台对齐：检查每个平台的 REQ 是否在对应平台代码中实现
5. 调用链对齐：区分文件存在、已接线、真实接口、业务闭环、验证通过，不把 Mock/静态数据当成完成
6. 基线对齐：记录各交付单元代号、分支/版本和验证环境；多分支下先排除查错交付单元

结果写入 docs/reports/alignment-report.md
格式：
| Spec 引用 | 描述 | 平台 | 实现状态 | 代码位置 | 备注 |
| REQ-BE-001 AC-BE-001-01 | 用户可注册 | 后端 | ✅ 已实现 | src/api/auth.ts:42 | - |
| REQ-APP-002 AC-APP-002-03 | 指纹登录 | APP | ❌ 未实现 | - | 缺少实现 |

═══════════════════════════════════════
步骤 2：测试覆盖验证
═══════════════════════════════════════
以 QA Engineer 角色执行：

1. 列出 requirements.md 中所有实施范围内的验收标准（AC）
2. 逐一检查对应的 AUTO 或 MANUAL 验证记录是否存在
3. 运行全部适用自动化测试，记录真实退出码和通过/失败计数
4. 检查测试是否覆盖正常/异常/边界场景，MANUAL 未执行或阻塞不得判通过
5. 分别列出本次变更验证、全量回归、存量失败基线和本次新增失败
6. 结果写入 docs/reports/test-coverage-report.md

═══════════════════════════════════════
步骤 3：回归测试
═══════════════════════════════════════
运行全部测试和检查：
- npm test / mvn test
- npm run typecheck
- npm run lint
- npm run test:e2e（如适用）

═══════════════════════════════════════
步骤 4：最终交付报告
═══════════════════════════════════════
生成 docs/reports/delivery-report.md：
- 功能完成度（已实现 / 总需求数，按平台统计）
- 测试覆盖率与通过率
- Spec 对齐结果（对齐 / 偏差数）
- 质量门禁结果（6 道关卡通过情况）
- 已知问题与后续计划
- Quality Architect 最终裁定（APPROVE / BLOCK）

═══════════════════════════════════════
步骤 5：经验去重沉淀
═══════════════════════════════════════
回顾本次开发过程中的踩坑和教训：
1. 需求理解阶段的偏差
2. 平台拆分时的混淆
3. 设计与需求的错位
4. TDD 实现中的陷阱
5. 质量门禁发现的问题

将新经验写入 docs/learning/entries/ 并更新 docs/learning/LEARNING.md 索引表。
```

---

## 11. 流水线自动化运行机制

### 11.1 自动化设计原则

> **核心目标**：除了 3 个人工审批门禁（Gate 1/2/3），其余全部自动运行。

```
Gate 1 ─── 人工审批需求规格 ───┐
                               │
阶段 0 → 阶段 1 → [Gate 1] → 阶段 2 → [Gate 2] → 阶段 3 → [Gate 3] → 阶段 4 ⇄ 阶段 5
自动       自动     人工        自动       人工        自动       人工       自动循环    自动
```

### 11.2 阶段间自动接力

| 阶段转换 | 自动触发条件 | 接力方式 |
|----------|-------------|----------|
| 0 → 1 | 转换完成无错误 | 同一对话内自动继续 |
| 1 → Gate 1 | Spec + 校验报告生成完毕 | 暂停等待人工审批 |
| Gate 1 → 2 | 人工审批通过 | 新对话发送 `流水线执行阶段 2` |
| 2 → Gate 2 | 所有设计资产生成完毕 | 暂停等待人工审批 |
| Gate 2 → 3 | 人工审批通过 | 新对话发送 `流水线执行阶段 3` |
| 3 → Gate 3 | 计划文件生成完毕 | 暂停等待人工确认 |
| Gate 3 → 4 | 人工确认通过 | 新对话发送 `流水线执行阶段 4` |
| 4 ⇄ 5 | 测试+门禁全绿 | 自动进入阶段 5 |
| 5 → 完成 | 审查通过 | 自动生成交付报告 |

### 11.3 一键流水线提示词

**阶段 0+1 联合（需求转换 + 需求规格化）：**
```
流水线执行阶段 0+1：
自动转换需求文档 → 识别平台 → 按平台拆分需求 → 生成 requirements.md → 反向校验 → 交叉审问
详见 DEVELOPMENT_WORKFLOW.md §5 和 §6
```

**阶段 2（设计产出）：**
```
流水线执行阶段 2：
读取 requirements.md → 生成 tech-spec → 生成 design-system → 生成 prototypes → 生成 design-spec → 自动校验
详见 DEVELOPMENT_WORKFLOW.md §7
```

**阶段 3（任务拆解）：**
```
流水线执行阶段 3：
读取 tech-spec + design-spec → 按平台拆分计划 → 生成 plan-NNN-platform-*.md
详见 DEVELOPMENT_WORKFLOW.md §8
```

**阶段 4（TDD 实现）：**
```
流水线执行阶段 4：
以 Developer 角色执行，按 plans/ 逐个执行 TDD（红→绿→重构→门禁），全部完成后进入阶段 5
详见 DEVELOPMENT_WORKFLOW.md §9
```

**阶段 5（对齐验证）：**
```
流水线执行阶段 5：
Spec 合规性检查 → 测试覆盖验证 → 回归测试 → 交付报告 → 经验沉淀
详见 DEVELOPMENT_WORKFLOW.md §10
```

### 11.4 经验库机制（借鉴 BOSS LEARNING.md）

经验分为两层：

| 层级 | 位置 | 内容 |
|------|------|------|
| 方法库通用规则 | `.skills/references/`、工作流和 Skills | 跨项目可复用的机制、检查方法、证据标准 |
| 项目经验 | 各项目 `docs/learning/` | 具体类名、字段、设备、接口、业务约束和局部工具问题 |

新项目的 LEARNING.md 从空索引开始，通用方法规则不预填成项目经验。索引中的文件路径必须存在；新增、移动、重命名或删除条目时同步更新。任务开始优先加载最相关的 3 条、最多 5 条，不得把全部经验机械塞入上下文。

**经验晋升**：项目经验必须具备真实根因和验证证据，完成脱敏、去重、适用范围与例外说明后，经跨项目验证或独立工程论证，才可晋升到 `.skills/references/`。同类经验更新旧条目，无新经验不写流水账。任何层级都不得记录真实 IP、私有仓库地址、账号、密码、哈希、令牌、密钥、私人路径或业务隐私。完整规则见 `.skills/references/learning-mechanism.md`。

```
docs/learning/LEARNING.md（索引表）
  ├── 触发条件：需求分析 → 加载 entries/platform-split-traps.md
  ├── 触发条件：TDD 红→绿失败 → 加载 entries/tdd-common-pitfalls.md
  └── 触发条件：API 契约不一致 → 加载 entries/api-contract-checklist.md

每次任务启动时：
1. AI 读取 LEARNING.md 索引表
2. 从任务描述提取关键词
3. 匹配触发条件
4. 读取匹配的经验全文
5. 在当前任务中强制执行经验中的规则
6. 任务结束后去重写回可复用经验，通用候选按晋升规则处理
```

**LEARNING.md 索引表模板：**

```markdown
# 经验库索引

| 编号 | 触发条件 | 经验文件 | 简述 |
|------|----------|----------|------|
| L-001 | 需求分析 + 多平台 | entries/platform-split-traps.md | 平台拆分常见陷阱 |
| L-002 | TDD + 测试失败 | entries/tdd-common-pitfalls.md | TDD 常见坑 |
| L-003 | API + 契约不一致 | entries/api-contract-checklist.md | API 契约检查清单 |
| L-004 | 质量门禁 + Null | entries/null-safety-patterns.md | Null 安全模式 |
```

---

## 12. 多 IDE 适配指南

> **核心差异**：各 IDE 对 `.skills/` 目录的自动发现能力不同。CatPaw 原生支持自动扫描 `.skills/`；其他 IDE 需要通过入口文件引导或手动同步。

### 12.1 CatPaw（推荐）

**配置方式**：开箱即用。支持 `.cursor/rules/*.mdc` + `CLAUDE.md` + `AGENTS.md` 多格式混合加载。

**技能发现**：✅ **原生支持**。CatPaw 自动扫描 `.skills/` 和 `.agents/skills/` 两个目录，通过 `SKILL.md` 的 `description` 字段匹配用户意图，自动触发对应技能。

**角色切换**：
```
以 Developer 角色执行：流水线执行阶段 4
以 Quality Architect 角色执行：审查代码规格合规性
```

### 12.2 Claude Code

**配置方式**：安装器自动生成 `.claude/` 和 `CLAUDE.md`。

**技能发现**：⚠️ **不自动扫描 `.skills/`**。Claude Code 只扫描 `.claude/skills/` 目录。需要以下方式之一适配：

1. **入口文件引导**（推荐）：`CLAUDE.md` 中已配置启动检查清单，引导 AI 读取 `.skills/SKILL.md`（主调度器），再由主调度器按需加载子技能
2. **手动复制**：将 `.skills/` 复制到 `.claude/skills/`（或创建符号链接）
3. **skills CLI 同步**：运行 `npx skills experimental_sync` 将技能同步到 `.claude/skills/`

**角色切换**：
```
Start Developer session
Start Quality Architect session
```

### 12.3 Cursor

**配置方式**：将 `.claude/roles/*.md` 转为 `.cursor/rules/*.mdc`。

**技能发现**：⚠️ **不扫描 `.skills/`**。Cursor 只读 `.cursor/rules/*.mdc` 规则文件。适配方式：

1. **入口文件引导**：在 `.cursor/rules/instructions.mdc` 中引用 `.skills/SKILL.md`，引导 AI 读取技能指令
2. **手动同步**：将 `.skills/` 下的 `SKILL.md` 内容转为 `.cursor/rules/` 下的 `.mdc` 文件

**角色切换**：
```
@rules/developer.mdc 流水线执行阶段 4
```

### 12.4 Codex / 通用 Agent

**配置方式**：创建 `AGENTS.md` 入口文件。

**技能发现**：⚠️ **部分支持**。Codex 扫描 `.codex/skills/` 目录，不自动扫描 `.skills/`。适配方式：

1. **入口文件引导**（推荐）：`AGENTS.md` 引导 AI 读取 `.skills/SKILL.md`，再按需加载子技能
2. **skills CLI 同步**：运行 `npx skills experimental_sync` 将技能同步到 `.codex/skills/`

**角色切换**：
```
以 Developer 角色执行：流水线执行阶段 4
```

### 12.5 Windsurf

**配置方式**：创建 `.windsurfrules` 文件。

**技能发现**：❌ **不扫描 `.skills/`**。只能通过 `.windsurfrules` 入口文件引导 AI 读取 `.skills/SKILL.md`。

### 12.6 GitHub Copilot

**配置方式**：创建 `.github/copilot-instructions.md` 文件。

**技能发现**：❌ **不扫描 `.skills/`**。只能通过入口文件引导。

### 12.7 适配总结

| IDE | 配置文件 | 角色切换方式 | 自动扫描 `.skills/` | Spec 文档位置 |
|-----|----------|-------------|---------------------|---------------|
| **CatPaw** | `.cursor/rules/*.mdc` + `CLAUDE.md` + `AGENTS.md` | `以 [Role] 角色执行：...` | ✅ 原生支持 | `docs/` |
| Claude Code | `.claude/` + `CLAUDE.md` | `Start [Role] session` | ❌ 需入口引导或同步到 `.claude/skills/` | `docs/` |
| Cursor | `.cursor/rules/*.mdc` | `@rules/xxx.mdc` | ❌ 需入口引导或转为 `.mdc` | `docs/` |
| Codex | `AGENTS.md` | `以 [Role] 角色执行：...` | ⚠️ 需入口引导或同步到 `.codex/skills/` | `docs/` |
| Windsurf | `.windsurfrules` | 对话中指定 | ❌ 需入口引导 | `docs/` |
| GitHub Copilot | `.github/copilot-instructions.md` | 对话中指定 | ❌ 需入口引导 | `docs/` |

### 12.8 跨 IDE 技能同步

如果需要在非 CatPaw 的 IDE 中自动发现 `.skills/` 下的技能，可以使用 skills CLI 的同步功能：

```bash
# 将 .skills/ 同步到所有已安装 IDE 的技能目录
npx skills experimental_sync

# 同步到指定 IDE
npx skills experimental_sync -a claude-code
npx skills experimental_sync -a codex
npx skills experimental_sync -a cursor
```

> **注意**：`experimental_sync` 是实验性功能，可能会随版本更新变化。也可以手动创建符号链接：
> ```bash
> # Linux/Mac
> ln -s ../../.skills .claude/skills
> # Windows (开发者模式)
> mklink /D .claude\skills ..\.skills
> ```

> **关键**：无论使用哪个 IDE，所有 Spec、设计、计划、报告、经验都在 `docs/` 下。切换 IDE 只需重新生成 IDE 配置，`docs/` 不动。技能（`.skills/`）也随项目走，但各 IDE 的自动发现能力不同，见上表。

---

## 13. 命令速查表

### 13.1 环境初始化

```bash
# 一键初始化
.\init-project.ps1                    # Windows
chmod +x init-project.sh && ./init-project.sh  # Mac/Linux

# 手动创建目录
mkdir -p docs/input/converted docs/specs docs/design/prototypes docs/design/screenshots docs/plans docs/reports docs/learning/entries

# 安装 anydoc（文档转换 MCP 工具，支持 25+ 格式转 Markdown）
npx skills add firecrawl/anydoc

# 安装 BMAD
git clone https://github.com/bmad-code-org/BMAD-METHOD.git .bmad-temp

# 安装 Superpowers
npm install -g @agilite-2025/superpowers
npx @agilite-2025/superpowers

# 放入需求文档（多格式混合）
cp your-prd-backend.docx docs/input/prd-backend.docx
cp your-prd-app.pdf docs/input/prd-app.pdf
cp your-prd-pc.md docs/input/prd-pc.md
```

### 13.2 流水线提示词速查

| 阶段 | 提示词 |
|------|--------|
| **0+1** | `流水线执行阶段 0+1` |
| **2** | `流水线执行阶段 2` |
| **3** | `流水线执行阶段 3` |
| **4** | `流水线执行阶段 4` |
| **5** | `流水线执行阶段 5` |

### 13.3 验证命令

```bash
npm test                    # 运行测试
npm run typecheck           # 类型检查
npm run lint                # Lint 检查
npm run test:e2e            # 端到端测试
```

### 13.4 文档转换命令（备用，阶段零自动执行）

```bash
# 首选：使用 anydoc（支持 25+ 格式）
# 安装 anydoc
npx skills add firecrawl/anydoc
# 转换 Word/PDF/PPT/Excel 等格式
# anydoc 会被阶段零自动调用

# 降级方案1：pandoc
# Word → Markdown
pandoc your-prd.docx -o docs/input/converted/prd.md --extract-media=docs/input/converted/media/

# PDF → Markdown
pandoc your-prd.pdf -o docs/input/converted/prd.md

# 降级方案2：Python pymupdf（PDF）
pip install pymupdf
python -c "import fitz; doc = fitz.open('your-prd.pdf'); print(''.join(page.get_text() for page in doc))" > docs/input/converted/prd.md

# 降级方案3：markitdown（PPT/Excel 等 25+ 格式）
npx markitdown your-prd.pptx > docs/input/converted/prd.md
```

---

## 14. 技能体系

> 项目级自定义技能存放在 `.skills/` 目录，随项目走，可复制到任意项目。
>
> **跨 IDE 兼容性**：技能采用统一的 `SKILL.md` 格式（YAML frontmatter + Markdown 指令），但各 IDE 的自动发现能力不同：
> - **CatPaw**：✅ 原生自动扫描 `.skills/` 和 `.agents/skills/`，按 `description` 关键词自动触发
> - **Claude Code / Codex / Cursor / 其他**：⚠️ 需通过入口文件（`CLAUDE.md` / `AGENTS.md`）引导读取，或用 `npx skills experimental_sync` 同步到对应 IDE 的技能目录
>
> 详见 [§12 多 IDE 适配指南](#12-多-ide-适配指南)。

### 14.1 技能架构

```
.skills/
├── SKILL.md                          # /boss — 主调度器（入口，支持平台筛选）
├── references/
│   └── learning-mechanism.md          # 经验库机制详细说明
│
├── convert-documents/SKILL.md         # 阶段零：文档自动转换
├── requirement/SKILL.md              # 阶段一：需求规格化 + 三道防线 + 平台筛选
├── brainstorm/SKILL.md                # 前置：需求探索与方案收敛
├── architect/SKILL.md                # 阶段二：技术 Spec 生成
├── designer/SKILL.md                  # 阶段二：设计规范 + 原型 + 设计 Spec
├── planner/SKILL.md                   # 阶段三：原子化任务拆解（支持平台筛选）
├── backend/SKILL.md                   # 阶段四：后端 TDD 实现（支持平台筛选）
├── frontend/SKILL.md                  # 阶段四：前端 TDD 实现（支持平台筛选）
├── devops/SKILL.md                    # 部署 + CI/CD + Docker
├── config/SKILL.md                    # 多环境配置统一管理
├── test/SKILL.md                      # 阶段四/五：测试编写与执行
├── review/SKILL.md                    # 阶段五：Spec 合规性审查
├── quality-gate/SKILL.md              # 6 道关卡质量门禁
├── security/SKILL.md                  # 安全漏洞扫描与审计
├── grill/SKILL.md                     # 交叉审问（防线 C）
├── alignment/SKILL.md                # 三方对齐验证
├── troubleshoot/SKILL.md             # 故障排查与根因分析
├── research/SKILL.md                  # 技术调研与选型分析
├── describe-image/SKILL.md           # 多模态图片识别桥接
└── loop/SKILL.md                      # 编译→测试→审查循环修复
```

### 14.2 技能与流水线阶段映射

| 阶段 | 主技能 | 辅助技能 | 人工门禁 |
|------|--------|----------|----------|
| 前置·探索 | `brainstorm` / `research` | — | 无 |
| 零·文档转换 | `convert-documents` | — | 无 |
| 一·需求规格化 | `requirement` | `grill`（防线 C） | Gate 1 |
| 二·设计产出 | `architect` + `designer` | — | Gate 2 |
| 三·任务拆解 | `planner` | — | Gate 3 |
| 四·TDD 实现 | `backend` / `frontend` | `quality-gate` + `loop` | 测试+门禁全绿 |
| 五·对齐验证 | `review` + `security` + `alignment` | `test` | 审查通过 |
| 运维·部署 | `devops` + `config` | — | 无 |
| 运维·排查 | `troubleshoot` | — | 无 |

### 14.3 技能调度逻辑

用户发送 `流水线执行阶段 N` 时，`/boss` 主调度器自动选择对应技能组合：

| 用户输入 | 调度的技能组合 |
|----------|---------------|
| `流水线执行阶段 0+1` | `convert-documents` → `requirement` → `grill` |
| `流水线执行阶段 0+1 只做APP` | 同上，但只生成 APP 相关需求 |
| `流水线执行阶段 2` | `architect` → `designer` |
| `流水线执行阶段 2 只做后端` | 只生成后端 tech-spec |
| `流水线执行阶段 3` | `planner` |
| `流水线执行阶段 3 只做APP` | 只拆解 APP 平台的任务计划 |
| `流水线执行阶段 4` | `backend` / `frontend` → `quality-gate` → `loop`（如 FAIL）|
| `流水线执行阶段 4 只做PC` | 只执行 PC 平台的 TDD |
| `流水线执行阶段 5` | `review` → `security` → `test` → `alignment` |
| `/boss`（无参数） | 读取项目状态，推荐下一步 |
| `/brainstorm` | `brainstorm`（探索方案）|
| `/research` | `research`（技术调研）|
| `/troubleshoot` | `troubleshoot`（故障排查）|
| `/security` | `security`（安全审计）|
| `/devops` | `devops` + `config`（部署配置）|
| `/describe-image` | `describe-image`（图片识别）|

### 14.4 技能设计原则

1. **通用性**：技能不绑定特定技术栈，使用占位符（如 `{项目根目录}`、`docs/specs/`）而非硬编码路径，可跨项目复用
2. **自包含**：每个技能的 `SKILL.md` 包含完整的执行步骤、输入/输出、验证标准，不依赖外部文档即可理解
3. **渐进式加载**：`SKILL.md` 只包含核心流程和导航，详细参考放入 `references/` 子目录按需加载
4. **按需触发**：技能通过 `description` 中的触发场景关键词被 AI 自动匹配，不需要手动调用
5. **流水线衔接**：每个技能的输出自动成为下游技能的输入，无需人工接力

### 14.5 技能开发指南

如需新增自定义技能，遵循以下结构：

```
.skills/{skill-name}/
├── SKILL.md          # 必需：YAML frontmatter + Markdown 指令
├── references/       # 可选：详细参考文档
├── scripts/          # 可选：可执行脚本
└── assets/           # 可选：模板、配置等资源文件
```

**SKILL.md frontmatter 格式**：

```yaml
---
name: skill-name          # 技能名称（与目录名一致）
description: 触发场景描述  # 必须包含关键词和触发条件
metadata:
  short-description: 简短描述  # UI 显示用
---
```

**关键要求**：
- `description` 字段决定技能何时被触发，必须清晰描述触发场景
- 正文控制在 500 行以内，超出的内容拆到 `references/`
- 不创建 README.md、CHANGELOG.md 等辅助文档
- 采用统一的 `SKILL.md` 格式，不绑定特定 IDE

> **跨 IDE 注意**：所有 IDE 都能识别 `SKILL.md` 格式，但自动发现能力不同。CatPaw 原生扫描 `.skills/`；其他 IDE 需通过入口文件引导或 `npx skills experimental_sync` 同步。详见 [§12](#12-多-ide-适配指南)。

---

## 15. 最佳实践

### 15.1 不可跳过的规则

1. **人工审批门禁不可跳过**：Gate 1/2/3 必须人工审阅通过
2. **Spec 管目标**：目标范围变更先改 Spec 并审批，再改代码；现状和外部契约必须核验事实
3. **验证即证据**：每条实施范围内的 AC 有 AUTO 或 MANUAL 验证记录，FAIL/BLOCKED/NOT_RUN 不得写成 PASS
4. **需求反向校验不可跳过**：阶段一的三道防线必须执行
5. **质量门禁不可跳过**：6 道关卡全绿才可提交
6. **经验库必须加载**：每次任务开始先读 LEARNING.md

### 15.2 防需求漂移的最佳实践

7. **每条 Spec 必须标注可核验出处**：原始 PRD、已审批变更单、澄清决议或用户明确指令；防线 A 是基础
8. **校验报告必须人工查看**：Gate 1 审批时重点看校验报告
9. **平台不确定时列入"待确认"**：不要擅自归类
10. **术语统一**：交叉审问重点检查术语一致性
11. **YAGNI 严格执行**：禁止"顺便"实现需求文档没有的功能

### 15.3 效率建议

12. **善用流水线提示词**：一条提示词触发整个阶段
13. **善用新对话**：完成一个阶段后开启新对话
14. **Spec 章节编号**：使用层级编号（如 §4.2.3）
15. **提交规范**：`feat: implement login API (refs tech-spec#4.2.3, REQ-BE-002)`
16. **计划可独立验收**：大型模块先 Roadmap 后执行计划，过大时按依赖和验收边界拆分，不机械套用分钟数

### 15.4 团队协作

17. **Spec 是团队契约**：`docs/` 纳入版本控制
18. **经验库是团队资产**：`docs/learning/` 纳入版本控制
19. **Spec 变更流程**：先改 Spec → 审批 → 再改代码

### 15.5 存量工程与证据实践

20. **先勘察、再复用、后计划**：阶段三必须分析现有代码、复用资产和标杆实现
21. **流程显式裁剪**：既有设计可复用，产物 N/A 必须有理由和批准，门禁不可消失
22. **隐式契约登记**：路由、菜单、权限、模型、事件、生成代码和跨端同步点进入项目上下文与计划
23. **按拓扑做 N 方对齐**：文件或端点存在不等于业务闭环，多仓结论必须固定分支/版本基线
24. **证据决定裁定**：真实退出码和失败计数优先，FAIL/BLOCKED/NOT_RUN 不得写成 PASS
25. **区分存量与新增失败**：本次变更验证和全量回归分别报告，不用“与本次无关”制造全绿
26. **验证方式自动化优先**：每条 AC 有 AUTO 或 MANUAL 记录，人工未执行不得通过
27. **经验先项目后通用**：去重、脱敏、验证后再晋升；通用文档不写真实地址、账号、凭据或私人路径

---

## 16. 故障排查

| 问题 | 原因 | 解决办法 |
|------|------|----------|
| 需求多了（Spec 有原文没提及的功能） | AI 擅自发挥 | 防线 B 校验报告会标记 ⚠️；Gate 1 审批时拦截 |
| 需求少了（原文有但 Spec 没覆盖） | AI 遗漏 | 防线 B 校验报告会标记 ❌；Gate 1 审批时拦截 |
| 不同平台需求串台 | 混合 PRD 未正确拆分 | 防线 C 交叉审问会检查平台归属 |
| Word/PDF 文档无法被 AI 读取 | 格式不支持 | 阶段零自动用 anydoc 转换（降级到 pandoc） |
| 转换后 Markdown 缺失图片 | anydoc/pandoc 未提取媒体 | 加 `--extract-media` 参数（pandoc）或检查 anydoc 配置 |
| AI 生成的 Spec 包含"待定" | 提示词约束不够强 | 重新发送，强调禁止占位符 |
| 代码偏离 Spec | AI 自行添加功能 | YAGNI 原则 + 质量门禁 + 阶段五对齐检查 |
| 测试失败但代码"看起来"正确 | 测试与 AC 不一致 | 检查测试是否对应 requirements.md 中的 AC |
| 质量门禁不过 | 代码有 Null/契约/事务等问题 | 修正后重跑，直到 6 道关卡全绿 |
| 报告显示 PASS 但实际有失败 | 失败被解释为无关、只看管道末端状态或未记录真实退出码 | 按 verification-evidence.md 重验；保留原始 FAIL/BLOCKED/NOT_RUN，分开报告存量与新增失败 |
| 经验没有自动加载 | LEARNING.md 不存在、索引路径悬空或触发条件不匹配 | 校验索引与 entries 路径；修复后再加载，不得假装已读取 |
| 经验索引越来越多、上下文过载 | 每次全量加载或重复新增同类经验 | 每次优先 3 条、最多 5 条；合并旧条目并按阶段/症状/技术栈筛选 |
| 流水线中断 | 对话上下文过长或 IDE 重启 | 开启新对话，发送对应阶段的提示词 |
| CatPaw 中 `Start Developer session` 无效 | CatPaw 不通过 `.claude/roles/` 触发 | 使用 `以 Developer 角色执行：...` |
| `docs/` 目录下找不到 Spec | 未创建目录结构 | 运行 `mkdir -p docs/input/converted docs/specs docs/design/prototypes docs/design/screenshots docs/plans docs/reports docs/learning/entries` |

---

## 参考链接

- [BMAD Method](https://github.com/bmad-code-org/BMAD-METHOD) — 文档驱动开发方法论
- [@agilite-2025/superpowers](https://www.npmjs.com/package/@agilite-2025/superpowers) — Superpowers 增强包
- [anydoc](https://github.com/firecrawl/anydoc) — 25+ 格式文档转 Markdown MCP 工具
- [Pandoc](https://pandoc.org/) — 通用文档转换工具（anydoc 降级方案）

---

**版本**：3.0
**最后更新**：2026-12-18
**维护者**：项目团队
**变更说明**：v3.0 融合 BOSS 方法论，新增阶段零自动转换、三道防线防需求漂移、多平台精准拆分、质量门禁、经验库、流水线自动化、技能体系（`.skills/` 目录）。
**实践增强**：新增真理来源分域、存量项目复用优先、设计流程裁剪、隐式契约与影响面、N 方对齐、证据化门禁、AUTO/MANUAL 验证、经验晋升、索引完整性与自动结构校验器；补充业务不变量、缓存生命周期、写操作幂等、可观察降级及 `UPGRADE.md` 非破坏升级路径。