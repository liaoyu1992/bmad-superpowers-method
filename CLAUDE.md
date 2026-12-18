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
