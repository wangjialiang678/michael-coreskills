---
name: lark-account-switcher
description: 飞书多账号默认选择与切换。当用户请求飞书写操作（创建/上传/发送/修改文档、消息、日历、表格等）时强制触发，默认使用 supermind 元脑账号并提醒账号信息。当用户说“切换飞书账号”、“用 XX 账号操作”、“lark-account”时也触发。
---

# lark-account-switcher

## 触发规则（必须遵守）

### 写操作前默认账号

当用户请求任何飞书写操作时，在调用其他 lark-* skill 之前：

1. 先跑 `lark-account list` 和 `lark-account whoami`，确认可用 profile 与当前 profile。
2. 如果用户没有明确指定其他账号，默认使用 `supermind`（元脑）。当前 profile 不是 `supermind` 时，直接执行 `lark-account use supermind`，再跑 `lark-account whoami` 验证。
3. 不要停下来问用户是否确认账号；用户明确说要用其他账号时才切换。
4. 执行写操作前，必须用一句话显式提醒用户：`当前飞书账号: <profile> / <user>（<租户说明>）。另一个可用账号: <other_profile>（<租户说明>）。默认继续；如需切换请说“用 <other_profile> 操作/上传”，或运行 lark-account use <other_profile>。`
5. 账号提醒后继续执行用户已经要求的写操作。

### 读操作不拦截

搜索、查询、列表、whoami 类操作直接走，不拦截。

### 用户主动切换请求

用户说“切到 super-opc”、“换成元脑账号”、“用 supermind 操作”、“用超脑账号”时：

1. 执行 `lark-account use <name>`（注意"超脑"="元脑"=`supermind`，见下方 profile 表）
2. 立即执行 `lark-account whoami`

## 命令速查

| 操作 | 命令 |
|---|---|
| 列出所有 profile | `lark-account list` |
| 切换 profile | `lark-account use <name>` |
| 查看当前 | `lark-account whoami` |
| 添加新 profile | `lark-account add <name>` |
| 单次临时切换 | `LARK_PROFILE=<name> lark-cli <subcommand>` |
| 回滚到上次 | `lark-account restore` |
| 卸载 | `lark-account uninstall` |

## 已知 profile

- `supermind` — **元脑 / 超脑租户**（同一个账号的两种叫法）— Michael 个人主力账号，所有"超脑"相关文档（孵化器材料、个人/家庭事务、超脑 AI 项目）都在这里
- `super-opc` — **超级个体孵化器（OPC）租户** — 独立的工作空间，仅用于 OPC 相关操作

口径对照（用户说法 → profile）：
- "超脑" / "元脑" / "我的账号" / "个人账号" → `supermind`
- "OPC" / "超级个体孵化器" → `super-opc`

实际执行前请先跑 `lark-account list` 确认可用 profile。
