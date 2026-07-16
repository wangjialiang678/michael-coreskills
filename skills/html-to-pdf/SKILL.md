---
name: html-to-pdf
description: 把 HTML 文件/网页转成 PDF，保真 CSS 与配色。两种模式——① 单页连续长图 PDF（无分页、无中间留白，适合飞书/手机查看转发）② A4 分页 PDF（适合打印）。用 Playwright 驱动本机 Chrome 渲染。触发词：HTML 转 PDF、网页转 PDF、网页转长图、单页连续 PDF、长图 PDF、html to pdf、连续 PDF、把这个 HTML 导出 PDF。不要用于 Markdown→PDF（用 md-convert）或 markdown 出版排版/分页报告（用 gstack-make-pdf）。
---

# HTML → PDF

把一个 HTML 文件渲染成 PDF。核心价值是**单页连续长图 PDF**：页高自动等于内容总高，从头到尾一气呵成，没有任何中间分页和留白——特别适合在飞书、微信、手机上查看与转发。

## 何时用 / 不用

- ✅ 用：手里已有一个 HTML（报告、复盘、落地页、海报、长图文），要导出成 PDF 发给人或存档。
- ✅ 用：要"长图式"PDF（无分页）或标准 A4 打印版。
- ❌ 不用：源文件是 Markdown → 用 `md-convert`（pandoc/XeLaTeX）或 `gstack-make-pdf`（Paged.js 出版排版）。
- ❌ 不用：要操作/合并/拆分已有 PDF → 用内置 `pdf` skill。

## 依赖

- Python 的 `playwright` 已安装（`python3 -c "import playwright"` 不报错即可）。
- **无需** `playwright install`：脚本优先用系统已装的 Chrome/Chromium/Edge（`executable_path`）。仅当系统无浏览器时才需 `playwright install chromium`。

## 用法

脚本在 `scripts/html2pdf.py`（相对本 skill 目录）。

```bash
# 单页连续长图（默认，推荐发飞书/手机看）
python3 scripts/html2pdf.py 输入.html 输出.pdf

# A4 分页版（打印用）
python3 scripts/html2pdf.py 输入.html 输出.pdf --mode a4

# 调页宽 / 清晰度
python3 scripts/html2pdf.py in.html out.pdf --width 820 --scale 2
```

参数：`--mode continuous|a4`（默认 continuous）、`--width`（连续模式页宽 px，默认 800）、`--scale`（清晰度，默认 2）、`--margin`（A4 页边距，默认 14mm）。

## ⚠️ 关键坑：`@page{size:A4}` 会让"连续模式"失效

如果源 HTML 的 CSS 里写了 `@page { size: A4 }`，它会**覆盖**自定义页高，导致即便指定了超大页高，PDF 仍按 A4 分页（症状：mdls 显示 PageHeight≈842pt、多页）。

- 本脚本 continuous 模式已自动注入 `@page{size:auto;margin:0}` 中和它，通常无需手动处理。
- 若仍异常，直接在源 HTML 里删掉 `@page{size:...}` 规则；A4 的页边距交给脚本 `--margin` 处理。

## 让 PDF 更好看（写源 HTML 时）

- 配色保真：在 CSS 顶部加 `html{-webkit-print-color-adjust:exact; print-color-adjust:exact;}`，否则背景色/底纹在 PDF 里可能丢失。
- 自包含：CSS 内联进 `<style>`，避免外链资源（PDF 渲染时网络不稳）。
- 中文字体（macOS 本机可用）：正文 `"PingFang SC"`，标题可用宋体 `"Songti SC"`；脚本会等 `document.fonts.ready` 再渲染。
- 连续模式用 `screen` 媒体渲染，所以 `@media screen` 的样式生效、`@media print` 不生效；A4 模式相反。
- 小卡片/引用块加 `page-break-inside:avoid`（仅 A4 模式有意义）；连续模式天然无分页，无需考虑断页。

## 验证产物

- 页数：`python3 -c "import re;d=open('out.pdf','rb').read();print(len(re.findall(rb'/Type\s*/Page[^s]',d)))"`（连续模式应为 1）。
- 视觉：用 Read 工具读取该 PDF（单页连续版会渲染成一张长图）确认版式、配色、字体正常。
