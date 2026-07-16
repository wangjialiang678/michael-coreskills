# michael-coreskills

Michael 跨工具 Agent 的**可复用 skill 源**：一份精选、脱敏的核心 skill + MCP + 指令，供 Claude Code / Antigravity / Codex / OpenClaw 等 agent **各自取用、自装进自己的配置目录**。

> 这是「我的复用层」——只放我原创、可复用的 skill 和我的个性化用法；上游/官方 skill 走链接（见 REFERENCES.md），含私密基建的 skill 在另一个私有仓。**本仓库已脱敏，不含任何密钥、服务器 IP、个人账号或本机绝对路径。**

## 内容
- **43 个原创 skill**（`skills/`）：调研、内容创作、飞书(lark-cli 用法)、微信、开发工作流等
- **9 个 MCP**（`mcp.json`，密钥用 `${ENV}` 引用）：brave/exa/tavily/scrapling/chrome-devtools/jina/context7/baidu/gitmcp
- **可移植指令**（`AGENTS.md`）：跨工具行为准则
- **上游 skill 链接**（`REFERENCES.md`）：pptx/docx/pdf/xlsx/frontend-design(Anthropic 官方) + nano-banana，不 vendor

## 结构
```
michael-coreskills/
├── AGENTS.md        # 跨工具 Agent 行为准则(可移植, 无工具专属配置)
├── mcp.json         # 9 个 MCP, 密钥 ${ENV} 引用
├── skills/          # 43 个原创 skill(SKILL.md + scripts/references, 无 node_modules)
├── REFERENCES.md    # 上游 skill 链接 + 我的用法(不 vendor)
├── INSTALL.md       # 各家 agent 如何自装(CC/Antigravity/Codex/OpenClaw)
├── MANIFEST.md      # skill 清单 + 用量 + 依赖 + 平台适配标记
├── .env.example     # 需要的密钥变量名(无真值)
├── build.sh         # 从 ~/.claude/skills 重新同步并自动脱敏(仅授权机)
└── .gitignore
```

## 用法
- **装到某平台**：把仓库给目标 agent，让它读 `INSTALL.md` 按平台那节自装；密钥走 `.env`/环境变量
- **一句话让 AI 自装**：「读这个仓库的 INSTALL.md，把 skills/ 和 mcp.json 按你所在平台那节装进你的配置目录，密钥从环境变量取；上游 skill 见 REFERENCES.md 自行获取。」
- **重建/增减**：改 `build.sh` 的 INCLUDE 名单 → `./build.sh`（会自动脱敏）

## 平台适配说明
部分 skill 深度依赖 Claude Code 的机制，标注 **`仅 CC 适配`**（其他 AI 需自行改造）：`auto-dev`（并行 worktree）、`workbench`（Vibe Workbench server）、`skill-curator`（读 CC 的 .lru.json）、`research`/`code-review`（内部调 CC 子代理）。详见 MANIFEST.md。

## 相关
- 私密基建 skill（api-vault/server-vault/deploy-*，含服务器配置）：私有仓 `michael-coreskills-private`
- 完整迁移调研与 90 skill 全分档：`michael-kb/调研/Antigravity迁移-20260716/`

> ⚠️ 本仓库不含明文密钥；`.env` 被忽略；已脱敏本机私密信息。任何产出不得回写密钥。
