---
title: Codex CLI 集成问题分析与解决方案
date: 2026-03-29
updated: 2026-06-20
status: resolved
audience: both
---

# Codex CLI 集成问题分析与解决方案

> **2026-06-20 更新（权威结论）**：下方 2026-03-29 的分析方向不完整（当时误判为"turn 0 只是需要更长时间"）。
> 经在 fresh / worktree 目录端到端复现，真正根因是**四个叠加的启动期问题**，已全部在 tcd v0.3.2 修复并验证通过。
> 详见文末「2026-06-20：真正根因与修复」。结论：**TCD→Codex 现在可全自动跑通**（start → 开发 → commit → merge），
> 不再需要因 TURN0_STUCK 退回 Claude Code。fallbacks.md 的退回规则保留作为兜底。

## 背景

在无碍心声 H5 MVP 项目的 auto-dev v2 工作流中，尝试使用 OpenAI Codex CLI 作为并行编码代理。项目路径：`$HOME/projects/AI For Good/barrier-free-voice/`

## 问题时间线

### 第一轮（Phase 2 Batch 1）

**症状**：2 个 Codex jobs 在 turn 0 停留超过 190s，tcd 报告 `TURN0_STUCK`。

**日志关键信息**：
```
job.tui_ready elapsed_ms=13851 trust_handled=false
job.prompt_sent bytes=2039
```

**初步判断**：Codex 卡在 trust 对话框，无法自动批准。按 fallback 规则 kill 后切换到 Claude Code agents，成功完成全部 7 个任务。

### 第二轮（遗留项处理）

**尝试 1 — 无 sandbox 参数**：
- 3 个 jobs 全部 `trust_handled=false`，turn 0 停留 189-211s
- 按 fallback 规则 kill

**尝试 2 — 加 `--sandbox workspace-write`**：
- 仍然 `trust_handled=false`，但通过 tmux capture-pane 发现 **Codex 实际在正常工作**
- Codex 在 turn 0 内做了大量探索（读取项目文件、分析代码模式、制定方案）
- 3-4 分钟后开始写代码和跑测试

## 根因分析

### `trust_handled=false` 的含义

- tcd 尝试自动处理 Codex 的 trust/approval 对话框
- `false` 意味着 tcd 没有检测到或没有成功处理该对话框
- **但这不等于 Codex 卡住了** — Codex 可能在 `--sandbox` 模式下跳过了 trust 对话框，直接进入工作状态

### turn 0 长时间停留的原因

Codex (gpt-5.4) 在 turn 0 内会：
1. 读取项目 CLAUDE.md 和配置文件
2. 扫描代码结构（git status, ls, rg）
3. 阅读相关源文件（5-10个文件）
4. 制定实现方案（打印到 tmux）
5. 开始写代码
6. 运行测试

这些全部在 turn 0 内完成，需要 3-5 分钟。之前的 190s 超时判断**过早**。

### 之前 Codex "失败" 的真相

第一轮 Codex 很可能也在正常工作，只是：
- tcd 的 `trust_handled=false` 触发了我们的告警
- 190s 的等待时间不够 Codex 完成探索+编码
- 我们按 fallback 规则提前 kill 了

## 解决方案

### 即时修复

1. **加 `--sandbox workspace-write`**：减少权限确认弹窗
2. **增加等待时间**：Codex turn 0 需要 3-5 分钟，将 TURN0_STUCK 阈值从 190s 提高到 **360s**
3. **验证实际状态**：不仅看 tcd status，还用 `tmux capture-pane` 检查 Codex 实际输出

### 建议的 auto-dev v2 规则修改

```
# 旧规则
if turn == 0 and elapsed > 190s:
    warn("TURN0_STUCK")
    kill and fallback

# 新规则
if turn == 0 and elapsed > 360s:
    # 先检查 tmux 实际状态
    tmux_output = tmux capture-pane -t {session} -p
    if "Working" in tmux_output or "Explored" in tmux_output:
        # Codex 在工作，继续等待
        extend_timeout(+180s)
    else:
        kill and fallback
```

### tcd 层面建议

1. `trust_handled` 字段不应作为 stuck 判断的唯一依据
2. 增加 `--full-auto` 模式支持（Codex 的 convenience alias）
3. 考虑定期 capture tmux pane 来判断 Codex 实际工作状态

## Codex 使用最佳实践

| 参数 | 推荐值 | 说明 |
|------|--------|------|
| `--sandbox` | `workspace-write` | 允许写入工作区，减少确认 |
| `--worktree` | 始终使用 | Git 隔离，避免冲突 |
| timeout | 10 分钟 | turn 0 探索需要 3-5 分钟 |
| prompt 长度 | < 2000 字符 | 过长 prompt 影响 Codex 理解 |
| 验证方式 | prompt 中明确指定 | 如 "Run: npm test" |

## 环境信息

- tcd 路径: `$HOME/.local/bin/tcd`
- Codex model: gpt-5.4 xhigh
- OS: macOS Darwin 25.3.0
- Node: >= 18.0.0

---

# 2026-06-20：真正根因与修复（tcd v0.3.2）

在全新目录 / worktree 中端到端复现 `tcd start -p codex` 后，发现"turn 0 卡住、退回 Claude Code"是**四个叠加的启动期问题**，按命中顺序：

### 1）启动期自动更新直接退出（首要原因）

Codex 启动时若发现有新版本，会自动 `npm install -g @openai/codex`，打印 "🎉 Update ran successfully! Please restart Codex." 然后**直接退出**——agent 根本没起来，TUI 不出现，prompt 永远发不进去。Codex 发版很勤，所以"前几次几乎每次都失败"。并行 batch 模式下 N 个 job 还会同时 npm install 互相打架。

- **修复**：launch 命令加 `-c check_for_update_on_startup=false`（该配置键确实存在，`codex doctor` 里对应 "startup update check"）。

### 2）目录信任弹窗（新版措辞变了，旧检测失效）

新版 Codex 首次进入任意新目录会弹 `Do you trust the contents of this directory?` / `Yes, continue`。tcd 旧的 trust 检测只认 `Do you trust the files in this folder` / `Yes, I trust this folder`，**匹配不上 → 不会自动确认 → prompt 被打进弹窗 → job 死**。worktree 每次都是新目录，所以每次必中。

- **修复**：①launch 预信任 `-c projects."<canonical cwd>".trust_level="trusted"`（必须用 realpath，macOS `/tmp`→`/private/tmp`，否则不匹配）；②readiness 循环把匹配词放宽到 `Do you trust` 并自动回车兜底。

### 3）MCP 启动阻塞（卡几分钟，prompt 丢失）

Codex **要等所有 MCP server 起完才接受输入**。用户 `~/.codex/config.toml` 配了 14 个 MCP server，其中 `playwright`（npx 拉起）能卡 3 分钟以上，期间 prompt 发进去会被丢弃。headless 编码任务并不需要这些交互式 MCP。

- **修复**：launch 时枚举 config 里的 MCP server 名，逐个 `-c mcp_servers.<name>.enabled=false` 禁用，**保留名单除外**（默认保留 `context7` 供查最新库文档；环境变量 `TCD_CODEX_MCP_KEEP` 可调，逗号分隔，空字符串=全禁）。（`mcp_servers={}` 整体覆盖无效，是 merge 不是 replace；per-server `enabled=false` 运行时确实生效，尽管 `codex doctor` 计数不变。）

### 4）prompt 发太早被丢 + readiness 抓全量回滚导致死循环

- 旧逻辑一看到就绪标记 `›` 就发 prompt，但 `›` 在启动 banner 里 0.5s 就出现，TUI 还没准备好 → 丢。
- 新加的稳定性门控 + 信任检测，又踩到 `capture_pane` 默认抓**全量 scrollback**：已消失的信任弹窗仍留在历史里被反复匹配 → 永远 ready 不了。

- **修复**：新建共享模块 `tcd/readiness.py`（`cli.py` 与 `sdk.py` 原来各写一份且已漂移，这是 SDK 改了 CLI 没生效的坑）：
  - `wait_for_tui` 增加 pane 稳定性门控（codex `tui_stable_secs=2.5`），且**只抓可见屏 `-S 0`**，避免回滚历史误匹配；
  - `verify_prompt_delivery`（codex 开启）发完校验是否真收到（回显文本 / "esc to interrupt"），没收到自动重发最多 2 次。

## 验证结果（2026-06-20）

- 全新未信任目录直跑：`tcd start` 9.9s 返回，`tui_ready trust_handled=true`，任务完成，文件内容正确。
- worktree 模式：创建 worktree → Codex 开发并 commit → `tcd merge` fast-forward 回 main → 清理，**全链路通过**。
- tcd 测试套件 246 passing。

## 给 auto-dev / closed-loop 的建议

- Mode D（Codex 并行）现在默认可用，不必预期失败。
- `fallbacks.md` 的 TURN0_STUCK → 退回 Claude Code 规则**保留作为兜底**，但正常情况下不应再触发。
- 前置检查除 `tcd --version`（其实是 `tcd --help`，tcd 无 `--version`）外，确保全局 tcd ≥ v0.3.2（`uv tool install --reinstall --force` 自源码安装）。
