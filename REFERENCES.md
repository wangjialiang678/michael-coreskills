# REFERENCES — 上游 skill（链接，不 vendor）

这些 skill 我也在用，但它们是**上游/官方内容**——本仓库只放链接和我的用法，不重分发它们的内容（版权 + 保持与上游同步）。装的时候从上游取。

## Anthropic 官方 skill（随 Claude 分发）
上游：https://github.com/anthropics/skills

| Skill | 用途 | 我的用法备注 |
|---|---|---|
| `pptx` | .pptx 底层工程（html2pptx / python-pptx / OOXML） | 配 `ppt-workflow` 用；PPT 图片用 img+object-fit 不用 div 背景图，避免拉伸变形 |
| `docx` | Word 文档创建/编辑（修订、批注） | — |
| `pdf` | PDF 提取/生成/合并/拆分/表单 | — |
| `xlsx` | 电子表格创建/编辑/公式/可视化 | — |
| `frontend-design` | 高质感前端 UI（去 AI 味） | 做网页/组件/海报前先读 |

> 注：这几个通常已随 Claude Code / Claude 内置。其他平台从上游仓库取，或用该平台自带的等价 skill。

## 社区 / 第三方工具类
| Skill | 用途 | 上游 |
|---|---|---|
| `nano-banana` | Gemini 3 Pro Image（Nano Banana Pro）图像生成/编辑/合成 | 依赖 Google Gemini API；参见 https://ai.google.dev/gemini-api/docs/image-generation |

## 我的原创 skill 依赖的外部工具（工具在上游，skill 是我写的用法，放在 skills/ 里）
| 我的 skill | 依赖的上游工具 |
|---|---|
| `wechat-article-extractor` | 微信文章转 md 工具 https://github.com/jackwener/wechat-article-to-markdown ＋ Camoufox 反检测浏览器 |
| `codex-worker` | OpenAI Codex CLI https://github.com/openai/codex ＋ tcd 驱动 |
| `lark-*`（18 个） | lark-cli（飞书 CLI 工具）——skills/ 里是我为它写的使用规则 |
| `md-convert` | pandoc + XeLaTeX |
| `pptx`(上游) / `html-to-pdf` | LibreOffice / Playwright(Chromium) |
