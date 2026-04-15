---
name: agent-team-setup
description: 配置 Claude Code Agent Teams - 主会话与子 agents 多模型编排系统。一个配置文件控制所有模型选择，无需改代码。
origin: custom
---

# Agent Team Setup

使用此 Skill 配置和管理 Claude Code 中的多模型 Agent Teams。

## 什么是 Agent Teams？

一个由**主会话（orchestrator）**和多个**子 agents（workers）**组成的系统：

```
主会话（Master）
  ├─ 快速决策和协调
  ├─ 使用轻量级模型（默认 Haiku）
  │
  └─ 启动子 agents
     ├─ code-reviewer - 代码审查（模型可配置）
     ├─ tdd-guide - 测试开发（模型可配置）
     ├─ planner - 规划（模型可配置）
     └─ ... 更多 agents
```

## 核心概念：配置驱动

所有模型配置集中在一个 YAML 文件：

```
~/.claude/agent-models.yaml
  ↓ 定义主会话和子 agents 的模型
  ↓
Hook 在启动时读取
  ↓
自动注入环境变量
  ↓
各 agent 使用指定的模型
```

**关键优势**：改配置不改代码，简单易懂。

---

## 初始化（第一次使用）

### 前提条件

1. **获取 Token**
   - 访问 [MiniMax](https://minimaxi.com) 获取 Token Plan API
   - Token 格式通常为 `sk-cp-xxx...` 开头
   - **将 Token 保存在安全的地方，不要分享**

2. **初始化脚本**
   ```bash
   bash ~/.claude/init-agent-teams.sh <YOUR_TOKEN_HERE>
   ```
   - 脚本会自动创建 `~/.claude/.env`
   - Token 只存储在本地 `.env` 文件中（已加入 `.gitignore`）
   - 不会暴露在代码中

### 验证安装

```bash
bash ~/.claude/test-agent-teams.sh
```

所有测试应该 ✅ 通过。

---

## 配置管理

### 文件位置（安全存储）

| 文件 | 位置 | 内容 | 安全性 |
|------|------|------|--------|
| 配置文件 | `~/.claude/agent-models.yaml` | 模型选择 | ✅ 可以版本控制 |
| Token 存储 | `~/.claude/.env` | API Token | 🔒 已加入 .gitignore |
| Hook 脚本 | `~/.claude/.cursor/hooks/subagent-start.js` | 环境变量注入 | ✅ 无敏感信息 |

### 不要做的事

❌ **永远不要**：
- 在代码中硬编码 Token
- 在 git 仓库中提交 Token
- 在聊天或日志中粘贴 Token
- 分享 `.env` 文件

✅ **应该做的**：
- Token 只存在 `~/.claude/.env`
- `.env` 文件已在 `.gitignore` 中
- 需要更新 Token 时，直接编辑 `.env`
- 定期轮换 Token（如果需要）

---

## 使用场景

### 场景 1：所有子 agents 用 Claude Opus（最强推理）

**编辑** `~/.claude/agent-models.yaml`：

```yaml
sub_agents:
  default_model: "claude-opus-4-6"
```

**效果**：所有子 agents 自动使用 Claude Opus

---

### 场景 2：混合使用（规划用强模型，测试用轻模型）

**编辑** `~/.claude/agent-models.yaml`：

```yaml
agent_categories:
  # 规划/架构需要强推理
  planning:
    agents:
      - "planner"
      - "architect"
    model: "claude-opus-4-6"
    reason: "规划需要最强的推理能力"

  # 测试/审查可以用轻量模型
  testing:
    agents:
      - "tdd-guide"
      - "e2e-runner"
    model: "minimax-m2.7"
    reason: "执行测试不需要强推理"

  code_review:
    agents:
      - "code-reviewer"
      - "security-reviewer"
    model: "claude-sonnet-4-6"
    reason: "代码审查需要中等推理能力"
```

**效果**：根据 agent 功能自动选择最合适的模型

---

### 场景 3：单个 agent 特殊配置

**编辑** `~/.claude/agent-models.yaml`：

```yaml
agent_overrides:
  # 仅此 agent 使用 Claude Opus
  planner:
    model: "claude-opus-4-6"
    reason: "复杂规划需要最强推理"

  # 其他 agents 使用默认模型
  doc-updater:
    model: "minimax-m2.7"
    reason: "文档更新不需要强推理"
```

**效果**：特定 agent 使用特定模型，其他用默认

---

### 场景 4：改变主会话模型

**编辑** `~/.claude/agent-models.yaml`：

```yaml
main_session:
  model: "sonnet"  # 从 haiku 改成 sonnet
  description: "Claude Sonnet 4.6 - 平衡性能和成本"
```

**效果**：主会话使用新模型（重启 Claude Code 生效）

---

## 配置优先级

Hook 按此顺序查找 agent 的模型配置：

```
1️⃣ agent_overrides      ← 最具体，优先级最高
   └─ 针对单个 agent 的配置

2️⃣ agent_categories     ← 中等优先级
   └─ 按功能分类的配置

3️⃣ default_model        ← 最宽泛，优先级最低
   └─ 所有子 agents 的默认模型
```

**示例**：
- 如果 `planner` 在 `agent_overrides` 中定义 → 使用 override
- 如果 `planner` 在 `agent_categories.planning` 中 → 使用分类配置
- 否则 → 使用 `default_model`

---

## Token 管理

### 首次设置

```bash
bash ~/.claude/init-agent-teams.sh sk-cp-your_token_here
```

### 更新 Token（有效期到期）

1. 从 MiniMax 获取新 Token
2. 编辑 `~/.claude/.env`：
   ```bash
   MINIMAX_TOKEN=sk-cp-new_token_here
   ```
3. 验证：
   ```bash
   bash ~/.claude/test-agent-teams.sh
   ```

### Token 安全检查清单

- [ ] Token 只存在 `~/.claude/.env`
- [ ] `.env` 文件在 `.gitignore` 中
- [ ] 从不在代码或日志中粘贴 Token
- [ ] 定期验证 Token 有效性
- [ ] Token 泄露时立即轮换

---

## 故障排查

### ❌ 子 agents 用错了模型

**检查**：
1. 验证 YAML 语法正确
   ```bash
   cat ~/.claude/agent-models.yaml | head -20
   ```
2. 确认 agent 名称精确匹配
3. 运行完整测试
   ```bash
   bash ~/.claude/test-agent-teams.sh
   ```

**解决**：
- 编辑 `agent-models.yaml` 修正配置
- 重新启动 Claude Code（`claude` 命令）

---

### ❌ Hook 没有执行

**检查**：
1. Hook 文件是否存在
   ```bash
   ls -l ~/.claude/.cursor/hooks/subagent-start.js
   ```
2. 是否有 `[ECC]` 日志消息
   ```bash
   # 在 Claude Code 输出中查看
   # 应该看到: [ECC] Sub-agent [name] configured with model: ...
   ```

**解决**：
- 检查权限：`chmod +x ~/.claude/.cursor/hooks/subagent-start.js`
- 验证配置：`bash ~/.claude/test-agent-teams.sh`

---

### ❌ Token 过期或无效

**错误消息**：
- `overloaded_error (529)`
- `unauthorized` 或 `invalid token`
- `rate limit exceeded`

**解决**：
1. 从 MiniMax 生成新 Token
2. 更新 `~/.claude/.env`
3. 运行验证脚本确认

---

## 工作流程

### 日常使用

```bash
# 1. 启动 Claude Code（主会话用配置的模型）
claude

# 2. 创建子 agents 执行任务（自动用配置的模型）
# （在 Claude Code 内部）

# 3. 如需改模型，编辑配置
vim ~/.claude/agent-models.yaml

# 4. 验证配置生效
bash ~/.claude/test-agent-teams.sh
```

### 调试流程

```bash
# 查看实际注入的环境变量
echo '{"agent_name":"code-reviewer","env":{}}' | \
  node ~/.claude/.cursor/hooks/subagent-start.js 2>&1

# 查看 YAML 解析结果
cat ~/.claude/agent-models.yaml | head -30

# 运行完整测试
bash ~/.claude/test-agent-teams.sh
```

---

## 最佳实践

### 1. **分类管理**
使用 `agent_categories` 按功能分组：
```yaml
agent_categories:
  heavy_lifting:      # 需要强推理
  light_tasks:        # 快速处理
  reviews:            # 代码审查
```

### 2. **添加说明**
在每个配置中添加 `reason` 字段：
```yaml
agent_overrides:
  planner:
    model: "claude-opus-4-6"
    reason: "复杂规划需要最强推理"  # ← 清楚地说明为什么
```

### 3. **定期验证**
每次改配置后验证：
```bash
bash ~/.claude/test-agent-teams.sh
```

### 4. **版本控制**
`agent-models.yaml` 可以版本控制（不含 Token）：
```bash
# 可以 commit
git add ~/.claude/agent-models.yaml

# 不要 commit
git add ~/.claude/.env  # ← 已在 .gitignore 中
```

---

## 文件引用

| 文件 | 描述 |
|------|------|
| `~/.claude/agent-models.yaml` | **编辑这个文件**来改配置 |
| `~/.claude/AGENT-TEAMS-README.md` | 详细的使用指南（中文） |
| `~/.claude/init-agent-teams.sh` | 初始化脚本 |
| `~/.claude/test-agent-teams.sh` | 验证和故障排查脚本 |
| `~/.claude/.env` | Token 存储（不要公开） |

---

## 安全检查清单

在使用 Agent Teams 时：

- [ ] Token 只存储在 `~/.claude/.env`
- [ ] `.env` 已加入 `.gitignore`
- [ ] 从不在代码中硬编码 Token
- [ ] 从不将 Token 分享给他人
- [ ] 定期验证 Token 有效性
- [ ] Token 泄露时立即轮换
- [ ] `agent-models.yaml` 不含敏感信息
- [ ] Hook 脚本无敏感信息
- [ ] 只从官方源更新脚本

---

## 何时使用此 Skill

✅ **使用场景**：
- 配置主会话和子 agents 的模型
- 为不同任务选择最合适的模型
- 管理多个 agents 的成本和性能
- 根据需求灵活调整 agent 能力

❌ **不适用**：
- 编写 agent 代码
- 调试 agent 逻辑错误
- 创建新的 agent 类型

---

## 相关资源

- **Claude Code 文档**：官方 Claude Code 使用指南
- **MiniMax API**：Token Plan 和 API 文档
- **Hook 系统**：Claude Code 的 hooks 机制
- **配置文件**：见 `~/.claude/AGENT-TEAMS-README.md`

---

## 快速参考

### 最常见的改动

```bash
# 1. 改变默认子 agent 模型
vim ~/.claude/agent-models.yaml
# 找到 sub_agents.default_model，改值

# 2. 为单个 agent 指定模型
vim ~/.claude/agent-models.yaml
# 在 agent_overrides 添加配置

# 3. 更新 Token
vim ~/.claude/.env
# 改 MINIMAX_TOKEN 的值

# 4. 验证改动
bash ~/.claude/test-agent-teams.sh
```

---

**版本**: 1.0  
**最后更新**: 2026-04-15  
**维护者**: 系统管理员  
**安全级别**: 已审核（无敏感信息暴露）
