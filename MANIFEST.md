# MANIFEST — 公开仓 43 skill + 9 MCP

> 选取依据：`~/.claude/skills/.lru.json` 近 3 月真实使用数据（窗口自 2026-05-10）+ 点名 + 三个可选包（办公格式/完整飞书/微信创作链）。已脱敏。
> 平台标记：`仅CC` = 深度依赖 Claude Code 机制，其他 AI 需自行改造。用量=近 3 月 Skill 调用次数。

## MCP（9）
`brave-search` `exa` `tavily-search` `scrapling` `chrome-devtools` `jina` `context7` `baidu-search` `gitmcp`
- 带密钥：brave/exa/tavily（`${ENV}` 引用，见 .env.example）
- 已排除：mac 专属 `pencil`/`macos-automator`、niche `bilibili`/`hotnews`

## 原创 skill（43，全在 skills/）

### 开发/工作流（6）
| Skill | 用量 | 标记/依赖 |
|---|---|---|
| research | 12 | 仅CC（L2/L3 调 Researcher 子代理）；MCP 搜索梯队通用 |
| auto-dev | 21 | **仅CC**（并行 worktree + 子代理编排，其他 AI 要大改） |
| workbench | 9 | **仅CC**（依赖 Vibe Workbench server + CC 异步唤醒） |
| skill-curator | 10 | **仅CC**（读 CC 的 .lru.json + .archive 约定） |
| code-review | 3 | 仅CC（派独立 review 子代理） |
| codex-worker | 5 | 需 Codex CLI + tcd（见 REFERENCES.md） |

### 知识（2）
`getnote`(17，需 Get笔记工具) `ai-workflow-kb`(3，需 KB 数据在位)

### 微信内容（5）
`michael-wechat`(2) `md2wechat`(1，API 模式需 WECHAT_APPID) `wechat-article-extractor`(2，需 uv+Camoufox，见 REFERENCES) `wechat-article-router`(0) `superbrain-wechat`(0)

### moon 内容创作链（9）
`moon-creator-voice-guardian`(1，去 AI 味守门) + `moon-content-os` `moon-audio-to-wechat-article` `moon-dialogue-wechat-article-workflow` `moon-event-recap-to-wechat-md` `moon-human-ai-collaboration-boundary` `moon-recruitment-article-workflow` `moon-spoken-to-html-deck` `moon-public-profile-deep-report-workflow`（均 0 次）

### 飞书（18，全依赖 lark-cli；skills/ 是我写的使用规则）
高频：`lark-doc`(27) `lark-account-switcher`(26) `lark-doc-workflow`(14) `lark-doc-download`(5) `lark-base`(5) `lark-vc`(3) `lark-drive`(2) `lark-wiki`(2)
其余：`lark-shared`(基座) `lark-sheets` `lark-minutes` `lark-openapi-explorer` `lark-calendar` `lark-task` `lark-whiteboard` `lark-skill-maker` `lark-workflow-meeting-summary` `lark-workflow-standup-report`

### 格式 & 会议（3）
`md-convert`(1，需 pandoc+XeLaTeX) `html-to-pdf`(1，需 Playwright) `tencent-meeting-mcp`(4，需腾讯会议 MCP+token)

## 走链接不 vendor（上游，见 REFERENCES.md）
`pptx` `docx` `pdf` `xlsx` `frontend-design`（Anthropic 官方）+ `nano-banana`（Gemini）

## 私有仓 michael-coreskills-private（含服务器配置，不公开）
`api-vault` `server-vault` `deploy-to-web`(22) `deploy-project`(5)

## 完全排除
其余近 3 月 0 次的 + CC 专属元技能（config-*/rule-editor/claude-mem-logs/dream 等）。全量分档见
`michael-kb/调研/Antigravity迁移-20260716/可移植清单.md`。
