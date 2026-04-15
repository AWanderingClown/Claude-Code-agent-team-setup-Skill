# Claude Code Agent Teams Setup Skill

## 简介

**Claude Code Agent Teams** 是一个强大的多模型编排系统，让你能在 Claude Code 中灵活地为主会话和子 agents 分别配置不同的 LLM 模型。

### 核心特性

- 🎯 **配置驱动** — 一个 YAML 文件控制所有模型配置，无需改代码
- 🔄 **灵活策略** — 支持全局默认、分类配置、单个 agent 覆盖三层优先级
- 🔐 **安全存储** — API Token 存储在本地 `.env`，自动排除 git
- 🚀 **开箱即用** — 初始化脚本一键部署，验证脚本完整测试

### 架构

```
主会话（Main）
  └─ 轻量高效模型（如 Claude Haiku）
  
子 Agents（Workers）
  └─ 成本优化模型（如 MiniMax M2.7）
  
配置文件
  └─ agent-models.yaml（无需改代码）
```

---

## 🚀 快速开始

### 前置条件

1. 安装 Claude Code CLI（v1.0+）
2. 获取 MiniMax Token Plan API：访问 [minimaxi.com](https://minimaxi.com) 申请

### 第一次使用

```bash
# 1. 初始化系统（创建 .env 并设置 Token）
bash init-agent-teams.sh sk-cp-your_token_here

# 2. 验证安装
bash test-agent-teams.sh

# 3. 启动 Claude Code
claude
```

### 改变模型配置

所有配置都在 `agent-models.yaml` 中：

```yaml
# 主会话使用 Haiku
main_session:
  model: "haiku"

# 子 agents 默认使用 MiniMax
sub_agents:
  default_model: "minimax-m2.7"

# 特定 agent 可覆盖
agent_overrides:
  planner:
    model: "claude-opus-4-6"
    reason: "规划任务需要最强推理"
```

改完后，重启 Claude Code 即可生效。

---

## 📁 文件结构

```
.
├── README.md                          # 本文件
├── .gitignore                         # 排除 .env 文件
├── agent-models.yaml                  # 📝 核心配置（改这个）
├── init-agent-teams.sh                # 初始化脚本
├── test-agent-teams.sh                # 验证脚本
├── hooks/
│   └── subagent-start.js              # Hook 脚本参考
└── skills/
    └── agent-team-setup/
        ├── SKILL.md                   # 完整 Skill 文档
        ├── SECURITY-CHECKLIST.md      # 安全检查清单
        ├── QUICK-REFERENCE.md         # 快速参考卡片
        └── DEPLOYMENT-GUIDE.md        # Git 部署指南
```

---

## 📚 文档

### 核心文档

- **[SKILL.md](skills/agent-team-setup/SKILL.md)** — 完整功能说明和使用场景
- **[QUICK-REFERENCE.md](skills/agent-team-setup/QUICK-REFERENCE.md)** — 快速查询和常用配置
- **[SECURITY-CHECKLIST.md](skills/agent-team-setup/SECURITY-CHECKLIST.md)** — 安全审计清单

### 参考文件

- **[DEPLOYMENT-GUIDE.md](skills/agent-team-setup/DEPLOYMENT-GUIDE.md)** — Git 部署和分享指南
- **[agent-models.yaml](agent-models.yaml)** — 配置文件示例
- **[hooks/subagent-start.js](hooks/subagent-start.js)** — Hook 脚本实现参考

---

## 🎯 使用场景

### 场景 1：成本优化
主会话用高能力模型，子 agents 用轻量模型

```yaml
main_session:
  model: "sonnet"  # 协调任务

sub_agents:
  default_model: "minimax-m2.7"  # 执行任务
```

### 场景 2：混合策略
按功能类型分配不同模型

```yaml
agent_categories:
  planning:
    agents: ["planner", "architect"]
    model: "claude-opus-4-6"  # 规划需要强推理
  
  testing:
    agents: ["tdd-guide", "e2e-runner"]
    model: "minimax-m2.7"  # 测试是轻量工作
```

### 场景 3：特殊 agents
为特定 agent 配置最优模型

```yaml
agent_overrides:
  security-reviewer:
    model: "claude-sonnet-4-6"
    reason: "安全审查需要深度分析"
```

---

## 🔑 Token 管理

### 初次设置
```bash
bash init-agent-teams.sh sk-cp-your_token_here
```

### 更新 Token（定期轮换）
编辑 `~/.claude/.env`：
```bash
MINIMAX_TOKEN=sk-cp-new_token_here
```

验证：
```bash
bash test-agent-teams.sh
```

### 安全提醒

⚠️ **重要**：
- Token 只存在 `~/.claude/.env`（本地文件）
- `.env` 已加入 `.gitignore`，**不会被提交到 git**
- 不要在代码中硬编码 Token
- 如果 Token 泄露，立即轮换新的

更详细的安全规范见 [SECURITY-CHECKLIST.md](skills/agent-team-setup/SECURITY-CHECKLIST.md)

---

## 🧪 验证和故障排查

### 验证系统
```bash
bash test-agent-teams.sh
```

这会检查：
- 配置文件存在和格式正确
- `.env` 和 Token 有效
- Hook 脚本正常
- 环境变量注入成功

### 常见问题

| 问题 | 解决方案 |
|------|---------|
| 子 agents 用错模型 | 检查 `agent-models.yaml` 语法，确认 agent 名称匹配 |
| Hook 未执行 | 运行 `bash test-agent-teams.sh` 排查，检查权限 |
| Token 过期 | 从 MiniMax 生成新 Token，更新 `.env` |

详细排查见 [SKILL.md](skills/agent-team-setup/SKILL.md) 的故障排查部分。

---

## 📦 安装到 Claude Code

### 方法 1：手动复制（推荐）
将此仓库复制到 Claude Code 的 skills 目录：

```bash
git clone https://github.com/你的用户名/Claude-Code-agent-team-setup-Skill.git \
  ~/.claude/skills/agent-team-setup

# 初始化
bash ~/.claude/init-agent-teams.sh sk-cp-your_token
```

### 方法 2：作为参考
使用此仓库作为文档和配置参考，手动操作。

---

## 🏗️ 架构原理

### 工作流程

```
1. 启动 Claude Code
   ↓
2. 创建子 agent（如 code-reviewer）
   ↓
3. ~/.claude/.cursor/hooks/subagent-start.js Hook 拦截
   ↓
4. 从 agent-models.yaml 读取配置
   ↓
5. 根据 agent 名称和优先级确定模型
   ↓
6. 注入环境变量（API 端点、Token、模型名称）
   ↓
7. 子 agent 以指定模型启动
```

### 配置优先级

当多个配置规则重叠时，按以下优先级应用：

1. **agent_overrides** — 单个 agent 的特定配置（最高）
2. **agent_categories** — 功能分类配置
3. **default_model** — 全局默认模型（最低）

---

## 💡 最佳实践

1. **分类管理** — 用 `agent_categories` 按功能（规划、测试、审查）分组
2. **记录理由** — 在每个配置中添加 `reason` 字段说明模型选择
3. **定期验证** — 改配置后运行 `bash test-agent-teams.sh`
4. **监控日志** — 观察 Claude Code 输出中的 `[ECC]` 消息确认模型

---

## 🔒 安全

此系统遵循最高的安全标准：

- ✅ API Token 存储在本地（`.env`）
- ✅ 自动排除 git 版本控制（`.gitignore`）
- ✅ 无硬编码凭据
- ✅ Hook 脚本安全地读取和注入 Token
- ✅ 敏感信息不在日志中输出

详见 [SECURITY-CHECKLIST.md](skills/agent-team-setup/SECURITY-CHECKLIST.md)

---

## 📞 支持

### 获取帮助

1. 查看 [QUICK-REFERENCE.md](skills/agent-team-setup/QUICK-REFERENCE.md) 快速查询
2. 阅读 [SKILL.md](skills/agent-team-setup/SKILL.md) 详细说明
3. 运行 `bash test-agent-teams.sh` 诊断问题

### 反馈和贡献

欢迎提交 Issue 和 Pull Request！

---

## 📄 许可证

MIT License — 自由使用和修改

---

## 相关链接

- [Claude Code 官方文档](https://claude.com/claude-code)
- [MiniMax API 文档](https://minimaxi.com)
- [Skill 开发指南](https://docs.claude.com/skills)

---

**版本**: 1.0  
**最后更新**: 2026-04-15  
**维护者**: 邵一桐  
**状态**: ✅ 生产就绪
