#!/bin/bash
# Agent Teams 初始化脚本
# 用法: bash ~/.claude/init-agent-teams.sh [token]
# 示例: bash ~/.claude/init-agent-teams.sh sk-cp-xxx...

set -e

echo "╔════════════════════════════════════════════════════════════╗"
echo "║       Agent Teams 初始化脚本                              ║"
echo "║  (主会话 + 子 agents 多模型编排系统)                      ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# 检查参数
if [ -z "$1" ]; then
  echo "❌ 错误：需要提供 MiniMax Token"
  echo ""
  echo "用法: bash ~/.claude/init-agent-teams.sh <MINIMAX_TOKEN>"
  echo ""
  echo "获取 Token: https://minimaxi.com"
  exit 1
fi

TOKEN="$1"

# 验证 Token 格式
if [[ ! "$TOKEN" =~ ^sk-cp- ]]; then
  echo "⚠️  警告: Token 不以 'sk-cp-' 开头，可能格式不对"
  read -p "确定继续? (y/n) " -n 1 -r
  echo
  if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    exit 1
  fi
fi

CLAUDE_DIR="$HOME/.claude"

echo "[1] 初始化文件..."
echo ""

# 检查必要的目录
if [ ! -d "$CLAUDE_DIR" ]; then
  echo "❌ 错误: $CLAUDE_DIR 不存在"
  exit 1
fi

# 创建/更新 .env 文件
echo "   更新 $CLAUDE_DIR/.env..."
if [ -f "$CLAUDE_DIR/.env" ]; then
  # 更新现有的 Token
  sed -i '' "s/MINIMAX_TOKEN=.*/MINIMAX_TOKEN=$TOKEN/" "$CLAUDE_DIR/.env"
else
  # 创建新的 .env 文件
  cat > "$CLAUDE_DIR/.env" << EOF
# MiniMax Token Plan API
MINIMAX_TOKEN=$TOKEN
MINIMAX_API_BASE=https://api.minimaxi.com/anthropic
MINIMAX_MODEL=MiniMax-M2.7

# Claude (主会话)
# ANTHROPIC_AUTH_TOKEN 和 ANTHROPIC_BASE_URL 将由 Claude 自动管理
EOF
fi
echo "   ✅ .env 文件已更新"
echo ""

# 验证配置文件存在
if [ ! -f "$CLAUDE_DIR/agent-models.yaml" ]; then
  echo "❌ 错误: $CLAUDE_DIR/agent-models.yaml 不存在"
  echo "   请先运行 Claude Code 的配置命令"
  exit 1
fi
echo "   ✅ agent-models.yaml 已检查"
echo ""

# 验证 hook 存在
HOOK_PATH="$CLAUDE_DIR/.cursor/hooks/subagent-start.js"
if [ ! -f "$HOOK_PATH" ]; then
  echo "❌ 错误: Hook 文件不存在: $HOOK_PATH"
  exit 1
fi
echo "   ✅ Hook 文件已检查"
echo ""

echo "[2] 验证配置..."
echo ""

# 运行验证脚本
if [ -x "$CLAUDE_DIR/test-agent-teams.sh" ]; then
  "$CLAUDE_DIR/test-agent-teams.sh"
else
  echo "⚠️  警告: test-agent-teams.sh 不可执行"
fi

echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║                  初始化完成！✅                            ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo "📝 配置信息："
echo "   主会话: Claude Haiku 4.5"
echo "   子 agents: MiniMax M2.7 (可在 agent-models.yaml 修改)"
echo ""
echo "🚀 下一步："
echo "   1. 启动 Claude Code: claude"
echo "   2. 创建子 agents 执行任务"
echo "   3. 监控 [ECC] 日志确认模型配置"
echo ""
echo "⚙️  修改配置："
echo "   编辑: $CLAUDE_DIR/agent-models.yaml"
echo "   - main_session.model: 改变主会话模型"
echo "   - sub_agents.default_model: 改变子 agents 默认模型"
echo "   - agent_overrides: 为单个 agent 指定模型"
echo ""
echo "🔑 Token 管理："
echo "   已保存在: $CLAUDE_DIR/.env (已添加到 .gitignore)"
echo "   不要在代码中硬编码 Token！"
echo ""
