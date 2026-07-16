# 模板创建与定制指南

本指南面向想要新增主题或修改已有主题的用户和 Claude AI。

---

## 一、模板系统架构

主题系统由两部分组成，必须同步维护：

```
references/
├── theme-configs/          # JSON 配置文件，每个主题一个文件
│   ├── editorial-minimal.json
│   ├── warm-humanist.json
│   ├── tech-slate.json
│   ├── brand-accent.json
│   └── night-ink.json
└── themes.md               # 每个主题的 prompt 描述，Claude 生成时读取
```

**工作流程：**

1. Claude 收到转换请求，确认主题名称
2. 读取 `theme-configs/{theme-name}.json` 获取所有 CSS 数值
3. 读取 `themes.md` 中对应主题的生成指令段落
4. 严格按照 JSON 数值生成内联 CSS HTML（不得自由发挥数值）
5. Go 二进制处理图片上传和 Playwright 截图预览

**关键约束**：颜色种类控制在 3 种以内（主色、辅色、强调色），避免视觉混乱。

---

## 二、JSON 配置文件格式

每个 JSON 文件包含两个顶层字段：`vars`（CSS 变量）和 `elements`（元素样式规则）。

```json
{
  "name": "theme-id",
  "displayName": "中文展示名",
  "description": "一句话描述，含适用场景",
  "vars": {
    "bg_outer": "#ffffff",
    "bg_card": "#ffffff",
    "text_primary": "#3f3f3f",
    "text_heading": "#1a1a1a",
    "text_secondary": "#a5a5a5",
    "accent": "#d0d0d0",
    "quote_bg": "#f9f9f9",
    "quote_border": "#d0d0d0",
    "divider_color": "#cccccc",
    "border_radius": "0px",
    "font_body": "15px",
    "font_h1": "20px",
    "font_h2": "17px",
    "font_caption": "12px",
    "line_height": "1.75",
    "letter_spacing": "1px",
    "padding_outer": "40px 16px",
    "padding_card": "0",
    "margin_paragraph": "1.2em",
    "margin_heading_top": "2.5em",
    "margin_heading_bottom": "0.8em",
    "margin_image": "32px auto"
  },
  "elements": {
    "heading_decoration": "none",
    "heading_style": "纯文字加粗，无装饰",
    "divider_style": "居中三点：<p style=\"text-align:center;color:#cccccc;\">···</p>",
    "quote_style": "左边框 3px solid #d0d0d0 + 背景 #f9f9f9 + padding 14px 16px",
    "strong_style": "font-weight:bold;color:#1a1a1a",
    "image_style": "max-width:100%;display:block;margin:32px auto;border-radius:0",
    "image_caption": "text-align:center;font-size:12px;color:#a5a5a5;margin-top:8px"
  }
}
```

### 字段说明

| 字段 | 说明 |
|------|------|
| `bg_outer` | 外层背景色（整个页面底色） |
| `bg_card` | 卡片背景色；非卡片布局与 `bg_outer` 相同 |
| `text_primary` | 正文颜色 |
| `text_heading` | 标题颜色 |
| `text_secondary` | 辅助文字（图注、时间戳等） |
| `accent` | 强调色/品牌色，用于边框、装饰符号 |
| `quote_bg` / `quote_border` | 引用块背景色和左边框颜色 |
| `divider_color` | 分隔线颜色 |
| `border_radius` | 圆角（卡片布局用，非卡片设为 `0px`） |
| `font_body/h1/h2/caption` | 正文/一级标题/二级标题/图注字号 |
| `line_height` | 行高（推荐 1.75） |
| `letter_spacing` | 字间距（推荐 0.5-1px） |
| `padding_outer` / `padding_card` | 外层/卡片内边距 |
| `margin_paragraph` | 段落间距（推荐 1.2em） |
| `margin_heading_top/bottom` | 标题上下留白 |
| `margin_image` | 图片上下外边距 |

### heading_decoration 取值

| 值 | 效果 |
|----|------|
| `none` | 无装饰，靠留白区分层次（极简风） |
| `left-border` | 左侧竖线，如 `border-left:4px solid #accent` |
| `underline` | 标题底部下划线 |
| `symbol` | 标题前加符号，如 ▶ ◆ ◈ ❀ |

---

## 三、创建新主题（步骤）

### 第 1 步：复制现有 JSON

选择一个风格接近的主题作为起点：

```bash
cp ~/.claude/skills/md2wechat/references/theme-configs/warm-humanist.json \
   ~/.claude/skills/md2wechat/references/theme-configs/my-theme.json
```

### 第 2 步：修改配色方案

确定 3 种核心颜色，替换 JSON 中的色值：

```
背景色（bg_outer/bg_card）：决定整体氛围，暖白/冷白/深色
正文色（text_primary）：推荐深灰系，避免纯黑 #000000
强调色（accent）：品牌色或点缀色，用于边框、装饰
```

示例——"抹茶清风"配色：

```json
"bg_outer": "#f4f7f2",
"text_primary": "#3d4a3a",
"accent": "#7a9e6f"
```

### 第 3 步：选择标题装饰方式

根据风格定位选择：

- 极简商务 → `"heading_decoration": "none"`，`margin_heading_top` 设为 `2.5em`
- 文艺人文 → `"heading_decoration": "left-border"`，配合强调色
- 技术专业 → `"heading_decoration": "underline"`
- 个性创作 → `"heading_decoration": "symbol"`，选一个符号

### 第 4 步：选择分隔线样式

将选好的 HTML 片段填入 `divider_style`：

```
居中三点（极简）：<p style="text-align:center;letter-spacing:12px;color:#ccc;">···</p>
细横线（通用）：<hr style="border:none;border-top:1px solid #e8e2dc;margin:28px 32px;">
居中符号（有个性）：<p style="text-align:center;color:#accent;font-size:12px;">◆</p>
```

### 第 5 步：保存 JSON 并命名

文件名使用小写短横线格式，与 `name` 字段一致：

```
my-theme.json  →  "name": "my-theme"
```

### 第 6 步：在 themes.md 中添加主题描述

在 `references/themes.md` 的"高端主题详情"部分末尾追加如下结构：

```markdown
### 主题 N: my-theme（主题中文名）

#### 整体感觉
一句话描述气质和适用场景。

#### 配色方案
```css
背景: #f4f7f2
正文色: #3d4a3a
强调色: #7a9e6f
```

#### 设计要点
- 标题xxx
- 分隔线xxx
- 引用块xxx

#### 生成指令
```
使用 my-theme 主题，读取 references/theme-configs/my-theme.json 的所有配置值。
严格按照 JSON 中的数值生成内联 CSS。
所有 CSS 必须内联（style 属性）。图片使用占位符 <!-- IMG:index -->。
```
```

同时在 `themes.md` 顶部的主题概览表格中添加一行。

### 第 7 步：测试验证

```bash
# 用示例文章生成 HTML
md2wechat convert ~/.claude/skills/md2wechat/test/sample.md \
  --mode ai --theme my-theme --preview

# Playwright 截图验证视觉效果
# 检查：颜色是否正确、标题装饰是否显示、分隔线样式是否符合预期
```

---

## 四、从公众号文章复刻排版（进阶）

对于想精确复刻某个公众号视觉风格的场景，参考 53AI 案例的思路：

1. **抓取原文 HTML**：`curl -A "Mozilla/5.0" "文章URL" -o article.html`
2. **AI 提取 CSS 规律**：将 HTML 喂给 Claude，提取颜色、字号、间距、装饰元素的规律
3. **生成 JSON 配置**：将提取的值填入 JSON 模板，形成可复用的主题文件
4. **验证对比**：截图对比原文与生成结果，迭代调整

此方法适合需要与特定账号视觉保持一致的场景（如团队协作、子账号同步）。

---

## 五、品牌色配置（brand-accent 主题）

`brand-accent.json` 使用 `{{变量}}` 占位符，支持运行时替换：

```json
"text_heading": "{{brand_color|#1a56db}}",
"accent": "{{brand_color|#1a56db}}",
"quote_bg": "{{brand_color_5pct|rgba(26,86,219,0.05)}}"
```

**格式说明**：`{{变量名|默认值}}`，竖线后为用户未指定时的回退值。

**使用方式**：用户在对话中直接说明品牌色，Claude 执行替换：

```
用户：用 #FF6600 作为品牌色，转换这篇文章
Claude：读取 brand-accent.json → 将所有 {{brand_color|...}} 替换为 #FF6600
         → 将 {{brand_color_5pct|...}} 替换为 rgba(255,102,0,0.05)
```

如需创建其他支持可配色变量的主题，在 JSON 中使用同样的 `{{变量|默认值}}` 语法，并在 `themes.md` 的生成指令中注明替换规则。
