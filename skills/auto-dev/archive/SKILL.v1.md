---
name: auto-dev
description: "自主开发工作流：PRD → 配置选择 → 测试准备 → 并行 Worktree 开发 → 验证 → 交付。触发条件：用户说auto-dev、/auto-dev、自主开发、自动开发。需要提供 PRD 文件路径或 PRD 内容。"
---

# 自主开发工作流（Auto-Dev）

全自动：PRD 输入 → 配置选择 → 按需测试准备 → 并行 Worktree 子代理开发 → 验证 → 交付。

**所有子代理使用 Opus 模型（model: "opus"）。**

---

## 工作流总览

```
Phase 0:   PRD 解析 & 初始化     → workflow-state.json + task-pool.json
Phase 0.5: 配置选择              → 闭环开关 + 编码者选择
Phase 1:   测试准备（按配置）     → 调用 closed-loop-test（闭环=开）或跳过
Phase 2:   并行 Worktree 开发    → Claude Code 子代理 或 tcd Codex
Phase 3:   集成 & 验证           → 合并 + P0/P1（闭环=开）或构建检查（闭环=关）+ 交付报告
```

---

## Phase 0: PRD 解析 & 项目初始化

### 0.1 读取 PRD

读取用户提供的 PRD 文件。提取：
- 项目名称、技术栈、项目类型
- 功能列表（每个功能的描述和验收标准）
- 依赖关系（哪些功能依赖哪些）
- 非功能需求（性能、安全等——Phase 2 暂不处理，记录即可）

### 0.2 初始化项目（如果是新项目）

如果用户要求创建新仓库：
```bash
mkdir -p ~/projects/{项目名}
cd ~/projects/{项目名}
git init
```

创建基础项目结构（根据技术栈）：
- Python: pyproject.toml, src/, tests/, requirements.txt
- Node.js: package.json, src/, tests/
- Go: go.mod, cmd/, internal/, pkg/

### 0.2.1 工作流状态校验（防残留）

如果 `.claude/workflow/workflow-state.json` 已存在：
1. 读取其 `prd_path` 字段
2. 如果与当前 PRD 路径不匹配 → **这是上一次 auto-dev 的残留状态**
3. 备份旧文件到 `.claude/workflow/snapshots/stale_{timestamp}/`
4. 删除 `workflow-state.json`、`task-pool.json`、`results/` 内容
5. 日志："检测到残留工作流状态（PRD: {旧路径}），已归档并重新初始化"

如果 `prd_path` 匹配且 `phase` 不是 "completed"/"stopped" → 这是断点恢复场景，跳转到「状态恢复」章节。

### 0.3 初始化工作流状态目录

```bash
mkdir -p .claude/workflow/results
mkdir -p .claude/workflow/snapshots
```

### 0.4 拆分任务

将 PRD 功能拆分为可独立开发的任务单元。**关键原则**：
- 每个任务修改的文件范围不能重叠（防止 worktree 冲突）
- 共享接口/类型定义作为 Phase 0 的基础提交
- 底层模块排在前面（优先级高）

生成 `.claude/workflow/task-pool.json`：
```json
[
  {
    "id": "feat-xxx",
    "description": "功能描述",
    "files": ["src/xxx/", "src/yyy.py"],
    "dependencies": [],
    "test_criteria": ["验收标准1", "验收标准2"],
    "priority": 1,
    "status": "pending",
    "worktree_branch": null,
    "retries": 0
  }
]
```

生成 `.claude/workflow/workflow-state.json`：
```json
{
  "prd_path": "docs/prd.md",
  "project_type": "python-web",
  "phase": "phase-0",
  "created_at": "ISO时间",
  "tasks_total": 5,
  "tasks_done": 0,
  "tasks_failed": 0,
  "current_round": 0,
  "max_rounds": 3,
  "max_parallel": 3,
  "config": {
    "closed_loop": true,
    "coder": "claude-code"
  },
  "stop_conditions": {
    "single_task_max_retries": 5,
    "total_fix_budget": 15,
    "oscillation_threshold": 2,
    "p0_consecutive_fail": 3
  }
}
```

### 0.5 提交基础代码

如果有共享接口/类型定义，先提交到主分支：
```bash
git add -A
git commit -m "feat: project scaffold + shared interfaces"
git tag phase-0-complete
```

**Phase 0 完成 → 自动进入 Phase 0.5**

---

## Phase 0.5: 配置选择

向用户确认以下选项：

**闭环验证**: 是否启用 P0/P1 闭环测试？
- 开（推荐）— 每次 merge 后跑完整 P0/P1 验证
- 关 — 仅做基本构建检查

**编码者**: 谁负责编码？
- Claude Code 子代理（默认）— 用 Agent(isolation="worktree")
- Codex（需 tcd CLI）— 用 tcd start --worktree

将选择记录到 `workflow-state.json` 的 `config` 字段：
- `closed_loop`: true / false
- `coder`: "claude-code" / "codex"

**Phase 0.5 完成 → 自动进入 Phase 1**

---

## Phase 1: 测试准备（按配置）

### 1.0 部署工作流 Hooks（始终执行）

创建 `.claude/settings.json`（如果不存在则新建，存在则合并）：

```json
{
  "hooks": {
    "Stop": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/workflow-continue.sh"
          }
        ]
      }
    ],
    "PreCompact": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/workflow-snapshot.sh"
          }
        ]
      }
    ]
  }
}
```

创建 `.claude/hooks/workflow-continue.sh`：
```bash
#!/bin/bash
# 工作流未完成时阻止退出，自动继续
set -e

WORKFLOW_STATE=".claude/workflow/workflow-state.json"
FORCE_STOP="/tmp/FORCE_STOP"

# 强制停止检查
if [ -f "$FORCE_STOP" ]; then
  rm -f "$FORCE_STOP"
  exit 0
fi

# 工作流状态检查
if [ -f "$WORKFLOW_STATE" ]; then
  PHASE=$(cat "$WORKFLOW_STATE" | python3 -c "import sys,json; print(json.load(sys.stdin).get('phase',''))" 2>/dev/null || echo "")

  if [ "$PHASE" != "" ] && [ "$PHASE" != "completed" ] && [ "$PHASE" != "stopped" ]; then
    # 工作流仍在进行中，阻止退出
    cat <<HOOK_EOF
{"decision":"block","reason":"[auto-dev] 工作流 Phase $PHASE 未完成，继续执行..."}
HOOK_EOF
    exit 2
  fi
fi

exit 0
```

创建 `.claude/hooks/workflow-snapshot.sh`：
```bash
#!/bin/bash
# 上下文压缩前保存工作流状态快照
set -e

WORKFLOW_DIR=".claude/workflow"
SNAPSHOT_DIR="$WORKFLOW_DIR/snapshots"

if [ -d "$WORKFLOW_DIR" ]; then
  mkdir -p "$SNAPSHOT_DIR"
  TIMESTAMP=$(date +%Y%m%d_%H%M%S)

  for f in workflow-state.json task-pool.json; do
    if [ -f "$WORKFLOW_DIR/$f" ]; then
      cp "$WORKFLOW_DIR/$f" "$SNAPSHOT_DIR/${f%.json}_$TIMESTAMP.json"
    fi
  done
fi

exit 0
```

```bash
chmod +x .claude/hooks/workflow-continue.sh .claude/hooks/workflow-snapshot.sh
```

### 1.1 测试能力探测（始终执行）

扫描项目的自动化测试能力：
1. 检查项目 CLAUDE.md 中是否声明 "no test framework"、"manual testing"、"无测试框架"
2. 检查是否存在测试目录/文件（`tests/`、`*_test.go`、`*.test.ts`、`pytest.ini` 等）
3. 检查是否有测试运行命令（`package.json` 的 `test` script、`Makefile` 的 test target 等）

将结果记录到 `workflow-state.json` 新增字段：
```json
{
  "test_capability": {
    "has_automated_tests": true/false,
    "test_commands": ["go test ./..."],
    "manual_only_components": ["Swift app - no test framework"],
    "detected_from": "CLAUDE.md / file scan"
  }
}
```

**如果存在无法自动化测试的组件**：
- **必须阻塞**，向用户展示：
  > "以下组件没有自动化测试框架：{列表}。
  > 闭环验证只能覆盖：{可自动化的部分}。
  > 其余部分需要你手动测试。是否继续？"
- 等待用户确认后才进入 Phase 2
- 将用户确认的验证策略记录到 `workflow-state.json`

### 如果 closed_loop = true

读取 `~/.claude/skills/closed-loop-test/SKILL.md`，按其步骤 1-5 执行闭环测试准备阶段：

- **步骤 1**: 收集项目信息（技术栈、项目类型、PRD 目标）
- **步骤 2**: 环境预检（依赖、端口、API Key 等外部依赖前置阻塞）
- **步骤 3**: 生成测试方案（P0 生存测试 + P1 核心功能 E2E，写入 `docs/test-plan.md`）
- **步骤 4**: 部署闭环基础设施（项目 CLAUDE.md 闭环规则段 + `docs/dev-log.md`）
- **步骤 5**: 用户确认（展示测试方案摘要，等待用户确认，判定标准锁定）

```bash
git add -A
git commit -m "feat: workflow hooks + test plan + closed-loop infrastructure"
git tag phase-1-complete
```

### 如果 closed_loop = false

跳过测试准备。Phase 3 仅做基本构建检查（npm run build / go build 等退出码=0）。

```bash
git add -A
git commit -m "feat: workflow hooks"
git tag phase-1-complete
```

**Phase 1 完成 → 用户确认后（闭环=开）或直接（闭环=关）进入 Phase 2**

---

## Phase 2: 并行 Worktree 开发

### 2.1 任务调度

读取 `task-pool.json`，按以下逻辑调度：

```
while 存在 status=pending 的任务:
    ready_tasks = [t for t in tasks
                   if t.status == "pending"
                   and all(dep.status == "done" for dep in t.dependencies)]

    if not ready_tasks:
        if any(t.status == "in_progress"):
            等待当前批次完成
        else:
            报错：存在循环依赖或无法满足的依赖

    batch = ready_tasks[:max_parallel]  # 默认 3

    并行启动 Agent（每个在独立 worktree）
    收集结果，更新 task-pool.json
```

### 2.2 并行启动子代理

**在同一条消息中**并行启动所有当前批次的任务。根据 `workflow-state.json` 中 `config.coder` 的值选择不同方式：

#### 编码者 = claude-code（默认）

对每个待执行的任务，调用：
```
Agent(
  subagent_type="Implementer",
  isolation="worktree",
  model="opus",
  prompt="{任务 prompt，见下方模板}"
)
```

#### 编码者 = codex

参照 `codex-worker` skill 的操作流程，对每个待执行的任务：

```bash
# 启动 Codex 任务（worktree 模式）
tcd start -p codex -m "{任务描述}" -d {worktree目录} --worktree
# 返回 job_id，记录到 task-pool.json

# 轮询状态（每 30 秒）
tcd check <job_id> --json
# status: pending / running / done / failed

# 任务完成后取结果
tcd output <job_id>

# 合并 worktree（在 Phase 3 执行）
tcd merge <job_id>
```

并行启动所有任务后，循环轮询各 job_id 状态直至全部完成或超时。

### 2.3 子代理 Prompt 模板

```markdown
你是一个编码实现专家。请在这个 worktree 中完成以下任务。

## 任务信息
- 任务ID: {task.id}
- 描述: {task.description}

## 技术栈
{从 workflow-state 读取}

## 涉及文件范围
{task.files}
**严格只修改这些文件范围内的代码。不要修改范围外的文件。**

## 验收标准
{task.test_criteria，逐条列出}

## 开发要求
1. 先阅读项目现有代码，理解结构和约定
2. 编写功能代码
3. 编写对应的单元测试
4. 运行测试确保通过：`bash scripts/run-tests.sh` 或项目的测试命令
5. 测试通过后 commit：`git add {相关文件} && git commit -m "feat({task.id}): {简述}"`
6. 如果测试失败，分析原因修复，最多重试 3 次
7. **完成后在最终消息中输出以下 JSON**（这是结果收集的关键）：

TASK_RESULT_JSON:
```json
{
  "task_id": "{task.id}",
  "status": "done 或 failed",
  "commits": ["commit hash 列表"],
  "tests_passed": true/false,
  "files_changed": ["实际修改的文件"],
  "issues": ["遇到的问题，没有则空数组"]
}
```

## 禁止事项
- 不要修改 .claude/ 目录下的任何文件
- 不要修改 docs/ 目录下的任何文件
- 不要修改其他任务负责的文件
- 不要安装 PRD 未要求的依赖
```

### 2.4 结果收集

**编码者 = claude-code**: 每个 Agent 返回后解析返回消息中的 `TASK_RESULT_JSON` 块。

**编码者 = codex**: 轮询到 `tcd check <job_id> --json` 返回 status=done 或 status=failed 后，用 `tcd output <job_id>` 获取结果，构造等价的结果结构。

无论哪种编码者，结果收集流程相同：
1. 记录 worktree 路径和分支名（或 Codex job_id）
2. 更新 `task-pool.json` 中对应任务的状态
3. 保存详细结果到 `.claude/workflow/results/{task.id}.json`
4. 更新 `workflow-state.json` 的 tasks_done / tasks_failed 计数

### 2.5 失败处理

如果某任务 status=failed：
- retries < max_retries → 重置为 pending，下一批重新调度
- retries >= max_retries → 标记为 blocked，记录问题，继续其他任务

**编码者切换熔断（仅 coder=codex 时）**：
- 如果同一批次中 Codex 失败任务数 ≥ 总任务数的 50%（或连续 3 个任务失败）：
  1. **必须阻塞**，向用户报告：
     > "Codex 连续失败 {N} 次，失败任务：{列表}。
     > 建议切换到 Claude Code Agent 继续。是否同意？"
  2. 用户同意 → 更新 `config.coder` 为 "claude-code"，重新调度失败任务
  3. 用户拒绝 → 继续用 Codex 重试（计入 retries）
- **禁止静默切换编码者**

### 2.6 Phase 2 完成条件

- 所有无依赖阻塞的任务都是 done 或 blocked
- 如果有 blocked 任务 → 报告用户，询问是否继续 Phase 3

```bash
# 更新状态
workflow-state.json: phase = "phase-2-complete"
git tag phase-2-complete
```

**Phase 2 完成 → 自动进入 Phase 3**

---

## Phase 3: 集成 & 验证

### 3.1 合并 Worktree 分支

按**依赖拓扑序**逐个合并到主分支：

**编码者 = claude-code**:
```bash
for task in sorted_by_dependency(done_tasks):
    git merge --no-ff {task.worktree_branch} -m "merge({task.id}): {task.description}"
    if 冲突:
        尝试自动解决（如果文件范围不重叠应该无冲突）
        无法自动解决 → 标记 needs_manual_merge，跳过
```

**编码者 = codex**:
```bash
for task in sorted_by_dependency(done_tasks):
    tcd merge <task.job_id>
    # tcd 负责 worktree 合并，失败则标记 needs_manual_merge
```

### 3.2 验证循环（按 closed_loop 配置）

#### 如果 closed_loop = false

每次 merge 后仅做基本构建检查：
```bash
# 根据技术栈选择对应命令
npm run build / go build ./... / python -m py_compile ... / cargo build
```
退出码=0 视为通过，非 0 则分析并修复后重试（最多 3 次）。全部通过后直接进入交付。

#### 如果 closed_loop = true

参照 `docs/test-plan.md` 中 closed-loop-test 确定的判定标准，运行完整 P0/P1 验证循环：

```
for round in range(1, max_rounds + 1):
    更新 workflow-state: current_round = round

    # --- P0 生存测试 ---
    运行 tests/test_p0.sh 或对应命令
    if P0 失败:
        if 连续 P0 失败 >= 3:
            STOP("P0 连续失败，可能是环境问题")
        分析失败原因 → 修复 → 重试 P0
        continue

    # --- P1 核心功能 E2E ---
    运行 P1 测试（按 docs/test-plan.md 中的判定标准）
    记录每项结果到 docs/dev-log.md

    if 全部 PASS:
        DONE → 进入交付
        break

    # --- 失败分析 & 修复 ---
    for failed_test in p1_failures:
        if failed_test.retries >= 5:
            标记为 blocked
            continue

        if 检测到振荡(fix_history):
            STOP("振荡检测：修 A 坏 B")

        # 选择修复策略
        if 简单修复（单文件 <20 行）:
            直接在主分支修复
        else:
            if config.coder == "claude-code":
                启动 Implementer Agent（worktree）修复并合并修复分支
            else:
                tcd start -p codex -m "修复 {failed_test.name}" -d {worktree目录} --worktree
                等待完成 → tcd merge

        failed_test.retries += 1
        total_fixes += 1

        if total_fixes >= 15:
            STOP("总修复次数超限")

    # 重跑测试（下一轮）
```

### 3.3 STOP 处理

当触发任何停止条件时：
1. 更新 workflow-state: phase = "stopped"
2. 生成停止报告（原因、已完成的任务、失败的测试、建议）
3. 展示给用户，等待用户决策：
   - 手动修复后继续（用户修复 → 用户说"继续"）
   - 调整方案（回到 Phase 1 修改测试方案）
   - 放弃（清理状态）

### 3.4 交付报告

验证全部通过后，生成 `.claude/workflow/delivery-report.md`：

```markdown
# 自主开发工作流 — 交付报告

## 概要
- PRD: {prd_path}
- 项目: {project_name}
- 配置: 闭环={closed_loop} | 编码者={coder}
- 总任务数: {N} | 完成: {done} | 失败: {failed}
- 总开发轮次: {rounds}
- 验证结果: {如果闭环=开: "P0: ✅ PASS | P1: ✅ {passed}/{total} PASS" | 如果闭环=关: "构建检查: ✅ PASS"}

## 任务清单
| 任务 | 状态 | 提交数 | 重试次数 |
|------|------|--------|----------|
| ... | ... | ... | ... |

## 测试结果（闭环=开时填写）
| 测试 | 最终结果 |
|------|---------|
| ... | ... |

## 遗留问题
- {列出 blocked 的任务和测试}
```

```bash
workflow-state.json: phase = "completed"
git tag phase-3-complete
git tag v0.1.0  # 如果全部通过
```

**展示交付报告给用户。**

---

## 安全 & 止损（四层防护）

### Layer 1: 任务级
- 单任务最大重试 5 次
- 子代理有默认 max_turns 限制

### Layer 2: 轮次级
- 单轮总修复 ≤ 15 次
- P0 连续失败 3 次 → 停止
- 振荡检测（修 A 坏 B ≥ 2 轮）→ 停止

### Layer 3: 工作流级
- 最大验证轮次 3（Phase 3）
- 强制停止：`touch /tmp/FORCE_STOP`
- workflow-state.json phase 改为 "stopped" 可中止

### Layer 4: 用户级
- Phase 1 测试方案必须用户确认
- 设计缺陷（接口/架构问题）自动上报
- 交付报告需用户审阅

---

## 状态恢复

如果 Claude Code 上下文被压缩或会话中断：

1. 读取 `.claude/workflow/workflow-state.json` 获取当前 Phase
2. 读取 `.claude/workflow/task-pool.json` 获取任务状态
3. 根据 Phase 继续执行：
   - phase-0 → 继续任务拆分
   - phase-1 → 继续测试设计
   - phase-2 → 检查哪些任务未完成，继续调度
   - phase-3 → 检查上次测试结果，继续验证循环
4. 如果状态文件损坏，从 `.claude/workflow/snapshots/` 恢复最近的快照

**每次 Phase 切换和重要状态变更后都要写入状态文件。这是上下文压缩后恢复的唯一依据。**

---

## 使用方式

```
用户: /auto-dev path/to/prd.md
用户: /auto-dev（然后粘贴 PRD 内容）
用户: 自主开发 docs/my-prd.md
```

Skill 启动后全自动执行，仅在以下节点需要用户交互：
1. Phase 0.5：确认闭环开关和编码者选择
2. Phase 1 结束（闭环=开）：确认测试方案
3. Phase 3 STOP：决定如何处理阻塞
4. Phase 3 结束：审阅交付报告

---

## 与其他 Skill 的关系

| Skill | 调用时机 | 说明 |
|-------|---------|------|
| `closed-loop-test` | Phase 1，闭环=开时 | 读取其 SKILL.md，按步骤 1-5 执行准备阶段；产出 `docs/test-plan.md` 和项目 CLAUDE.md 闭环规则段 |
| `codex-worker` | Phase 2/3，编码者=Codex 时 | 参照其操作流程（tcd start → check → output → merge）；不直接调用 Skill，而是执行相同的 tcd 命令序列 |
| `closed-loop-monitor` | Phase 3，闭环=开时可选 | 在 P0/P1 验证期间可选启动监控；通过 `docs/monitor-notes.md` 文件信箱通信，无直接调用关系 |

**职责边界**：
- auto-dev 是编排层，负责任务拆分、并行调度、结果收集、merge、交付
- 闭环测试方案和规则部署由 `closed-loop-test` 提供，auto-dev 不内嵌
- Codex 操作细节由 `codex-worker` 流程定义，auto-dev 遵循其命令序列
