---
name: convert-documents
description: 自动将 docs/input/ 下的 Word/PDF/TXT 需求文档转换为 Markdown。触发场景：流水线阶段零、用户说"转换文档"、"转MD"、docs/input/ 下有 .doc/.docx/.pdf 文件需要处理时使用。
metadata:
  short-description: Word/PDF → Markdown 自动转换
---

# convert-documents — 需求文档自动转换

> 阶段零技能。将 `docs/input/` 下所有非 Markdown 文档自动转换为 Markdown。

## 前置：安装 anydoc

```bash
# 安装 anydoc（优先推荐，支持 25+ 格式转 Markdown）
npx skills add firecrawl/anydoc
```

> anydoc 是基于 firecrawl 的文档转换 MCP 工具，支持 PDF/Word/PPT/Excel/HTML 等 25+ 格式转 Markdown，效果优于 pandoc 和 markitdown。

## 执行步骤

1. **扫描** `docs/input/` 目录（不含 `converted/` 子目录）下所有文件
2. **按格式转换**（优先使用 anydoc，降级到 pandoc/markitdown）：

| 格式 | 首选工具 | 降级方案 | 命令 |
|------|----------|----------|------|
| `.md` | 无需转换 | — | 跳过 |
| `.doc` / `.docx` | anydoc | pandoc / mammoth | anydoc `input.docx` → `converted/output.md` 或 `pandoc input.docx -o converted/output.md --extract-media=converted/media/` |
| `.pdf` | anydoc | pymupdf / pandoc | anydoc `input.pdf` → `converted/output.md` 或 `pandoc input.pdf -o converted/output.md` |
| `.ppt` / `.pptx` | anydoc | markitdown / pandoc | anydoc `input.pptx` → `converted/output.md` |
| `.xls` / `.xlsx` | anydoc | markitdown / openpyxl | anydoc `input.xlsx` → `converted/output.md` |
| `.txt` | 直接复制 | — | 重命名为 `.md` |
| 其他 | anydoc | markitdown | anydoc 支持大多数文档格式 |

3. **存入** `docs/input/converted/` 目录
4. **图片提取**到 `docs/input/converted/media/`
5. **生成转换清单**写入 `docs/input/converted/CONVERSION_LOG.md`

## 转换后验证

- 转换后的 `.md` 文件是否非空
- 是否有图片丢失
- 中文是否乱码

发现问题记录到 `CONVERSION_LOG.md` 警告部分，不阻断流程但提示人工检查。

## CONVERSION_LOG.md 格式

```markdown
# 文档转换清单

| 原始文件 | 格式 | 转换后文件 | 图片数 | 状态 |
|----------|------|------------|--------|------|
| prd-backend.docx | docx | prd-backend.md | 3 | ✅ 成功 |
| prd-app.pdf | pdf | prd-app.md | 0 | ✅ 成功 |
| prd-pc.md | md | — | — | ⏭️ 跳过 |

## 警告
（如有问题在此列出）
```

## 支持的格式

| 格式 | 首选工具 | 降级方案 | 说明 |
|------|----------|----------|------|
| `.md` | 无需转换 | — | 直接跳过 |
| `.doc` / `.docx` | anydoc | pandoc / mammoth | Word 文档 |
| `.pdf` | anydoc | pymupdf / pandoc | PDF 文档 |
| `.txt` | 直接复制 | — | 重命名为 `.md` |
| `.ppt` / `.pptx` | anydoc | markitdown / pandoc | PPT 演示文稿 |
| `.xls` / `.xlsx` | anydoc | markitdown / openpyxl | Excel 表格 |
| `.html` | anydoc | pandoc | HTML 页面 |
| 其他 | anydoc | markitdown | anydoc/markitdown 支持 25+ 格式 |

## 工具优先级与降级方案

```
anydoc（首选） → pandoc（降级1） → mammoth/markitdown/pymupdf（降级2） → AI 直接读取（兜底）
```

### anydoc 不可用时的降级方案

1. 尝试 `pandoc` 转换 Word/PDF
2. 尝试 `npx mammoth --output-format=markdown` 转换 Word
3. 尝试 Python `pymupdf` 转换 PDF
4. 尝试 `npx markitdown` 转换 PPT/Excel 等 25+ 格式
5. 如都不可用，提示安装命令，将原文件保留在 `docs/input/`，AI 直接读取

## 与经验库联动

- 读取 `docs/learning/LEARNING.md`，确认相关路径存在，优先加载最相关的 3 条、最多 5 条
- 转换中发现可复用问题时去重更新项目经验；通用候选脱敏、验证后按 `../references/learning-mechanism.md` 晋升

## 完成后

自动进入阶段一（`requirement` 技能）。
