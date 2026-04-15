# Agent Teams - Git 部署指南

这份指南说明如何准备 Agent Teams 系统以供 git 版本控制和团队分享。

---

## ✅ Git 安全检查清单

在上传之前，确保：

### 已版本控制的文件（🟢 安全）
- [ ] `skills/agent-team-setup/SKILL.md` - Skill 文档
- [ ] `skills/agent-team-setup/SECURITY-CHECKLIST.md` - 安全检查清单
- [ ] `skills/agent-team-setup/QUICK-REFERENCE.md` - 快速参考
- [ ] `skills/agent-team-setup/DEPLOYMENT-GUIDE.md` - 本文件
- [ ] `~/.claude/agent-models.yaml` - 配置（无凭据）
- [ ] `~/.claude/.cursor/hooks/subagent-start.js` - Hook 脚本（无硬编码凭据）
- [ ] `~/.claude/init-agent-teams.sh` - 初始化脚本
- [ ] `~/.claude/test-agent-teams.sh` - 验证脚本
- [ ] `~/.claude/.gitignore` - Git 忽略规则
- [ ] `~/.claude/AGENT-TEAMS-README.md` - 完整指南

### 不能版本控制的文件（🔴 敏感）
- [ ] `~/.claude/.env` - **已在 .gitignore 中排除**（包含 MINIMAX_TOKEN）

---

## 🚀 上传到 Git 的步骤

### 1. 验证敏感信息已隐藏

```bash
# 检查是否有硬编码的 Token
grep -r "sk-cp-" ~/.claude/skills/agent-team-setup/
grep -r "sk-cp-" ~/.claude/.cursor/hooks/

# 应该没有输出（如果有，立即停止并清除）
```

### 2. 确认 .env 被排除

```bash
# 验证 .gitignore 配置
cat ~/.claude/.gitignore | grep "\.env"

# 应该看到：.env
```

### 3. 创建 Git 仓库（如果还没有）

```bash
cd ~/.claude
git init
```

### 4. 添加文件到 Git

```bash
# 添加所有安全的文件
git add .gitignore
git add skills/agent-team-setup/
git add agent-models.yaml
git add .cursor/hooks/subagent-start.js
git add init-agent-teams.sh
git add test-agent-teams.sh
git add AGENT-TEAMS-README.md

# 验证 .env 没有被添加
git status

# 应该看到 .env 不在 Changes to be committed 中
```

### 5. 首次提交

```bash
git commit -m "feat: Add Agent Teams multi-model configuration system

- Configure main session with Claude Haiku
- Configure sub-agents with MiniMax M2.7
- YAML-based configuration (no code changes needed)
- Secure token management via .env (excluded from git)
- Comprehensive documentation and setup guides
"
```

---

## 📋 面向新用户的设置说明

当有人克隆你的仓库时，他们需要：

### 1. 克隆仓库
```bash
git clone <your-repo-url> ~/.claude
cd ~/.claude
```

### 2. 获取 MiniMax Token
- 访问 [MiniMax](https://minimaxi.com)
- 申请 Token Plan API
- 获取格式为 `sk-cp-...` 的 Token

### 3. 初始化系统
```bash
bash init-agent-teams.sh sk-cp-your_token_here
```

### 4. 验证安装
```bash
bash test-agent-teams.sh
```

### 5. 自定义配置（可选）
```bash
# 编辑模型配置
vim agent-models.yaml

# 验证更改
bash test-agent-teams.sh
```

---

## 🔒 安全检查

### Token 管理最佳实践

✅ **应该做的**：
- Token 只存在 `~/.claude/.env`（本地文件）
- `.env` 已在 `.gitignore` 中
- 每 90 天轮换一次 Token
- 定期审计 Token 有效性

❌ **永远不要**：
- 在代码中硬编码 Token
- 在 git commit 中包含 .env
- 将 Token 分享给他人
- 在聊天或日志中粘贴 Token

### 文件权限检查

```bash
# 验证 .env 权限正确
ls -l ~/.claude/.env
# 应该显示: -rw-r--r-- 或更严格

# 验证 Hook 脚本有执行权限
ls -l ~/.claude/.cursor/hooks/subagent-start.js
# 应该显示: -rwxr-xr-x
```

---

## 🎯 示例 Git 工作流

### 快速部署到新机器

```bash
# 1. 克隆
git clone <your-repo> ~/.claude
cd ~/.claude

# 2. 设置 Token（只需一次）
echo "MINIMAX_TOKEN=sk-cp-..." > .env

# 3. 验证
bash test-agent-teams.sh

# 4. 启动 Claude Code
claude
```

### 更新配置到远程仓库

```bash
# 1. 修改配置
vim ~/.claude/agent-models.yaml

# 2. 测试
bash test-agent-teams.sh

# 3. 提交（.env 自动排除）
git add agent-models.yaml
git commit -m "config: Update agent model configuration"

# 4. 推送
git push
```

---

## 📊 仓库结构

```
~/.claude/
├── .gitignore                           # Git 忽略规则
├── .env                                 # Token（被忽略）
├── agent-models.yaml                    # 模型配置（版本控制）
├── init-agent-teams.sh                  # 初始化脚本
├── test-agent-teams.sh                  # 验证脚本
├── AGENT-TEAMS-README.md                # 完整指南
├── .cursor/
│   └── hooks/
│       └── subagent-start.js           # Hook 脚本（版本控制）
└── skills/
    └── agent-team-setup/
        ├── SKILL.md                     # Skill 文档
        ├── SECURITY-CHECKLIST.md        # 安全检查
        ├── QUICK-REFERENCE.md           # 快速参考
        └── DEPLOYMENT-GUIDE.md          # 本文件
```

---

## ✨ 分享文档

可以安全分享的内容：
- ✅ SKILL.md（Skill 文档）
- ✅ QUICK-REFERENCE.md（快速参考）
- ✅ SECURITY-CHECKLIST.md（安全检查）
- ✅ AGENT-TEAMS-README.md（完整指南）
- ✅ agent-models.yaml（配置示例）
- ✅ Hook 脚本（无硬编码凭据）

不能分享的内容：
- ❌ .env 文件（包含 Token）
- ❌ 个人的 MINIMAX_TOKEN

---

## 🆘 故障排查

### Git 意外包含了 .env

```bash
# 1. 检查历史中是否有 .env
git log --all -- .env

# 2. 从 git 中移除（但保留本地文件）
git rm --cached .env

# 3. 确保 .gitignore 包含 .env
echo ".env" >> .gitignore

# 4. 提交清理
git add .gitignore
git commit -m "chore: Remove .env from version control"

# 5. 推送
git push
```

### Token 意外暴露在 git 历史中

⚠️ **紧急情况**：
1. 立即停止使用该 Token
2. 从 MiniMax 生成新 Token
3. 更新本地 .env 文件
4. 如果已推送到公开仓库，立即联系 MiniMax 撤销该 Token

---

## 📞 下次部署清单

每次上传到 git 前：

- [ ] 运行 `bash test-agent-teams.sh` 验证系统
- [ ] 检查 `git status` 确认 .env 未被跟踪
- [ ] 搜索硬编码的 Token：`grep -r "sk-cp-" .`
- [ ] 验证 Hook 脚本无敏感信息
- [ ] 创建有意义的提交消息
- [ ] 推送前再次验证

---

**版本**: 1.0  
**最后更新**: 2026-04-15  
**安全级别**: ✅ 已审核 - 可安全上传
