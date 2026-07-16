#!/bin/bash
# SessionStart(compact) hook: compaction 后重新注入工作流状态
# 输出到 stdout 的内容会自动注入 Claude 上下文

WORKFLOW_DIR=".claude/workflow"
WORKFLOW_STATE="$WORKFLOW_DIR/workflow-state.json"
COMPACT_SUMMARY="$WORKFLOW_DIR/compact-summary.md"

if [ ! -f "$WORKFLOW_STATE" ]; then
  exit 0
fi

PHASE=$(python3 -c "import json; print(json.load(open('$WORKFLOW_STATE')).get('phase',''))" 2>/dev/null || echo "")

# 只在工作流进行中时注入
if [ "$PHASE" = "" ] || [ "$PHASE" = "completed" ] || [ "$PHASE" = "stopped" ]; then
  exit 0
fi

# 输出摘要到 stdout（会被注入 Claude 上下文）
echo "=== [auto-dev] 工作流恢复 ==="
if [ -f "$COMPACT_SUMMARY" ]; then
  cat "$COMPACT_SUMMARY"
else
  echo "当前 Phase: $PHASE"
fi
echo ""
echo "下一步：读取 .claude/workflow/workflow-state.json 和 task-pool.json，"
echo "然后按 ~/.claude/skills/auto-dev/phases/ 对应的 phase 文件继续执行。"
echo "同时读取 ~/.claude/skills/auto-dev/checklists/safety-rules.md 和 fallbacks.md。"
echo "=== [auto-dev] 恢复指令结束 ==="

exit 0
