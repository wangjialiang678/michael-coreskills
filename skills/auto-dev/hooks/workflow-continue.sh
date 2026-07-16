#!/bin/bash
# Stop hook: 工作流未完成时阻止退出
# 带 stop_hook_active 防死循环

WORKFLOW_STATE=".claude/workflow/workflow-state.json"

# 读取 stdin 检查是否在循环中（防死循环关键）
INPUT=$(cat /dev/stdin 2>/dev/null || echo "{}")
STOP_ACTIVE=$(echo "$INPUT" | python3 -c "import sys,json; print(json.load(sys.stdin).get('stop_hook_active',False))" 2>/dev/null || echo "False")

# 如果上一次 block 后又要停 → 放行，避免死循环
if [ "$STOP_ACTIVE" = "True" ]; then
  exit 0
fi

# 工作流状态检查
if [ -f "$WORKFLOW_STATE" ]; then
  PHASE=$(python3 -c "import json; print(json.load(open('$WORKFLOW_STATE')).get('phase',''))" 2>/dev/null || echo "")

  if [ "$PHASE" != "" ] && [ "$PHASE" != "completed" ] && [ "$PHASE" != "stopped" ]; then
    # 读取当前 phase 文件的路径，生成具体的下一步指令
    cat <<HOOK_EOF
{"decision":"block","reason":"[auto-dev] Phase $PHASE 未完成。请读取 workflow-state.json 和 task-pool.json，然后按 ~/.claude/skills/auto-dev/phases/ 对应的 phase 文件继续执行。"}
HOOK_EOF
    exit 2
  fi
fi

exit 0
