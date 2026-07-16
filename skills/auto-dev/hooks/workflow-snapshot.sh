#!/bin/bash
# PreCompact hook: 上下文压缩前生成状态摘要
# 摘要会被 SessionStart hook 重新注入

WORKFLOW_DIR=".claude/workflow"
WORKFLOW_STATE="$WORKFLOW_DIR/workflow-state.json"

if [ ! -f "$WORKFLOW_STATE" ]; then
  exit 0
fi

# 生成精炼摘要（而非完整复制）
PHASE=$(python3 -c "import json; print(json.load(open('$WORKFLOW_STATE')).get('phase',''))" 2>/dev/null || echo "unknown")
DONE=$(python3 -c "import json; print(json.load(open('$WORKFLOW_STATE')).get('tasks_done',0))" 2>/dev/null || echo "0")
TOTAL=$(python3 -c "import json; print(json.load(open('$WORKFLOW_STATE')).get('tasks_total',0))" 2>/dev/null || echo "0")
CODER=$(python3 -c "import json; print(json.load(open('$WORKFLOW_STATE')).get('config',{}).get('coder','unknown'))" 2>/dev/null || echo "unknown")

cat > "$WORKFLOW_DIR/compact-summary.md" <<EOF
# Auto-Dev 工作流状态（compaction 前快照）
- Phase: $PHASE
- 进度: $DONE/$TOTAL 任务完成
- 编码者: $CODER
- 详细状态: 读取 workflow-state.json 和 task-pool.json
EOF

exit 0
