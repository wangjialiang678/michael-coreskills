---
name: lark-doc-workflow
version: 1.0.0
description: "飞书文档组合工作流与路由入口。内置五个组合流程：美化文档（fetch→AI重排→update）、权限快捷预设（public/tenant/private/editable）、批量创建文档+回写链接、批量上传 Markdown（含链接互联）、上传后校验（fetch+diff）；其余意图按内置路由表转到对应 lark-* 技能。当用户要美化飞书文档、批量上传/批量创建文档、快捷设置文档权限、上传后校验，或飞书文档类需求模糊需要先路由时触发。NOT for：单步的创建/读取/编辑/搜索单篇文档（直接用 lark-doc）；把文档连图片视频下载到本地（用 lark-doc-download）；多维表格/bitable（用 lark-base）；电子表格（用 lark-sheets）；云空间文件与文件级权限管理（用 lark-drive）。替代旧的 feishu-doc 技能。"
---

# 飞书文档统一工作流

基于官方 `lark-cli` 的文档全生命周期编排。本技能是所有飞书文档操作的统一入口。

**开始前 MUST 先用 Read 工具读取 [`../lark-shared/SKILL.md`](../lark-shared/SKILL.md)，其中包含认证、权限处理。**

## 操作路由表

根据用户意图，路由到对应的 lark-* 技能或本技能内置的工作流：

| 用户意图 | 路由目标 | 说明 |
|----------|----------|------|
| 创建文档（从 Markdown） | `lark-doc` → `docs +create` | 支持 Lark-flavored Markdown |
| 读取文档内容 | `lark-doc` → `docs +fetch` | 输出 Markdown，不写本地文件 |
| 编辑文档（追加/替换/删除） | `lark-doc` → `docs +update` | 7 种模式：append/overwrite/replace_range/replace_all/insert_before/insert_after/delete_range |
| 搜索文档 | `lark-doc` → `docs +search` | 搜索所有云空间对象（doc/sheet/bitable 等） |
| 下载文档（含图片/视频） | `lark-doc-download` | 完整下载，含 assets/ 目录 |
| 下载文档（仅文本） | `lark-doc` → `docs +fetch --format pretty` | 轻量读取 |
| 插入图片/文件到文档 | `lark-doc` → `docs +media-insert` | 自动编排+回滚 |
| 多维表格操作 | `lark-base` | 建表/字段/记录/视图/表单 |
| 电子表格操作 | `lark-sheets` | 读写单元格/追加行/导出 |
| Wiki 知识库管理 | `lark-wiki` | 空间/节点/层级 |
| 上传/下载文件 | `lark-drive` → `+upload` / `+download` | 云空间文件操作 |
| 画板/图表 | `lark-whiteboard` | 架构图/流程图等 |
| **美化文档** | 本技能 → [美化工作流](#美化工作流beautify) | fetch → AI 重排 → update |
| **权限快捷设置** | 本技能 → [权限预设](#权限预设工作流) | public/tenant/private/editable |
| **批量建文档+回写链接** | 本技能 → [批量创建工作流](#批量创建文档工作流) | 从多维表格驱动 |
| **上传校验** | 本技能 → [校验工作流](#上传校验工作流) | fetch + diff |
| **批量上传 Markdown** | 本技能 → [批量上传工作流](#批量上传工作流) | 含链接互联 |

---

## 默认行为

### 账号默认值

创建、上传、编辑、权限修改等飞书写操作前，必须先调用 `lark-account-switcher` 规则：默认使用 `supermind`（元脑）账号，不因账号确认停下来等待用户；如果当前 profile 不是 `supermind` 且用户没有明确指定其他账号，直接切到 `supermind`。执行前显式提醒当前账号、另一个可用账号，以及如何切换。

### 权限默认值
创建飞书文档后，**默认自动设置为互联网可见（public）**，除非用户明确要求其他权限级别。

即：每次执行 `docs +create` 成功后，自动追加权限设置步骤：

```bash
lark-cli api PATCH /open-apis/drive/v1/permissions/<token>/public \
  --params '{"type":"docx"}' \
  --data '{"link_share_entity":"anyone_readable","external_access_entity":"anyone_can_view"}' \
  --as user
```

如果用户要求 `tenant`、`private` 或 `editable`，则替换为对应预设。

### Markdown 上传预处理（强制）

凡是从本地 Markdown 创建或覆盖飞书文档，**禁止直接 `cat source.md` 作为 `--markdown` 上传**。先在临时内容中做预处理，不修改源文件：

1. 去掉文件开头的 YAML frontmatter：从首行 `---` 到下一行 `---` 的整段都不上传。
2. 标题用 `--title` 或 `--new-title` 传给飞书：优先取 frontmatter 的 `title:`，其次取正文第一个 `# `，最后用文件名。
3. 如果正文开头的一级标题与飞书标题重复，上传正文时去掉该 H1，避免飞书标题和正文标题重复。
4. 预处理后的正文再传给 `docs +create --markdown` 或 `docs +update --mode overwrite --markdown`。

推荐模式：

```bash
src="source.md"
title="$(awk '
  NR==1 && $0=="---" {fm=1; next}
  fm && /^title:[[:space:]]*/ {sub(/^title:[[:space:]]*/, ""); print; exit}
  fm && $0=="---" {fm=0; next}
  !fm && /^# / {sub(/^# /, ""); print; exit}
' "$src")"
title="${title:-$(basename "$src" .md)}"

body="$(awk '
  NR==1 && $0=="---" {fm=1; next}
  fm && $0=="---" {fm=0; next}
  fm {next}
  !seen && /^# / {seen=1; next}
  {seen=1; print}
' "$src")"

lark-cli docs +create --title "$title" --markdown "$body" --as user
```

覆盖已有文档时：

```bash
lark-cli docs +update --doc "<doc>" --mode overwrite \
  --new-title "$title" --markdown "$body" --as user
```

写回后必须 `docs +fetch --format pretty` 回读，并检查开头不再出现 `title:`、`date:`、`source:`、`status:`、`audience:` 等 frontmatter 字段。

---

## 美化工作流（Beautify）

将飞书文档重新排版美化：读取 → AI 重组 → 写回。

### 步骤 1：读取文档

```bash
lark-cli docs +fetch --document-id <ID或URL> --format pretty --as user
```

将输出保存为变量或临时文件 `original.md`。

### 步骤 2：AI 美化

读取 original.md，按以下原则重组内容：
- 添加合适的标题层级（## / ###），确保层级递进合理
- 将零散内容组织为列表（- 或 1.）
- 适合的数据转为表格
- 重要信息用 Callout 标注（`> [!NOTE]` / `> [!TIP]` / `> [!WARNING]` / `> [!IMPORTANT]`）
- 清理多余空行和格式混乱
- **保留原文的所有实质内容，不删减不改写**

保存为 `beautified.md`。

### 步骤 3：写回飞书

**方式 A：创建新文档（安全，保留原文档）— 默认推荐**

```bash
lark-cli docs +create --title "美化版-<原标题>" --markdown "$(cat beautified.md)" --as user
```

**方式 B：覆盖原文档（用户明确要求时）**

```bash
lark-cli docs +update --document-id <ID> --mode overwrite --markdown "$(cat beautified.md)" --as user
```

> [!WARNING]
> `overwrite` 模式会清空文档重写。如果原文档包含图片、评论、嵌入画板等富媒体，这些内容会丢失。请提前确认。

### 步骤 4：输出结果

输出新文档或已更新文档的 URL。

---

## 权限预设工作流

飞书文档权限设置。通过 `lark-cli api` 直接调用 `drive/v1/permissions/{token}/public` OpenAPI。

> [!NOTE]
> lark-cli schema 中不含 `drive.permission.public`，需用 `lark-cli api` 通用模式调用。

### 预设方案

| 预设名 | link_share_entity | external_access_entity | 说明 |
|--------|-------------------|----------------------|------|
| `public` | anyone_readable | anyone_can_view | 互联网任何人可通过链接阅读 |
| `tenant` | tenant_readable | only_tenant_can_view | 仅组织内成员可通过链接阅读 |
| `private` | closed | _(不设置)_ | 仅协作者可访问 |
| `editable` | anyone_editable | anyone_can_view | 互联网任何人可通过链接编辑 |

### 查看权限

```bash
lark-cli api GET /open-apis/drive/v1/permissions/<token>/public \
  --params '{"type":"docx"}' --as user
```

### 设置链接分享

```bash
# public — 互联网可读
lark-cli api PATCH /open-apis/drive/v1/permissions/<token>/public \
  --params '{"type":"docx"}' \
  --data '{"link_share_entity":"anyone_readable","external_access_entity":"anyone_can_view"}' \
  --as user

# tenant — 组织内可读
lark-cli api PATCH /open-apis/drive/v1/permissions/<token>/public \
  --params '{"type":"docx"}' \
  --data '{"link_share_entity":"tenant_readable","external_access_entity":"only_tenant_can_view"}' \
  --as user

# private — 仅协作者
lark-cli api PATCH /open-apis/drive/v1/permissions/<token>/public \
  --params '{"type":"docx"}' \
  --data '{"link_share_entity":"closed"}' \
  --as user

# editable — 互联网可编辑
lark-cli api PATCH /open-apis/drive/v1/permissions/<token>/public \
  --params '{"type":"docx"}' \
  --data '{"link_share_entity":"anyone_editable","external_access_entity":"anyone_can_view"}' \
  --as user
```

`type` 可选值：`docx`、`doc`、`sheet`、`bitable`、`folder`。

### 添加协作者

```bash
lark-cli drive permission.members create \
  --params '{"token":"<file_token>","type":"docx"}' \
  --body '{"member_type":"email","member_id":"user@example.com","perm":"full_access"}' \
  --as user
```

**批量设置：** 对多个文档依次执行，间隔 1 秒。

> [!NOTE]
> Wiki 文档需要先解析 wiki_token 为 obj_token（参见 lark-doc 的 Wiki 链接处理流程）。

---

## 批量创建文档工作流

从多维表格读取记录，为每条记录创建飞书文档，将 URL 回写到指定字段。

### 步骤 1：读取多维表格结构

```bash
# 获取字段列表
lark-cli base +field-list --base-token <app_token> --table-id <table_id> --as user
```

### 步骤 2：读取记录

```bash
lark-cli base +record-list --base-token <app_token> --table-id <table_id> --as user
```

### 步骤 3：逐条创建文档

对每条记录：
1. 从记录中提取名称字段值，组合文档标题（如 `报告-{姓名}`）
2. 如果有模板，用记录字段值填充模板生成 Markdown
3. 检查链接字段是否已有值（已有则跳过）
4. 创建文档：
   ```bash
   lark-cli docs +create --title "<标题>" --markdown "<内容>" --as user
   ```
5. 将文档 URL 回写到多维表格的链接字段：
   ```bash
   lark-cli base +record-upsert --base-token <app_token> --table-id <table_id> \
     --records '[{"record_id":"<record_id>","fields":{"<链接字段>":{"text":"<URL>","link":"<URL>"}}}]' \
     --as user
   ```

**限流规则：** 串行执行，每次创建间隔 3 秒。批量 record-upsert 最多 500 条/次。

---

## 上传校验工作流

验证飞书文档内容与本地源文件是否一致。

### 步骤 1：获取飞书文档内容

```bash
lark-cli docs +fetch --document-id <ID或URL> --format pretty --as user > fetched.md
```

### 步骤 2：比对

使用 `diff` 比对，忽略已知格式差异：
```bash
diff <(sed -E 's/^[0-9]+\. /- /g; /^$/d' fetched.md) \
     <(sed -E 's/^[0-9]+\. /- /g; /^$/d' source.md)
```

需忽略的格式差异：
- 有序列表编号 vs 无序列表
- 空行数量
- 链接格式（相对路径 vs 绝对 URL）
- 表格 HTML 化

需明确检查的实质问题：
- 回读稿开头不得出现 YAML frontmatter 字段，如 `title:`、`date:`、`source:`、`status:`、`audience:`
- 回读稿不得出现孤立的 `---` frontmatter 分隔线
- 飞书文档标题和正文开头不得重复同一个 H1

### 步骤 3：报告结果

如果有实质性差异（非格式差异），报告具体位置和内容。

---

## 批量上传工作流

将多个本地 Markdown 文件上传到飞书，处理文件间的交叉链接。

### 阶段 0：认证检查

```bash
lark-cli docs +search --query test --page-size 1 --as user
```

如果认证失败，提示用户运行 `lark-cli auth login`。

### 阶段 1：准备临时文件

**核心原则：永远不修改本地 Markdown 源文件。**

1. 创建临时目录（如 `scratchpad/lark-upload/`）
2. 复制所有待上传文件到临时目录
3. 对临时文件执行 [Markdown 上传预处理](#markdown-上传预处理强制)，去掉 frontmatter 和重复 H1
4. 后续操作只在临时文件或临时变量上进行

### 阶段 2：串行上传

逐个上传，每个间隔 3 秒：

```bash
for file in scratchpad/lark-upload/*.md; do
  # 先按“Markdown 上传预处理（强制）”生成 title/body，再上传
  lark-cli docs +create --title "$title" --markdown "$body" --as user
  sleep 3
done
```

收集 `文件名 → 飞书URL` 映射。

### 阶段 3：链接互联

1. 在临时文件中，将 Markdown 相对链接替换为飞书文档 URL
2. 用 `docs +update --mode overwrite` 将替换后的内容写回对应文档

### 阶段 4：校验

对每个文档执行 [上传校验工作流](#上传校验工作流)。

### 阶段 5：输出文档链接列表

**必须主动输出：**

```markdown
## 已上传的飞书文档

- [文档1标题](https://feishu.cn/docx/xxx)
- [文档2标题](https://feishu.cn/docx/xxx)
```

---

## 限流规则（通用）

| 操作 | 策略 | 间隔 |
|------|------|------|
| 文档创建/更新 | 串行 | 3 秒 |
| 文档读取 | 串行（≤3 可并行） | 1 秒 |
| 媒体上传/下载 | 串行 | 1 秒 |
| 搜索 | 串行 | 1 秒 |
| 权限设置 | 串行 | 1 秒 |
| 多维表格写入 | 串行 | 0.5-1 秒 |

遇到 HTTP 429 或飞书 code `99991400`/`99991429`：等待 10 秒后重试，最多 3 次。

---

## 自然语言触发

- "上传/创建飞书文档" → 路由到 lark-doc `+create`
- "读取/总结飞书文档" → 路由到 lark-doc `+fetch`
- "下载飞书文档（含图片）" → 路由到 lark-doc-download
- "美化/排版/优化飞书文档" → 美化工作流
- "设为公开/私有/组织内" → 权限预设工作流
- "搜索飞书文档" → 路由到 lark-doc `+search`
- "编辑/更新飞书文档" → 路由到 lark-doc `+update`
- "批量上传 Markdown" → 批量上传工作流
- "给多维表格每条记录创建文档" → 批量创建工作流
- "校验上传结果" → 校验工作流
- "插入图片到飞书文档" → 路由到 lark-doc `+media-insert`
- "操作多维表格" → 路由到 lark-base
- "操作电子表格" → 路由到 lark-sheets
- "飞书知识库" → 路由到 lark-wiki
- "飞书画板/图表" → 路由到 lark-whiteboard

---

## 与旧 feishu-doc 技能的关系

本技能完全覆盖旧 `feishu-doc` 技能的所有功能，基于官方 `lark-cli` 重新实现。旧技能保留作为参考，不再作为默认触发。

| 旧命令 | 新等价物 |
|--------|----------|
| `upload.js <file>` | `lark-cli docs +create --markdown "$(cat file)"` |
| `read.js <url>` | `lark-cli docs +fetch --document-id <url>` |
| `download.js <url>` | `lark-doc-download` 脚本 |
| `beautify.js` | 本技能美化工作流 |
| `doc-permission.js --preset public` | 本技能权限预设工作流 |
| `search.js <keyword>` | `lark-cli docs +search --query <keyword>` |
| `bitable-*.js` | `lark-cli base +record-list / +record-upsert` |
| `batch-create-docs.js` | 本技能批量创建工作流 |
| `verify.js` | 本技能校验工作流 |
| `convert to-md / to-feishu` | 不再需要（lark-cli 云端转换） |
