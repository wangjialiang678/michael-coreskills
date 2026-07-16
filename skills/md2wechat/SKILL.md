---
name: md2wechat
description: "Convert Markdown to WeChat Official Account HTML (排版). AI themed mode by default (generates inline-style HTML to paste into the WeChat editor); API mode uploads drafts when WECHAT_APPID is configured. Bundled helpers: AI trace removal (humanizer), image generation. Use ONLY for formatting/converting a finished article to WeChat HTML, previewing themes, or uploading drafts. NOT for writing or drafting article content — use michael-wechat (Michael 个人声音) or superbrain-wechat (超脑机构声音); NOT for deciding where to save/move the finished files — use wechat-article-router; NOT for searching or downloading existing WeChat articles — use wechat-article-extractor."
---

# MD to WeChat

Converts Markdown to WeChat Official Account HTML. Two tiers:

## Architecture: Two-Tier Design

### Tier 1: AI 生成模式（无需任何配置，默认）
Claude 直接读取 theme JSON 配置，生成内联样式 HTML 文件。**不依赖二进制工具，不需要 WECHAT_APPID。**
- 输出：`.html` 文件，用户可直接复制粘贴到微信公众号编辑器
- 适用：所有转换和预览场景

### Tier 2: API 上传模式（需要 APPID）
通过二进制工具直接上传草稿到微信公众号后台。需要配置 `WECHAT_APPID` + `WECHAT_SECRET`。
- 适用：批量发布、自动化上传场景

**决策逻辑：**
1. 用户要求"上传草稿"/"发布到公众号"/"--draft" → 检查 APPID，有则用 Tier 2，无则提示配置
2. 其他所有场景（转换、预览、生成 HTML）→ 始终用 Tier 1，不调用二进制

**Default**: Use AI mode with `clean-minimal` theme unless user specifies otherwise. For premium themes, always read the JSON config from `references/theme-configs/` first.

## Quick Start

**AI 生成（默认，无需配置）：**
1. 读取 Markdown 源文件
2. 读取 `references/theme-configs/{theme}.json` 获取样式配置
3. 按 `references/html-guide.md` 规范生成内联样式 HTML
4. 保存为 `.html` 文件（与源文件同目录，或用户指定路径）
5. 提示用户：打开 HTML → 全选复制 → 粘贴到微信编辑器

**上传草稿（需要 APPID）：**
```bash
# Upload to WeChat draft (requires WECHAT_APPID + WECHAT_SECRET)
bash skill/md2wechat/scripts/run.sh convert article.md --draft --cover cover.jpg
```

## Natural Language Usage

Users can request in plain language:

**Conversion:**
- "Convert article.md to WeChat format"
- "Use ocean-calm theme for this article"

**Writing:**
- "Write an article about productivity using Dan Koe style"
- "Polish my article with a more engaging tone"

**Image Generation:**
- "Generate a cover image for my article"
- "Add a product concept image at the beginning"

**AI Trace Removal:**
- "Remove AI traces from article.md"
- "Humanize this text"

## Workflow (Tier 1 - AI 生成)

1. **Analyze** - Read markdown, extract title/author/images
2. **Load Theme** - Read `references/theme-configs/{theme}.json`，获取完整样式参数
3. **Convert** - 按 theme JSON 和 `references/html-guide.md` 生成内联样式 HTML
4. **Handle Images** - 本地/在线图片保留原始 URL（用户粘贴后需手动替换为微信图片）；AI 生成图片需 IMAGE_API_KEY
5. **Output** - 保存为 `.html` 文件。告知用户：用浏览器打开 → Ctrl/Cmd+A 全选 → Ctrl/Cmd+C 复制 → 粘贴到微信编辑器

## Workflow (Tier 2 - API 上传，需 APPID)

1. **Analyze** - Read markdown, extract title/author/images
2. **Convert** - Generate HTML with inline CSS (via binary or AI)
3. **Process Images** - Upload to WeChat CDN (local/online/AI-generated)
4. **Upload** - Push to WeChat draft box via API

## Themes

### 高端主题（推荐，新增）

| Theme | Style | Best For |
|-------|-------|----------|
| `clean-minimal` | **纯净极简，零页边距零装饰（默认）** | 通用，追求干净排版 |
| `editorial-minimal` | 极简大气，国际杂志感 | 深度思考、商业分析 |
| `warm-humanist` | 暖棕人文，有温度 | 生活随笔、读书笔记 |
| `tech-slate` | 冷静石板蓝，专业 | 技术文章、AI 分析 |
| `brand-accent` | 单品牌色贯穿（可配色） | 品牌宣传、企业通讯 |
| `night-ink` | 墨夜深色，高级感 | 编程、创作者内容 |

**使用高端主题时**：必须先读取 `references/theme-configs/{theme-name}.json`，严格按照 JSON 中的 CSS 数值生成内联样式，不得自由发挥。

### 经典主题

| Mode | Theme | Style |
|------|-------|-------|
| AI | autumn-warm | Warm, emotional, literary |
| AI | spring-fresh | Fresh, natural, vibrant |
| AI | ocean-calm | Professional, rational |
| API | default | Clean, standard |
| API | bytedance/apple/sports/chinese/cyber | Various styles |

## Image Processing

Three image types supported:

| Type | Syntax | Example |
|------|--------|---------|
| Local | `![alt](./path.jpg)` | Upload to WeChat |
| Online | `![alt](https://...)` | Download then upload |
| AI Generate | `![alt](__generate:prompt__)` | Generate via AI |

Commands:
```bash
# Upload local image
bash skill/md2wechat/scripts/run.sh upload_image photo.jpg

# Generate AI image (requires IMAGE_API_KEY)
bash skill/md2wechat/scripts/run.sh generate_image "prompt"

# Generate cover (16:9 recommended)
bash skill/md2wechat/scripts/run.sh generate_image --size 2560x1440 "prompt"
```

## Writing Assistant

```bash
# Write with Dan Koe style (default)
bash skill/md2wechat/scripts/run.sh write --style dan-koe

# Remove AI writing traces
bash skill/md2wechat/scripts/run.sh humanize article.md
```

Available style: **Dan Koe** - profound, sharp, grounded.

## Configuration

### Tier 1（AI 生成）：零配置即可使用
无需任何环境变量或配置文件。Claude 直接生成 HTML。

### Tier 2（API 上传）：需要以下配置

| Variable | Description |
|----------|-------------|
| `WECHAT_APPID` | WeChat Official Account AppID |
| `WECHAT_SECRET` | WeChat API Secret |

### Optional

| Variable | Description |
|----------|-------------|
| `IMAGE_API_KEY` | For AI image generation |
| `IMAGE_API_BASE` | Image API base URL |

**获取 AppID/Secret：**
- [微信开发者平台](https://developers.weixin.qq.com/)（推荐）→ 我的业务 → 公众号/服务号 → 详情页
- [微信公众平台](https://mp.weixin.qq.com/)（传统）→ 设置与开发 → 基本配置

Config files: `./md2wechat.yaml` (project) or `~/.config/md2wechat/config.yaml` (global)

## Error Handling

| Error | Action |
|-------|--------|
| No WECHAT_APPID | **正常运行 Tier 1**：AI 生成 HTML 文件，用户手动复制粘贴 |
| Image upload fails | 保留原始图片 URL，提示用户手动替换 |
| WeChat API fails | 回退到 Tier 1，输出 HTML 文件 |
| IP not in whitelist | Add IP at WeChat backend (see [troubleshooting](references/troubleshooting.md)) |
| Content size limit (45002) | Shorten article or split into parts |

## References

- [Style Themes](references/themes.md) - AI theme prompts
- [HTML Guide](references/html-guide.md) - WeChat HTML constraints
- [Image Syntax](references/image-syntax.md) - Image generation details
- [Writing Guide](references/writing-guide.md) - Writing assistant
- [Humanizer](references/humanizer.md) - AI trace removal
- [WeChat API](references/wechat-api.md) - API reference

## CLI Reference

### Tier 1 操作（无需 APPID，Claude 直接执行）
- 读取 Markdown → 读取 theme JSON → 生成内联样式 HTML → 保存为 `.html` 文件
- 写作助手、AI 痕迹去除（humanize）
- 所有主题转换和预览

### Tier 2 操作（需要 APPID，通过二进制工具）
```bash
# Upload to WeChat draft (requires WECHAT_APPID + WECHAT_SECRET)
bash skill/md2wechat/scripts/run.sh convert <file> --draft [--cover <img>]

# Upload image to WeChat CDN
bash skill/md2wechat/scripts/run.sh upload_image <file>

# Config
bash skill/md2wechat/scripts/run.sh config init|show
```
