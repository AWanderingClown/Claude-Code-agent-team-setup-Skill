#!/bin/bash
# Agent Teams 验证脚本 v2
# 测试新的配置文件系统

set -e

CLAUDE_DIR="$HOME/.claude"

echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║         Agent Teams 配置验证测试                          ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

pass_count=0
fail_count=0

test_item() {
  local name="$1"
  local condition="$2"

  echo -n "[TEST] $name ... "
  if eval "$condition"; then
    echo -e "${GREEN}✅ PASS${NC}"
    ((pass_count++))
  else
    echo -e "${RED}❌ FAIL${NC}"
    ((fail_count++))
  fi
}

echo "[1] 文件检查"
echo "─────────────────────────────────────────────────────────────"

test_item ".env 文件存在" "[ -f '$CLAUDE_DIR/.env' ]"
test_item "agent-models.yaml 存在" "[ -f '$CLAUDE_DIR/agent-models.yaml' ]"
test_item "Hook 文件存在" "[ -f '$CLAUDE_DIR/.cursor/hooks/subagent-start.js' ]"

echo ""
echo "[2] .env 文件检查"
echo "─────────────────────────────────────────────────────────────"

test_item "MINIMAX_TOKEN 存在" "grep -q '^MINIMAX_TOKEN=' '$CLAUDE_DIR/.env'"
test_item "MINIMAX_API_BASE 存在" "grep -q '^MINIMAX_API_BASE=' '$CLAUDE_DIR/.env'"

if grep -q '^MINIMAX_TOKEN=sk-cp-' "$CLAUDE_DIR/.env"; then
  TOKEN_LENGTH=$(grep '^MINIMAX_TOKEN=' "$CLAUDE_DIR/.env" | cut -d'=' -f2 | wc -c)
  echo "   Token 长度: $TOKEN_LENGTH 字符 ✅"
fi

echo ""
echo "[3] agent-models.yaml 结构检查"
echo "─────────────────────────────────────────────────────────────"

test_item "main_session 部分" "grep -q '^main_session:' '$CLAUDE_DIR/agent-models.yaml'"
test_item "sub_agents 部分" "grep -q '^sub_agents:' '$CLAUDE_DIR/agent-models.yaml'"
test_item "agent_overrides 部分" "grep -q '^agent_overrides:' '$CLAUDE_DIR/agent-models.yaml'"
test_item "agent_categories 部分" "grep -q '^agent_categories:' '$CLAUDE_DIR/agent-models.yaml'"

echo ""
echo "[4] Hook 代码检查"
echo "─────────────────────────────────────────────────────────────"

test_item "Hook 语法有效" "node -c '$CLAUDE_DIR/.cursor/hooks/subagent-start.js' 2>/dev/null"
test_item "包含 parseYaml 函数" "grep -q 'function parseYaml' '$CLAUDE_DIR/.cursor/hooks/subagent-start.js'"
test_item "包含 getAgentModelConfig" "grep -q 'function getAgentModelConfig' '$CLAUDE_DIR/.cursor/hooks/subagent-start.js'"
test_item "包含 applyModelConfig" "grep -q 'function applyModelConfig' '$CLAUDE_DIR/.cursor/hooks/subagent-start.js'"

echo ""
echo "[5] Hook 逻辑测试"
echo "─────────────────────────────────────────────────────────────"

# 创建测试 agent 配置
TEST_INPUT=$(cat <<'JSON'
{
  "agent_name": "code-reviewer",
  "env": {"PATH": "/usr/bin"}
}
JSON
)

# 运行 hook
TEST_OUTPUT=$(echo "$TEST_INPUT" | node "$CLAUDE_DIR/.cursor/hooks/subagent-start.js" 2>/dev/null)

echo "[Running hook simulation...]"
echo ""

# 验证输出
test_item "Hook 输出有效 JSON" "echo '$TEST_OUTPUT' | jq empty 2>/dev/null"

if echo "$TEST_OUTPUT" | jq empty 2>/dev/null; then
  MINIMAX_URL=$(echo "$TEST_OUTPUT" | jq -r '.env.ANTHROPIC_BASE_URL // empty')
  MINIMAX_MODEL=$(echo "$TEST_OUTPUT" | jq -r '.env.ANTHROPIC_MODEL // empty')
  MINIMAX_TOKEN=$(echo "$TEST_OUTPUT" | jq -r '.env.ANTHROPIC_AUTH_TOKEN // empty')

  test_item "ANTHROPIC_BASE_URL 已注入" "[ '$MINIMAX_URL' = 'https://api.minimaxi.com/anthropic' ]"
  test_item "ANTHROPIC_MODEL 已注入" "[ '$MINIMAX_MODEL' = 'MiniMax-M2.7' ]"
  test_item "ANTHROPIC_AUTH_TOKEN 已注入" "[ ! -z '$MINIMAX_TOKEN' ]"
fi

echo ""
echo "[6] API Token 有效性检查"
echo "─────────────────────────────────────────────────────────────"

if command -v curl &> /dev/null; then
  TOKEN=$(grep '^MINIMAX_TOKEN=' "$CLAUDE_DIR/.env" | cut -d'=' -f2)

  echo "[Attempting API connection...]"
  API_RESPONSE=$(curl -s -X POST "https://api.minimaxi.com/anthropic/v1/messages" \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d '{"model":"MiniMax-M2.7","messages":[{"role":"user","content":"test"}],"max_tokens":10}' 2>&1)

  if echo "$API_RESPONSE" | grep -q '"error"'; then
    if echo "$API_RESPONSE" | grep -q 'overloaded_error\|rate_limit'; then
      echo "   ⚠️  API 返回速率限制或过载（正常现象）"
      echo "   ✅ Token 有效"
      ((pass_count++))
    elif echo "$API_RESPONSE" | grep -q 'unauthorized\|invalid.*key'; then
      echo "   ❌ Token 无效"
      ((fail_count++))
    fi
  elif echo "$API_RESPONSE" | grep -q '"result"'; then
    echo "   ✅ Token 有效且 API 可用"
    ((pass_count++))
  fi
else
  echo "   ⏭️  curl 未安装，跳过 API 检查"
fi

echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║                  测试结果                                  ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo -e "✅ 通过: ${GREEN}$pass_count${NC}"
echo -e "❌ 失败: ${RED}$fail_count${NC}"

if [ $fail_count -eq 0 ]; then
  echo ""
  echo -e "${GREEN}所有测试通过！系统已准备就绪。${NC}"
  echo ""
  echo "📋 配置文件位置："
  echo "   • 模型配置: $CLAUDE_DIR/agent-models.yaml"
  echo "   • Token 存储: $CLAUDE_DIR/.env"
  echo "   • Hook 脚本: $CLAUDE_DIR/.cursor/hooks/subagent-start.js"
  echo ""
  echo "🎯 快速修改："
  echo "   编辑 $CLAUDE_DIR/agent-models.yaml:"
  echo "     - 改变主会话模型: 编辑 main_session.model"
  echo "     - 改变子 agents 默认模型: 编辑 sub_agents.default_model"
  echo "     - 为单个 agent 指定模型: 在 agent_overrides 中添加"
  echo ""
  exit 0
else
  echo ""
  echo -e "${RED}部分测试失败，请检查配置${NC}"
  exit 1
fi
