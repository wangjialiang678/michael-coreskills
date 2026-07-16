<!--
  用途：微信公众号 HTML 排版设计原则参考文档
  目标读者：Claude AI，在生成微信公众号 HTML 时遵照执行
  维护：每次积累新的排版经验后更新
  最后更新：2026-03-23
-->

# 微信公众号排版设计原则

## 核心理念

**高级感 = 极简 + 留白 + 克制**

装饰越少越高级。靠排版节奏传递品质感，而非堆砌样式。
头部账号（十点读书、深夜发媸）的共同特征：少样式、多留白。

---

## 一、排版黄金参数

| 元素 | 字号 | 颜色 | 其他 |
|------|------|------|------|
| 正文 `<p>` | 15px | #3f3f3f | line-height: 1.75; letter-spacing: 1px; text-align: justify |
| H1 标题 | 20px | #1a1a1a | font-weight: bold |
| H2 标题 | 17px | #262626 | font-weight: bold |
| 注释 / 图注 | 12px | #a5a5a5 | text-align: center |
| 加粗文字 | 继承 | 品牌色或 #1a1a1a | 全文占比 ≤ 5% |

**间距规范**

- 段落间距：`margin-bottom: 1.2em`
- 标题前留白：`margin-top: 2em`（H1）/ `margin-top: 1.8em`（H2）
- 页面容器边距：`padding: 0 16px`
- 图片上下边距：`margin: 24px auto` 至 `margin: 32px auto`

**字体栈**

```
font-family: -apple-system, "PingFang SC", "Hiragino Sans GB", "Microsoft YaHei UI", sans-serif;
```

---

## 二、配色原则

- 全文颜色种类 **≤ 3 种**
- 正文禁用纯黑 `#000`，用 `#3f3f3f` 或 `#4a4a4a`
- 品牌色仅用于：标题装饰、强调文字、引用边框
- 背景用纯白 `#ffffff` 或极浅灰 `#f9f9f9`，不用彩色背景
- 莫兰迪低饱和色系（雾霾蓝、灰豆沙、浅烟紫）是安全选择

---

## 三、移动端硬约束（不可违反）

**必须做**

- 所有 CSS 以内联 `style=""` 属性写入，不使用 `<style>` 标签
- 每个 `<p>` 显式声明 `color`（微信客户端会重置颜色继承）
- 用 `<div>` 容器承载背景色（`<body>` 样式会被剥离）
- 单列布局

**禁止使用**

- `flexbox`、`grid`
- `position: fixed` / `position: absolute`
- CSS 变量（`var(--xxx)`）
- 伪元素（`::before`、`::after`）
- `@media` 查询
- `<style>` 标签、JavaScript
- 外链图片（微信不显示，必须上传素材库）
- 左右分栏布局

**可以使用**

- `border-radius`、`box-shadow`、`border`
- `background-color`、`display: inline-block`
- `max-width: 100%`（图片响应式）

---

## 四、元素设计规范

### 标题装饰（三选一，全文统一）

```html
<!-- 方案 A：左边框 -->
<h2 style="font-size:17px;font-weight:bold;color:#262626;
  border-left:4px solid #品牌色;padding-left:12px;margin-top:1.8em;">
  标题文字
</h2>

<!-- 方案 B：底部下划线（inline-block） -->
<h2 style="font-size:17px;font-weight:bold;color:#262626;
  display:inline-block;border-bottom:2px solid #品牌色;
  padding-bottom:4px;margin-top:1.8em;">
  标题文字
</h2>

<!-- 方案 C：无装饰（靠字号和留白区分层级） -->
<h2 style="font-size:17px;font-weight:bold;color:#262626;margin-top:1.8em;">
  标题文字
</h2>
```

### 引用块

```html
<blockquote style="border-left:3px solid #品牌色;background:#f7f7f7;
  padding:14px 16px;margin:1.2em 0;
  color:#666;font-size:14px;line-height:1.75;">
  引用内容
</blockquote>
```

### 分隔线（三选一）

```html
<!-- 居中三点 -->
<p style="text-align:center;color:#ccc;letter-spacing:8px;margin:2em 0;">···</p>

<!-- 细线 -->
<hr style="border:none;border-top:1px solid #e8e8e8;margin:2em 0;">

<!-- 居中菱形 -->
<p style="text-align:center;color:#ccc;margin:2em 0;">◆</p>
```

### 图片

```html
<img src="..." style="max-width:100%;display:block;margin:28px auto;border-radius:4px;">
<!-- 图注 -->
<p style="text-align:center;font-size:12px;color:#a5a5a5;margin-top:-16px;margin-bottom:28px;">
  图注文字
</p>
```

---

## 五、"低级感"反模式（避免）

| 反模式 | 替代方案 |
|--------|----------|
| 正文用纯黑 `#000` | 改用 `#3f3f3f` |
| 大量红色强调 | 仅用品牌色，且节制 |
| 多种风格图片混搭 | 统一视觉风格 |
| emoji 超过 3 个 | 删减至必要 |
| 密集无间距长文本 | 拆段 + 增加 margin |
| 渐变彩色文字 | 禁用 |
| 卡通/手写风装饰边框 | 改用简洁几何边框或无装饰 |
| 超过 3 种颜色 | 收敛配色方案 |

---

## 六、整体结构模板

```html
<div style="font-family:-apple-system,'PingFang SC','Hiragino Sans GB',
  'Microsoft YaHei UI',sans-serif;
  max-width:680px;margin:0 auto;padding:0 16px;
  background:#ffffff;color:#3f3f3f;">

  <!-- 正文段落 -->
  <p style="font-size:15px;color:#3f3f3f;line-height:1.75;
    letter-spacing:1px;text-align:justify;margin-bottom:1.2em;">
    段落内容
  </p>

</div>
```

> 每个 `<p>` 必须显式写 `color:#3f3f3f`，不能依赖继承。
