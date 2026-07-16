# INSTALL — 各家 Agent 如何自取这份源

这是**一份唯一源**：`AGENTS.md`（指令）+ `skills/`（50 个核心 skill）+ `mcp.json`（9 个 MCP，密钥用 `${ENV}` 引用）。
各 agent 把它装进**自己**的配置目录即可——下面是给「读到本仓库的 AI」的自装指令。

## 0. 前置：密钥
`mcp.json` 里 `${BRAVE_API_KEY}` / `${EXA_API_KEY}` / `${TAVILY_API_KEY}` 三个需要真值。
- 复制 `.env.example` 为 `.env` 填真值，或确保这三个已在目标机环境变量里。
- 安装时把 `${ENV}` 替换成真值（若目标客户端不支持 `${}` 展开）。

## 1. Claude Code（源机，通常已有）
```
skills → ~/.claude/skills/         (cp -r skills/* ~/.claude/skills/)
mcp    → ~/.claude.json 的 mcpServers   (合并 mcp.json；支持 ${ENV} 展开)
指令   → ~/.claude/CLAUDE.md 可 @ 引用 AGENTS.md
```

## 2. Antigravity（本机）
```
skills → ~/.gemini/config/skills/        (每个 skill 一个 <name>/SKILL.md)
mcp    → ~/.gemini/config/mcp_config.json (同款 mcpServers；远程服务器需用 serverUrl)
指令   → ~/.gemini/AGENTS.md 或 ~/.gemini/GEMINI.md
```
注意：单个 rules/workflow 文件有 **12,000 字符上限**；项目级 mcp_config 有已知静默忽略 bug，优先放 HOME 级。

## 3. Codex CLI
```
skills → ~/.agents/skills/          (Codex 读 ~/.agents/skills 与 .agents/skills)
mcp    → ~/.codex/config.toml 追加 [mcp_servers.*]  (JSON→TOML；仅 stdio/streamable-http)
指令   → ~/.codex/AGENTS.md 或仓库根 AGENTS.md
```
JSON→TOML 转换：`[mcp_servers.NAME]` + `command`/`args`/`env`。SSE/WS 不支持（本清单无）。

## 4. OpenClaw（云端）
```
skills → ~/.openclaw/workspace/skills/     (同款 <name>/SKILL.md)
mcp    → OpenClaw MCP Registry              (参照 mcp.json 逐个导入)
指令   → ~/.openclaw/workspace/AGENTS.md    (SOUL.md/TOOLS.md 另配)
```
⚠️ **云端 headless 注意**：浏览器/爬虫类 skill（`wechat-article-extractor` 的 Camoufox、`chrome-devtools`/`scrapling`）需无头环境（xvfb）+ 反爬节流；mac 专属能力（AppleScript/截图）在 Linux 服务器无效。详见 MANIFEST.md 的「依赖 / 需改造」列。

## 5. 各 skill 的外部依赖
装完 skill 文件后，部分 skill 还需目标机装外部工具（本仓库**不含** node_modules/venv，保持轻量）：
- `lark-*`（18 个）→ 装 `lark-cli` + `lark-cli auth login`
- `wechat-article-extractor` → `uv tool install wechat-article-to-markdown` + 首次拉 Camoufox(~300MB)
- `pptx` → node + python-pptx + LibreOffice
- `nano-banana` → Gemini API key
- `tencent-meeting-mcp` → 腾讯会议 MCP + token
- `deploy-*` / `server-vault` → SSH/云凭证；`api-vault`/`server-vault` → 各机本地 vault 文件
- 详见 MANIFEST.md

## 让 AI 自装（一句话）
> 「读这个仓库的 INSTALL.md，把 skills/ 和 mcp.json 按你所在平台那一节装进你的配置目录，密钥从环境变量取。」
