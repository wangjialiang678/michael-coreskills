# 微信公众号主题风格指南

## 主题概览

本项目支持多种主题风格，涵盖 AI 生成模式和 API 模式。

### AI 模式主题（推荐）

| 主题 | 命令参数 | 风格描述 | 适合内容 |
|------|----------|----------|----------|
| 🟠 **秋日暖光** | `--theme autumn-warm` | 温暖治愈，橙色调，文艺美学 | 情感故事、生活随笔 |
| 🟢 **春日清新** | `--theme spring-fresh` | 清新自然，绿色调，生机盎然 | 旅行日记、自然主题 |
| 🔵 **深海静谧** | `--theme ocean-calm` | 深邃冷静，蓝色调，理性专业 | 技术文章、商业分析 |
| ⚪ **自定义** | `--theme custom` | 使用自定义提示词 | 特殊需求 |

### API 模式主题

| 主题 | 命令参数 | 风格描述 | 适合内容 |
|------|----------|----------|----------|
| **default** | `--mode api` 或默认 | 默认主题，简洁专业 | 通用内容 |
| **bytedance** | `--theme bytedance` | 字节跳动风格 | 科技资讯 |
| **apple** | `--theme apple` | Apple 极简风格 | 产品评测 |
| **sports** | `--theme sports` | 运动活力风格 | 体育内容 |
| **chinese** | `--theme chinese` | 中国传统文化风格 | 文化文章 |
| **cyber** | `--theme cyber` | 赛博朋克风格 | 前沿科技 |

---

## AI 主题详情

### 主题 1: autumn-warm（秋日暖光）

#### 整体感觉
温暖治愈、橙色调、文艺美学，适合情感表达和生活方式内容。

#### 配色方案
```css
主背景: #faf9f5 (暖白)
文字色: #4a413d (深褐灰)
主强调色: #d97758 (秋日暖橙)
副强调色: #c06b4d (橙红)
引用背景: #fef4e7 (淡橙)
```

#### 设计特点
- 卡片式布局，米白方格纹理
- 圆角 18px，柔和阴影
- 标题使用 ▶ 符号 + 暖橙文字
- 引用块带内阴影和暖橙左边框

#### 提示词关键词
```
温暖治愈、秋日暖光、橙色调、文艺美学、卡片布局、柔和光效
```

#### 生成指令示例
```
使用秋日暖光主题生成微信公众号 HTML：
- 暖白背景 #faf9f5，深褐灰文字 #4a413d
- 主强调色 #d97758（秋日暖橙）
- 卡片式布局，圆角 18px
- 标题使用 ▶ 符号
- 所有 CSS 必须内联（style 属性）
- 图片使用占位符 <!-- IMG:index -->
```

---

### 主题 2: spring-fresh（春日清新）

#### 整体感觉
清新自然、绿色调、生机盎然，适合户外和自然主题。

#### 配色方案
```css
主背景: #f5f8f5 (淡绿)
文字色: #3d4a3d (深绿灰)
主强调色: #6b9b7a (春日嫩绿)
副强调色: #4a8058 (草地翠绿)
引用背景: #e8f0e8 (淡绿)
```

#### 设计特点
- 清新点状纹理背景
- 圆角 16px，清新阴影
- 标题使用 ❀ 符号 + 绿色文字
- 引用块带清新绿色调

#### 提示词关键词
```
清新自然、春日花园、绿色调、生机盎然、点状纹理、清新阴影
```

#### 生成指令示例
```
使用春日清新主题生成微信公众号 HTML：
- 淡绿背景 #f5f8f5，深绿灰文字 #3d4a3d
- 主强调色 #6b9b7a（春日嫩绿）
- 清新点状纹理背景
- 标题使用 ❀ 符号
- 所有 CSS 必须内联
- 图片使用占位符 <!-- IMG:index -->
```

---

### 主题 3: ocean-calm（深海静谧）

#### 整体感觉
深邃冷静、蓝色调、理性专业，适合技术和商业内容。

#### 配色方案
```css
主背景: #f0f4f8 (淡蓝)
文字色: #3a4150 (深蓝灰)
主强调色: #4a7c9b (深海蔚蓝)
副强调色: #3d6a8a (静谧石蓝)
引用背景: #e8f0f8 (淡蓝)
```

#### 设计特点
- 淡蓝网格纹理背景
- 圆角 14px，深邃阴影
- 标题使用 ◆ 符号 + 蓝色文字
- 引用块带静谧蓝色调

#### 提示词关键词
```
深海静谧、理性专业、蓝色调、网格纹理、深邃蓝调、清晰层次
```

#### 生成指令示例
```
使用深海静谧主题生成微信公众号 HTML：
- 淡蓝背景 #f0f4f8，深蓝灰文字 #3a4150
- 主强调色 #4a7c9b（深海蔚蓝）
- 淡蓝网格纹理背景
- 标题使用 ◆ 符号
- 所有 CSS 必须内联
- 图片使用占位符 <!-- IMG:index -->
```

---

### 主题 4: custom（自定义）

#### 用途
允许用户提供自定义提示词，实现完全个性化的排版风格。

#### 使用方法
```bash
md2wechat convert article.md --mode ai --custom-prompt "你的自定义提示词"
```

#### 自定义提示词模板
```
请将以下 Markdown 转换为微信公众号 HTML：

配色要求：
- 主色：#your_color
- 副色：#your_color
- 背景：#your_color

字体要求：
- 字号：16px
- 行高：1.8
- 字体：系统默认无衬线

技术要求：
1. 所有 CSS 必须内联（style 属性）
2. 使用安全的 HTML 标签
3. 图片使用占位符 <!-- IMG:index -->
4. 不使用外部样式表

请转换以下 Markdown内容：
```

---

## API 模式主题

### 主题: default（默认）

#### 说明
调用 [md2wechat.cn](https://md2wechat.cn) API 进行快速转换。

#### 特点
- 响应速度快（秒级）
- 样式稳定规范
- 无需 AI 调用

#### 使用方法
```bash
# 默认就是 API 模式
md2wechat convert article.md

# 或显式指定
md2wechat convert article.md --mode api
```

---

## 通用技术规范（所有 AI 主题）

### 容器结构（关键）
```html
<!-- 必须在 body 后立即创建主容器 -->
<div style="background-color: #xxx; padding: 0; letter-spacing: 0.5px;">
  <!-- 所有内容放在这里 -->
</div>
```

### 卡片结构
```html
<section style="max-width: 800px; padding: 25px; background: #fff; border-radius: 16px;">
  <!-- 内容 -->
</section>
```

### 安全 HTML 标签
```html
section, p, span, strong, em, u, a, h1-h6, ul, ol, li,
blockquote, pre, code, table, thead, tbody, tr, th, td,
img, br, hr
```

### 图片占位符格式
```html
<!-- IMG:0 -->
<!-- IMG:1 -->
<!-- IMG:2 -->
```

---

## 主题选择建议

| 内容类型 | 推荐主题 | 理由 |
|----------|----------|------|
| 情感故事、生活随笔 | autumn-warm | 温暖色调营造情感氛围 |
| 旅行日记、自然主题 | spring-fresh | 清新绿色契合自然主题 |
| 技术文章、商业分析 | ocean-calm | 专业蓝色调传达可信感 |
| 快速发布 | API 模式 | 秒级响应，稳定可靠 |
| 品牌定制内容 | custom | 完全自定义风格 |

---

## 在 Claude Code 中使用

### 方法 1: 通过 md2wechat 命令
```bash
# 在 Claude Code 中直接调用
md2wechat convert article.md --mode ai --theme autumn-warm --preview
```

### 方法 2: 通过 Skill
在 Claude Code 中直接说：
```
请用秋日暖光主题将 article.md 转换为微信公众号格式
```

---

## 内置主题

主题样式已内置在程序中，通过 `--theme` 参数选择：

**AI 主题（原有）：**
- `autumn-warm` - 秋日暖光
- `spring-fresh` - 春日清新
- `ocean-calm` - 深海静谧
- `custom` - 自定义（需提供 prompt）

**AI 高端主题（新增，推荐）：**
- `clean-minimal` - 纯净极简（零页边距零装饰）
- `editorial-minimal` - 编辑极简（默认推荐）
- `warm-humanist` - 暖调人文
- `tech-slate` - 科技石板
- `brand-accent` - 品牌强调（可配色）
- `night-ink` - 墨夜深色

**API 主题：**
- `default` - 默认主题
- `bytedance` - 字节跳动风格
- `apple` - Apple 极简风格
- `sports` - 运动活力风格
- `chinese` - 中国传统文化风格
- `cyber` - 赛博朋克风格

---

## 高端主题详情（新增）

### 通用设计基准（所有高端主题共享）

所有高端主题遵循以下行业最佳实践参数：

```
正文字号: 15px
正文行高: 1.75
正文字色: 深灰系（非纯黑，各主题略有差异）
字间距: 0.5-1px
段间距: margin-bottom 1.2em
标题字号: H1 20px / H2 17px
注释字号: 12px
页边距: 0
图片: max-width:100%; display:block; 上下留白 24-32px
字体栈: -apple-system, "PingFang SC", "Hiragino Sans GB", "Microsoft YaHei UI", sans-serif
首行缩进: 无
对齐: 两端对齐（justify）
```

**每个高端主题的完整配置保存在 `references/theme-configs/` 目录的 JSON 文件中。** 生成 HTML 时，Claude 必须读取对应的 JSON 配置文件，严格按照 JSON 中指定的 CSS 数值生成内联样式，不得自由发挥。

### 主题 5: clean-minimal（纯净极简）

#### 整体感觉
零页边距、零装饰、零卡片。只有标题加粗和正文，追求最干净的排版。

#### 配色方案
```css
背景: #ffffff (纯白)
正文色: #3f3f3f (标准深灰)
标题色: #1a1a1a (接近纯黑)
辅助色: #999999 (浅灰)
```

#### 设计要点
- 无外层 padding，无卡片包裹，内容直接铺满
- 标题纯加粗，无任何装饰（无边框、无符号、无背景色）
- H1 22px / H2 18px，仅靠字号和粗细区分层级
- 分隔线用 1px 细线
- 整体氛围：像一篇纯文本笔记，干净到极致

#### 生成指令
```
使用纯净极简主题，读取 references/theme-configs/clean-minimal.json 的所有配置值。
严格按照 JSON 中的数值生成内联 CSS。零页边距，无卡片包裹，无装饰。
标题只用加粗+字号区分，不加任何装饰符号或边框。外层容器 padding 为 0。
所有 CSS 必须内联（style 属性）。图片使用占位符 <!-- IMG:index -->。
```

---

### 主题 6: editorial-minimal（编辑极简）

> 注：原编号主题 5，因插入 clean-minimal 后顺移

#### 整体感觉
极简、大气、国际杂志感。零装饰，纯靠排版节奏和留白传递高级感。

#### 配色方案
```css
背景: #ffffff (纯白)
正文色: #3f3f3f (标准深灰)
标题色: #1a1a1a (接近纯黑)
辅助色: #a5a5a5 (浅灰)
强调色: #d0d0d0 (中灰，极克制)
```

#### 设计要点
- 标题无任何装饰，靠 margin-top: 2.5em 的大留白与正文区分
- 分隔线用居中三点 `···`（letter-spacing: 12px, color: #cccccc）
- 引用块极简：左边框 3px #d0d0d0 + 浅灰背景 #f9f9f9
- 加粗文字仅加深颜色为 #1a1a1a，不加额外色彩
- 整体氛围：像翻开一本高端商业杂志

#### 生成指令
```
使用编辑极简主题，读取 references/theme-configs/editorial-minimal.json 的所有配置值。
严格按照 JSON 中的数值生成内联 CSS。纯白背景，零装饰，靠留白传递高级感。
标题无装饰符号，只用加粗+大间距。分隔线用居中三点 ···。
所有 CSS 必须内联（style 属性）。图片使用占位符 <!-- IMG:index -->。
```

---

### 主题 6: warm-humanist（暖调人文）

#### 整体感觉
温暖、有温度、文艺但不矫情。莫兰迪棕色调。

#### 配色方案
```css
背景: #fdfcfa (微暖白)
正文色: #4a4a4a (暖灰)
标题色: #3d3d3d (深暖灰)
强调色: #b5977a (莫兰迪棕)
引用背景: #faf7f4 (暖米色)
```

#### 设计要点
- 标题左侧 4px #b5977a 竖线 + padding-left 12px
- 分隔线用 1px solid #e8e2dc，两侧留 32px margin
- 引用块左边框 3px #b5977a + 暖米色背景
- 加粗文字使用品牌色 #b5977a
- 整体氛围：咖啡馆里翻阅的生活杂志

#### 生成指令
```
使用暖调人文主题，读取 references/theme-configs/warm-humanist.json 的所有配置值。
严格按照 JSON 中的数值生成内联 CSS。微暖白背景，莫兰迪棕色调。
标题用左侧棕色竖线装饰。分隔线用细线，两侧留margin。
所有 CSS 必须内联（style 属性）。图片使用占位符 <!-- IMG:index -->。
```

---

### 主题 7: tech-slate（科技石板）

#### 整体感觉
冷静、专业、理性。石板蓝灰色调，卡片式布局。

#### 配色方案
```css
外层背景: #f8fafc (冷白)
卡片背景: #ffffff (纯白)
正文色: #374151 (蓝灰)
标题色: #1e293b (深石板)
强调色: #475569 (石板蓝)
引用背景: #f1f5f9 (淡蓝灰)
```

#### 设计要点
- 卡片式布局：白色卡片 + 圆角 6px + box-shadow: 0 2px 8px rgba(0,0,0,0.06)
- 标题用底部下划线 2px #475569 + display:inline-block
- 分隔线用 1px solid #e2e8f0
- 引用块左边框 3px #475569 + 淡蓝灰背景 + 圆角 4px
- 图片带轻微阴影和圆角 6px
- 整体氛围：一份精心排版的技术报告

#### 生成指令
```
使用科技石板主题，读取 references/theme-configs/tech-slate.json 的所有配置值。
严格按照 JSON 中的数值生成内联 CSS。冷白外层背景 + 白色卡片布局。
标题用底部蓝色下划线。卡片有淡阴影和圆角。
所有 CSS 必须内联（style 属性）。图片使用占位符 <!-- IMG:index -->。
```

---

### 主题 8: brand-accent（品牌强调）

#### 整体感觉
克制的品牌感，一种颜色贯穿全文。用户可指定品牌色。

#### 配色方案（默认深蓝，可配置）
```css
背景: #ffffff (纯白)
正文色: #3f3f3f (标准深灰)
标题色: {{brand_color}} (品牌色，默认 #1a56db)
强调色: {{brand_color}}
引用背景: {{brand_color}} 5% 透明度
```

#### 设计要点
- 标题左侧 4px 品牌色竖线 + padding-left 12px + 标题文字为品牌色
- 分隔线用居中菱形 ◆（品牌色）
- 引用块左边框 3px 品牌色 + 品牌色 5% 透明度背景
- 加粗文字使用品牌色
- 用户可通过"用 #FF6600 作为品牌色"来自定义
- 整体氛围：品牌视觉识别手册的延伸

#### 生成指令
```
使用品牌强调主题，读取 references/theme-configs/brand-accent.json 的所有配置值。
将 {{brand_color}} 替换为用户指定的品牌色（默认 #1a56db）。
将 {{brand_color_5pct}} 替换为品牌色的 5% 透明度版本。
标题用左侧品牌色竖线 + 品牌色文字。分隔线用品牌色菱形 ◆。
所有 CSS 必须内联（style 属性）。图片使用占位符 <!-- IMG:index -->。
```

---

### 主题 9: night-ink（墨夜深色）

#### 整体感觉
深邃、高级、创作者圈子。深色背景 + 淡紫点缀。

#### 配色方案
```css
外层背景: #0f172a (深夜蓝黑)
卡片背景: #1e293b (深石板)
正文色: #d1d5db (浅灰白)
标题色: #f3f4f6 (近白)
强调色: #a78bfa (淡紫)
引用背景: #1e293b
```

#### 设计要点
- 卡片式布局：深色卡片 + 圆角 8px + box-shadow: 0 4px 16px rgba(0,0,0,0.3)
- 标题前加 ◈ 符号（#a78bfa + text-shadow 发光效果）
- 分隔线用 1px solid #334155
- 引用块左边框 3px #a78bfa + 深色背景
- 加粗文字使用淡紫色 #a78bfa
- 图片带较重阴影和圆角 8px
- 整体氛围：深夜工作室的创作者笔记

#### 生成指令
```
使用墨夜深色主题，读取 references/theme-configs/night-ink.json 的所有配置值。
严格按照 JSON 中的数值生成内联 CSS。深色背景 + 淡紫点缀。
标题前加 ◈ 符号带发光效果。卡片式布局有较重阴影。
所有 CSS 必须内联（style 属性）。图片使用占位符 <!-- IMG:index -->。
```

---

## 高端主题选择建议

| 内容类型 | 推荐主题 | 理由 |
|----------|----------|------|
| 深度思考、商业分析 | editorial-minimal | 零装饰，内容为王 |
| 生活随笔、读书笔记 | warm-humanist | 温暖有温度 |
| 技术文章、AI 分析 | tech-slate | 专业冷静 |
| 品牌宣传、产品介绍 | brand-accent | 品牌色贯穿 |
| 编程、创作者内容 | night-ink | 深色高级感 |
| 情感故事、生活方式 | autumn-warm | 温暖治愈 |
| 旅行日记、自然主题 | spring-fresh | 清新自然 |
| 快速发布 | API 模式 | 秒级响应 |

---

## 完整主题切换示例

### 编辑极简（深度文章）
```bash
md2wechat convert article.md --mode ai --theme editorial-minimal --preview
```

### 暖调人文（生活随笔）
```bash
md2wechat convert essay.md --mode ai --theme warm-humanist --preview
```

### 科技石板（技术文章）
```bash
md2wechat convert tech-post.md --mode ai --theme tech-slate --preview
```

### 品牌强调（自定义品牌色）
```bash
# 默认深蓝
md2wechat convert brand-post.md --mode ai --theme brand-accent --preview

# 指定品牌色（在 Claude 中直接说"用 #FF6600 作为品牌色"）
```

### 墨夜深色（创作者内容）
```bash
md2wechat convert night-post.md --mode ai --theme night-ink --preview
```

### 秋日暖光（情感故事）
```bash
md2wechat convert story.md --mode ai --theme autumn-warm --preview
```

### 春日清新（旅行日记）
```bash
md2wechat convert travel.md --mode ai --theme spring-fresh --preview
```

### 深海静谧（技术文章）
```bash
md2wechat convert tech-post.md --mode ai --theme ocean-calm --preview
```
