---
name: lark-doc-download
description: "下载飞书文档到本地文件（图片、视频转存 assets/ 目录，Markdown 中引用自动改为本地相对路径）。支持单篇文档、多篇批量、整个 Wiki 知识空间递归导出。当用户需要下载/保存/导出/爬取飞书文档或知识库内容到本地时使用。触发词：下载飞书文档、保存飞书、导出飞书、爬取飞书、download feishu、download lark doc。NOT for：只想读取文档内容进上下文而不落地文件（用 lark-doc 的 docs +fetch）；管理知识库空间与节点结构（用 lark-wiki）。"
---

# 飞书文档下载（含图片/视频）

**前置条件：** 先阅读 [`../lark-shared/SKILL.md`](../lark-shared/SKILL.md) 了解认证规则。需要 `wiki:node:read` + `docx:document:readonly` scope。

## 核心能力

将飞书文档完整下载到本地：**文档内容 → Markdown** + **图片/视频 → assets/ 目录**，markdown 中的图片引用自动替换为本地相对路径。

## 使用方式

### 脚本路径

```
~/.claude/skills/lark-doc-download/scripts/lark-download.sh
```

### 三种模式

#### 1. 单篇文档下载

```bash
bash ~/.claude/skills/lark-doc-download/scripts/lark-download.sh \
  <输出目录> \
  "https://feishu.cn/docx/ABC123"
```

支持 `docx/` 和 `wiki/` 两种 URL。wiki URL 会自动解析为实际文档 token。

#### 2. 批量下载

```bash
bash ~/.claude/skills/lark-doc-download/scripts/lark-download.sh \
  <输出目录> \
  "https://feishu.cn/docx/AAA" \
  "https://feishu.cn/wiki/BBB" \
  "https://feishu.cn/docx/CCC"
```

串行下载，每个文档间隔 3 秒（避免限流）。

#### 3. Wiki 知识空间爬取

```bash
# 整个空间
bash ~/.claude/skills/lark-doc-download/scripts/lark-download.sh \
  <输出目录> \
  --wiki-space <space_id>

# 从某个节点开始
bash ~/.claude/skills/lark-doc-download/scripts/lark-download.sh \
  <输出目录> \
  --wiki-space <space_id> --parent <node_token>
```

递归遍历所有子节点，保留目录层级结构。

### 如何获取 space_id

从 wiki URL 解析节点 → 取 `space_id`：

```bash
lark-cli wiki spaces get_node --params '{"token": "<wiki_token>"}' --as user
# 返回的 space_id 字段即是
```

## 输出结构

```
输出目录/
├── 文档A.md                    ← markdown（图片引用已替换）
├── assets/                     ← 图片和视频
│   ├── RoVnb475Ooo...onqb.png
│   ├── NhYkb9D3Rod...Mnhd.jpg
│   └── demo.mp4
├── 子目录/                     ← wiki 子节点
│   ├── 文档B.md
│   └── assets/
│       └── ...
```

- 图片：`![image](assets/TOKEN.ext)` — 自动检测扩展名 (jpg/png/gif/webp)
- 视频/文件：`[📎 文件名](assets/文件名)` — 保留原始文件名
- 每个目录的 assets/ 只包含该目录下文档的媒体文件

## 限流策略

- 文档 fetch：间隔 3 秒
- 媒体下载：间隔 1 秒
- 遇到 429/99991400：自动等待 30 秒重试（最多 3 次）
- **必须串行执行**，不要用多个子代理并行调用此脚本

## 已知限制

- 仅支持 `docx` 类型文档（不支持 sheet/bitable/slides/mindnote）
- 表格（table）、多维表格（bitable）会保留原始 XML 标签
- wiki 空间的 `has_child` 有时不准确（空间首页可能报 false）
- 大视频文件下载可能需要较长时间（无进度条）

## 与其他 skill 的关系

| 需求 | 用哪个 |
|------|--------|
| 下载文档+图片+视频到本地 | **本 skill** |
| 仅读取文档文本（不需要本地文件） | `lark-doc` → `+fetch --format pretty` |
| 上传 markdown 到飞书 | `lark-doc` → `docs +create` |
| 下载云空间里的单个文件 | `lark-drive` → `+download` |
| 管理 wiki 节点结构 | `lark-wiki` |

## 自然语言触发示例

- "下载这个飞书文档到本地" → 单篇模式
- "把这几个飞书链接的文档都下载下来" → 批量模式
- "把这个飞书知识库整个爬下来" → wiki 空间模式
- "下载飞书文档，包括里面的图片和视频" → 本 skill
