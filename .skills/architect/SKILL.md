---
name: architect
description: 技术架构师技能。读取 requirements.md，生成 tech-spec.md（技术栈、API 定义、数据模型、架构、非功能需求）。支持平台筛选（只为实施范围内的平台生成 tech-spec）。触发场景：流水线阶段二、用户说"技术设计"、"生成 tech-spec"、"架构设计"时使用。
metadata:
  short-description: 生成技术设计 Spec（支持平台筛选）
---

# architect — 技术架构师

> 阶段二技能。基于需求规格生成技术设计 Spec。
> 领域主键、状态、缓存、写操作和降级设计必须遵循 `../references/domain-and-state-invariants.md`。

## 执行步骤

### 步骤 0：检查平台筛选

读取 `requirements.md` 头部的"本次实施范围"：
- 如果有平台筛选，只为实施范围内的平台生成 tech-spec
- 如果没有平台筛选，为所有平台生成 tech-spec

### 步骤 1：读取需求规格

读取 `docs/specs/requirements.md`，并结合 `.claude/project-context.md` 中的实际工具链、现有架构、外部契约和复用约束，提取：
- 所有 REQ 编号和验收标准（AC）
- 平台清单和技术约束
- 非功能需求（性能、安全、兼容性）
- 待确认问题清单（如有，需要在 tech-spec 中给出技术侧的默认假设）

### 步骤 2：核验事实来源并生成技术设计 Spec

写入 `docs/specs/tech-spec.md` 前先核验：

- 目标范围来自已审批 requirements、变更单和澄清决议。
- 当前架构、工具链和兼容性来自实际代码、配置和锁文件。
- 外部 API 来自当前接口签名、Schema 或真实报文，旧文档只作参考。
- 既有 UI 和复用约束来自用户已接受的设计基准与现有资产。

来源冲突时登记冲突、影响和待决问题；高严重度冲突未解决不得给出无条件 Gate 2 通过。

### 步骤 3：加载经验库

- 读取 `docs/learning/LEARNING.md` 并检查相关路径存在，优先加载最相关的 3 条、最多 5 条
- 有可复用的新经验时去重更新项目经验；通用候选脱敏、验证后按 `../references/learning-mechanism.md` 晋升

## 产出要求

1. **技术栈选型**：明确指定版本号（如 React 18.2 + Vite 5 + TypeScript 5.3）
2. **按平台划分技术方案**：后端/PC/APP 可能技术栈不同，各自独立章节
3. **API 接口定义**：请求/响应 JSON Schema，标注服务于哪些平台的 REQ
4. **数据模型**：表结构 / ER 关系 / TypeScript 类型定义
5. **模块划分**：与职责边界
6. **非功能需求**：性能指标、安全策略、可扩展性方案
7. **章节编号**：每个章节编号（如 §4.2.3），便于后续代码引用对齐
8. **禁止**"待定"、"后续实现"等模糊表述
9. **追溯性**：功能决策追溯到 REQ/AC；存量技术约束、兼容性、安全和架构决策追溯到项目上下文、实际代码、外部契约或已审批架构决议，禁止伪造 REQ 来源

## 自动校验

生成后自动检查：
- requirements.md 中每个 REQ 是否在 tech-spec 中有对应设计？
- tech-spec 中的 API 是否标注了服务的 REQ 编号？
- 每个章节是否有编号？
- 是否有"待定"/"TBD"等模糊表述？

## 完成后

等待人工审批 Gate 2。审批时需查看：
1. `tech-spec.md` — 技术设计 Spec
2. `design-validation-001.md` — 校验报告（由 designer 生成）
