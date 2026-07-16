---
name: lark-minutes
version: 1.0.0
description: "飞书妙记（Minutes）：通过 minute_token 获取妙记基础信息（标题、封面、时长）和妙记的 AI 产物（总结、待办、章节）。仅当用户给出的链接形如 http(s)://<host>/minutes/<minute-token>，或明确提到『妙记』时使用。NOT for：搜索视频会议记录、获取会议的纪要文档/逐字稿（用 lark-vc）；批量汇总一段时间内多场会议的纪要（用 lark-workflow-meeting-summary）。"
metadata:
  requires:
    bins: ["lark-cli"]
  cliHelp: "lark-cli minutes --help"
---

# minutes (v1)

> **前置条件：** 先阅读 [`../lark-shared/SKILL.md`](../lark-shared/SKILL.md) 了解认证、全局参数和安全规则。

## 核心概念

- **妙记 Token（minute_token）**：妙记的唯一标识符。通常可从妙记的 URL 链接中提取（例如 `https://*.feishu.cn/minutes/obcnq3b9jl72l83w4f14xxxx` 中的最后一段字符串 `obcnq3b9jl72l83w4f14xxxx`）。

## 使用说明

1. **提取 Token**：
   - 只有 `minute_token` 参数是必填的。
   - 如果 URL 中包含额外参数（如 `?xxx`），请截取路径部分的最后一段作为 token。
   - 示例：从 `https://domain.feishu.cn/minutes/obc123456?project=xxx` 中提取出 `obc123456`。

2. **获取妙记信息**：
   - 使用 `lark-cli schema minutes.minutes.get` 可以查看具体的返回值结构。
   - 返回的核心字段通常包含：
     - `title`：会议标题
     - `cover`：视频/音频封面 URL
     - `duration`：会议时长（毫秒）
     - `owner_id`：所有者 ID
     - `url`：妙记链接

## 典型场景

### 妙记内容查询

```bash
# 首先查询妙记元信息（标题、时长、封面） → 用本 skill
lark-cli minutes minutes get --params '{"minute_token": "obcn***************"}'

# 查妙记关联的纪要产物：逐字稿、总结、待办、章节等 → 用 lark-cli vc +notes
lark-cli vc +notes --minute-tokens obcnhijv43vq6bcsl5xasfb2
```
本 skill 仅提供妙记**基础元信息**查询（标题、封面、时长）。如需获取纪要**内容**（逐字稿、AI 总结、待办、章节），请使用 [lark-cli vc +notes](../lark-vc/references/lark-vc-notes.md)：

- 用户未指定需要查询妙记的哪些内容时，默认查询基础元信息和相关联的纪要产物信息。
- 用户未明确指定查看纪要产物（逐字稿、总结、待办、章节）时，向用户展示对应产物的链接即可，不需要直接读取产物内容。

## 只知道主题/标题，如何定位妙记及逐字稿

`minutes` 资源只有 `get`（按 `minute_token` 取），**没有 list/search**，无法直接列出最近妙记。当用户只说"妙记里有某主题的分享"却没给链接时，走云文档搜索绕过这个盲区：

1. **用云文档搜索定位妙记**：飞书妙记会生成一篇「智能纪要」DOCX，能被云文档搜索命中。
   ```bash
   lark-cli docs +search --query "<主题关键词>"
   ```
   命中结果标题形如「智能纪要：XXX-XXX讨论 2026年6月19日」，`summary_highlighted` 里含「录音主题：XXX」。由此拿到智能纪要的 docx token + url。

2. **fetch 智能纪要（摘要，非原文）**：
   ```bash
   lark-cli docs +fetch --doc <智能纪要docx_token> --format json
   ```
   `data.markdown` 是内容。**注意：智能纪要是 AI 生成的结构化摘要（总结/章节/关键决策/金句），不是逐字原文。**

3. **逐字稿是另一篇独立 DOCX**：智能纪要正文末尾有「# 相关链接 → 文字记录」一节，其中的链接（形如 `https://xxx.feishu.cn/docx/<token>`）才是**完整逐字稿**。再 fetch 它才拿到逐字原文（带"说话人 N + 时间戳"）：
   ```bash
   lark-cli docs +fetch --doc <文字记录docx_token>
   ```
   是否有这一节取决于该妙记是否生成了逐字稿；若只有智能纪要没有文字记录，就只能拿到摘要。

### 两个坑

- **智能纪要(摘要) DOCX ≠ 文字记录(逐字稿) DOCX**：搜索命中的是摘要那篇；逐字原文要顺着摘要末尾的「文字记录」链接再 fetch 第二篇。这是最容易踩的坑。
- **add-ons 里的 sourceID ≠ minute_token**：智能纪要 markdown 末尾的 add-ons 元数据里有 `"sourceType":"minutes","sourceID":"<一串数字>"`，这是妙记的内部 source ID，**不能**直接喂给 `minutes get` 或 `vc +notes`。真正的 `minute_token` 只能从妙记 URL（`/minutes/<token>`）里取。

<!-- AUTO-GENERATED-START — gen-skills.py 管理，勿手动编辑 -->
## API Resources

```bash
lark-cli schema minutes.<resource>.<method>   # 调用 API 前必须先查看参数结构
lark-cli minutes <resource> <method> [flags] # 调用 API
```

> **重要**：使用原生 API 时，必须先运行 `schema` 查看 `--data` / `--params` 参数结构，不要猜测字段格式。

### minutes

  - `get` — 获取妙记信息

## 权限表

| 方法 | 所需 scope |
|------|-----------|
| `minutes.get` | `minutes:minutes:readonly` |


<!-- AUTO-GENERATED-END -->
