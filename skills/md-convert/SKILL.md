---
name: md-convert
description: "Markdown 文档格式转换。把 MD 转成 Word/DOCX、PDF（pandoc + XeLaTeX，中文友好模板），或反向 DOCX→MD。当用户提到\"md 转 word\"、\"markdown 转 docx\"、\"导出 word\"、\"convert md\"、\"md to pdf\"、\"docx 转 md\"时自动触发。NOT：源文件是 HTML/网页要转 PDF（需保真 CSS 配色、长图 PDF）→ 用 html-to-pdf；操作/合并/拆分已有 PDF → 用内置 pdf skill。"
---

Base directory for this skill: $HOME/.claude/skills/md-convert

# Markdown Document Conversion (md-convert)

Convert Markdown files to DOCX or PDF using pandoc with a styled Chinese-friendly reference template.

## Prerequisites

- **pandoc** (>= 3.0): `brew install pandoc`
- **For PDF output**: XeLaTeX via MacTeX: `brew install --cask mactex-no-gui`

## Reference Template

A pre-configured `reference.docx` is located at the skill base directory. It provides:

- **Fonts**: Arial (Latin) + PingFang SC (Chinese) — cross-platform readable
- **Headings**: Bold, with color scheme (#2C3E50 / #34495E / #4A6785)
- **Tables**: Light gray header shading (#E8EDF2), thin gray borders
- **Quotes**: Indented, italic, gray text
- **Code**: Menlo monospace font

## Commands

### MD → DOCX

```bash
pandoc <input.md> --reference-doc=$HOME/.claude/skills/md-convert/reference.docx -o <output.docx>
```

Output file defaults to the same directory and basename as input if not specified by the user.

### MD → PDF (via XeLaTeX, for Chinese support)

```bash
pandoc <input.md> -o <output.pdf> --pdf-engine=xelatex -V CJKmainfont="PingFang SC" -V mainfont="Arial" -V geometry:margin=2.5cm
```

### DOCX → MD (reverse conversion)

```bash
pandoc <input.docx> -t markdown -o <output.md>
```

### PDF → MD (reverse conversion)

PDF → MD is not supported by pandoc. Suggest using:
- **MinerU** (`pip install magic-pdf`): Best for Chinese PDFs with complex layouts
- **Marker** (`pip install marker-pdf`): Fast, good for English/mixed content

## Natural Language Triggers

Use this skill when the user says:
- "把这个 md 转成 docx / word"
- "markdown 转 word"
- "导出 word / docx"
- "convert md to docx"
- "md to pdf"
- "markdown to pdf"
- "把 docx 转回 markdown"

## Workflow

1. Identify the input file path
2. Determine output format (docx or pdf) from user request
3. Run the appropriate pandoc command
4. Report the output file path and size
5. If the user wants to upload to Feishu, use the `lark-doc-workflow` skill

## Notes

- The reference template only affects DOCX output styling; PDF uses XeLaTeX variables
- For PDF, ensure XeLaTeX is installed (`which xelatex` to check)
- Round-trip (MD → DOCX → MD) preserves all content: headings, tables, lists, bold, emoji, Chinese text
- If the reference template needs updating, unpack it with `unzip`, modify `word/styles.xml`, and repack with `zip`
