---
name: quality-gate
description: 质量门禁技能。对指定功能模块执行编译、Null 安全、API 契约、事务、并发、错误处理检查，基于真实退出码和证据给出 PASS/FAIL/BLOCKED，区分存量失败与本次新增失败。
metadata:
  short-description: 6 道质量检查 + 证据化裁定
---

# quality-gate — 质量门禁

> 每个功能模块完成后执行。证据与状态定义详见 `../references/verification-evidence.md`。

## 通用证据要求

每项检查必须记录：检查范围、命令或审查步骤、真实退出码（自动命令）、关键输出或代码位置、执行状态和必要日志。

- 不得仅凭 `cmd | tail` 等管道末端状态判定原命令成功。
- 状态统一为 `PASS / FAIL / BLOCKED / NOT_RUN / N/A`。
- N/A 必须说明不适用理由；NOT_RUN、BLOCKED 和 FAIL 均不能折算成 PASS。
- WARN 是否阻断必须预定义，不能默认接受。
- 报告和日志引用必须脱敏。
- 涉及业务主键、缓存、外部写入或降级时，按 `../references/domain-and-state-invariants.md` 检查不变量、失效、幂等和可观察性。

## 六道关卡

### 1. 编译与静态检查

使用项目上下文声明的真实工具链执行编译、类型检查或静态分析。

**PASS**：命令真实退出码为 0，且 0 error。warning 按项目既定规则处理并记录。

### 2. Null 安全

检查 API 输入、数据库结果、外部响应、用户输入、缓存未命中和异步生命周期。区分合法空值、未加载、失败和异常数据。

**PASS**：所有适用路径有明确处理及验证；无未处理 null/undefined 风险。

### 3. API 契约

对照目标 `tech-spec.md`，并核验当前外部接口签名、Schema 或真实报文：路径、方法、参数位置、字段名、类型、必填性、响应信封、状态码和错误行为。

**PASS**：目标契约一致，现有调用方兼容性已检查，正常和异常用例通过。文档与事实冲突未解决时为 BLOCKED。

### 4. 事务

检查数据库写入、多步业务操作、提交/回滚和异常路径；无数据库操作时标记 N/A 并说明理由。

**PASS**：所有需要原子性的写入有正确事务边界和回滚验证。

### 5. 并发与生命周期

检查共享状态、异步竞态、重复提交、对象销毁后回调、乐观/悲观锁和取消路径。

**PASS**：适用竞态均有保护和场景验证；无共享状态或异步操作时标记 N/A。

### 6. 错误处理

检查未捕获异常、静默吞错、错误反馈、资源清理、重试和快速失败。

**PASS**：错误可观察、可定位、按契约处理，异常路径验证通过。

## 存量失败与本次变更

报告分别列出：

| 维度 | 必填内容 |
|------|----------|
| 本次变更验证 | 新增/修改用例的结果及证据 |
| 全量回归 | 通过数、失败数、真实退出码 |
| 存量失败基线 | 变更前已存在失败及依据 |
| 本次新增失败 | 与基线相比新增的失败 |
| 阻塞与未执行 | 原因、责任人和后续动作 |

不得把存量失败写成“全量测试通过”。可写“本次变更验证 PASS；全量回归 FAIL（含已登记存量失败）”，最终是否允许交付由既定门禁或人工审批决定。

## 报告格式

生成 `docs/reports/quality-gate-NNN.md`：

```markdown
# 质量门禁报告 quality-gate-001

| 关卡 | 验证方式 | 命令/步骤 | 退出码 | 状态 | 证据/理由 |
|------|----------|-----------|--------|------|-----------|
| 编译 | AUTO | `[project-check-command]` | 0 | PASS | 0 error |
| 事务 | AUTO | 无数据库写入 | — | N/A | 本模块仅查询 |

## 总体裁定：PASS / FAIL / BLOCKED
## 本次新增失败：0
## 全量回归：按实际计数填写，不得四舍五入成全绿
```

## 总体裁定

- `PASS`：所有适用项均 PASS，无 FAIL/BLOCKED/NOT_RUN；N/A 有理由，WARN 有非阻断依据。
- `FAIL`：任一检查 FAIL。
- `BLOCKED`：无已确认失败，但存在 BLOCKED/NOT_RUN，无法形成完整结论。

## 自动一致性校验

项目根目录执行（Python 3.9+，无第三方依赖）：

```bash
# 经验索引路径、重复编号和重复文件
python -I .skills/quality-gate/scripts/workflow_check.py learning --root .

# 单个报告：非零失败却 PASS、总体 PASS 与 FAIL/BLOCKED/NOT_RUN 冲突、N/A 无理由
python -I .skills/quality-gate/scripts/workflow_check.py report docs/reports/quality-gate-001.md

# 全量结构检查：learning + docs/reports + AC 矩阵 + 敏感字面量
python -I .skills/quality-gate/scripts/workflow_check.py all --root .
```

退出码：`0=通过`、`1=校验违规`、`2=输入或用法错误`。该工具只补充结构一致性检查，不替代真实编译、测试、代码审查或人工验收。未生成报告时不把“没有报告”解释为质量通过。

FAIL 可触发 `/loop`；BLOCKED 先解除环境、权限或依赖阻塞，不得通过反复修复代码掩盖。
