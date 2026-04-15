# Agent Team Setup - 快速参考卡片

## 🚀 一分钟快速开始

```bash
# 1. 初始化（第一次）
bash ~/.claude/init-agent-teams.sh <TOKEN>

# 2. 启动 Claude Code
claude

# 3. 改配置（需要时）
vim ~/.claude/agent-models.yaml

# 4. 验证配置
bash ~/.claude/test-agent-teams.sh
```

---

## 📝 常用配置

### 改变默认子 agent 模型

```yaml
# ~/.claude/agent-models.yaml
sub_agents:
  default_model: "claude-opus-4-6"
```

### 为单个 agent 指定模型

```yaml
agent_overrides:
  planner:
    model: "claude-opus-4-6"
    reason: "需要强大推理"
```

### 按分类管理

```yaml
agent_categories:
  planning:
    agents: ["planner", "architect"]
    model: "claude-opus-4-6"

  testing:
    agents: ["tdd-guide"]
    model: "minimax-m2.7"
```

---

## 🔒 安全操作

### 更新 Token（Token 过期）

```bash
# 1. 编辑 ~/.claude/.env
MINIMAX_TOKEN=sk-cp-new_token_here

# 2. 验证
bash ~/.claude/test-agent-teams.sh
```

### 检查 Token 安全

```bash
# 确认 Token 只在 .env 中
grep -r "sk-cp-" ~/.claude --exclude-dir=.git

# 应该只看到一个结果：~/.claude/.env
```

### 轮换 Token（定期）

```bash
# 每90天执行一次
bash ~/.claude/init-agent-teams.sh sk-cp-rotated_token_here
```

---

## 🐛 故障排查

### 验证系统状态

```bash
# 运行完整测试
bash ~/.claude/test-agent-teams.sh

# 查看配置
cat ~/.claude/agent-models.yaml | head -20
```

### 测试 Hook 是否工作

```bash
# 模拟启动 agent
echo '{"agent_name":"code-reviewer","env":{}}' | \
  node ~/.claude/.cursor/hooks/subagent-start.js 2>&1
```

### 检查 Token 有效性

```bash
bash ~/.claude/test-agent-teams.sh
# 查看 [4] API Token 有效性检查 的结果
```

---

## 📁 文件位置

| 用途 | 位置 |
|------|------|
| 编辑模型配置 | `~/.claude/agent-models.yaml` |
| 管理 Token | `~/.claude/.env` |
| 初始化 | `bash ~/.claude/init-agent-teams.sh` |
| 验证 | `bash ~/.claude/test-agent-teams.sh` |
| 完整指南 | `cat ~/.claude/AGENT-TEAMS-README.md` |

---

## ⚡ 常见改动

### 所有子 agents 用 Claude Opus

```yaml
sub_agents:
  default_model: "claude-opus-4-6"
```

### 规划用 Opus，测试用 MiniMax

```yaml
agent_categories:
  planning:
    agents: ["planner"]
    model: "claude-opus-4-6"
  testing:
    agents: ["tdd-guide"]
    model: "minimax-m2.7"
```

### 主会话用 Sonnet

```yaml
main_session:
  model: "sonnet"
```

---

## ✅ 日常检查清单

每周检查：

- [ ] Token 是否有效（`bash ~/.claude/test-agent-teams.sh`）
- [ ] agents 使用正确的模型（查看 `[ECC]` 日志）

每月检查：

- [ ] 完整安全审计（见 `SECURITY-CHECKLIST.md`）
- [ ] 文件权限（`ls -l ~/.claude/.env`）

每季度检查：

- [ ] Token 轮换（90天一次）
- [ ] 配置审计（`grep model ~/.claude/agent-models.yaml`）

---

## 🆘 遇到问题

| 问题 | 解决方案 |
|------|---------|
| agents 用错模型 | 编辑 `agent-models.yaml`，改配置 |
| Hook 未执行 | 运行 `bash ~/.claude/test-agent-teams.sh` 排查 |
| Token 无效 | 更新 `~/.claude/.env` 中的 Token |
| 权限问题 | 运行 `chmod +x ~/.claude/*.sh` |

---

## 📞 相关文档

- 完整指南: `~/.claude/AGENT-TEAMS-README.md`
- 安全检查: `~/.claude/skills/agent-team-setup/SECURITY-CHECKLIST.md`
- Skill 文档: `~/.claude/skills/agent-team-setup/SKILL.md`

---

**需要帮助？** 运行 `bash ~/.claude/test-agent-teams.sh` 查看详细输出。
