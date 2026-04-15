# Agent Teams 安全检查清单

定期检查以确保 Agent Teams 配置的安全性。

## 🔒 Token 安全

- [ ] Token 存储在 `~/.claude/.env`（本地文件）
- [ ] `.env` 文件已加入 `.gitignore`
  ```bash
  grep "\.env" ~/.gitignore
  ```
- [ ] 从不在 `agent-models.yaml` 中包含 Token
- [ ] 从不在 git commit 中包含 Token
  ```bash
  git log --oneline | grep -i token  # 应该没有结果
  ```
- [ ] 从不在聊天、日志或文档中粘贴 Token
- [ ] Token 定期轮换（至少每3个月）

## 🔑 Secret 管理

检查是否有其他敏感信息暴露：

- [ ] 没有 API Key 在配置文件中
  ```bash
  grep -E "(api_key|apiKey|API_KEY|secret)" ~/.claude/agent-models.yaml
  # 应该没有结果
  ```
- [ ] 没有密码在 YAML 文件中
  ```bash
  grep -E "(password|passwd)" ~/.claude/agent-models.yaml
  # 应该没有结果
  ```
- [ ] Hook 脚本中没有硬编码的敏感信息
  ```bash
  grep -E "(Bearer|Authorization:|sk-)" ~/.claude/.cursor/hooks/subagent-start.js
  # 应该没有真实 Token
  ```

## 📁 文件权限

检查文件权限是否安全：

- [ ] `.env` 文件权限正确（仅所有者可读）
  ```bash
  ls -l ~/.claude/.env
  # 应该显示: -rw-r--r-- (或更严格)
  ```
- [ ] Hook 脚本有执行权限
  ```bash
  ls -l ~/.claude/.cursor/hooks/subagent-start.js
  # 应该显示: -rwxr-xr-x
  ```

## 🔍 配置审计

定期审计配置文件：

- [ ] 检查 `agent-models.yaml` 语法
  ```bash
  bash ~/.claude/test-agent-teams.sh
  ```
- [ ] 确认没有不必要的 agent 被启用
  ```bash
  grep "agents:" ~/.claude/agent-models.yaml
  ```
- [ ] 验证所有 agent 的模型配置合理
  ```bash
  cat ~/.claude/agent-models.yaml | grep -E "model:|reason:"
  ```

## 🚀 环境变量安全

检查环境变量是否安全：

- [ ] Token 不在全局环境变量中
  ```bash
  env | grep -i token
  # 应该没有结果（或仅 ~/.claude/.env 中）
  ```
- [ ] 没有 Token 被 Hook 日志记录
  ```bash
  # 在 Claude Code 运行中查看 [ECC] 日志
  # 应该看到: [ECC] Sub-agent [...] configured
  # 不应该看到: Token 或 sk-cp-xxx
  ```

## 📊 日志审计

检查日志中是否有敏感信息：

- [ ] Claude Code 日志中没有 Token
  ```bash
  # 运行后检查终端输出
  # 应该看到 [ECC] 消息，但不含真实 Token
  ```
- [ ] 没有将 `.env` 的内容打印到日志
  ```bash
  grep "MINIMAX_TOKEN=" ~/.claude/.env > /dev/null 2>&1
  # 仅确认文件存在，不打印内容
  ```

## 🔐 访问控制

- [ ] 只有当前用户可以访问 `~/.claude/.env`
  ```bash
  ls -l ~/.claude/.env | awk '{print $1, $3}'
  # 应该显示: -rw-r--r-- [user]
  ```
- [ ] `.claude` 目录权限合理
  ```bash
  ls -ld ~/.claude
  # 应该显示: drwxr-xr-x
  ```
- [ ] Token 不被其他进程读取
  ```bash
  ps aux | grep -v grep | grep -i "cat.*env\|token"
  # 应该没有结果
  ```

## 📝 代码审计

检查是否有意外的 Token 泄露代码：

- [ ] Hook 脚本中正确地读取 Token
  ```bash
  grep -A 5 "loadToken" ~/.claude/.cursor/hooks/subagent-start.js
  # 应该看到安全的文件读取
  ```
- [ ] Token 不被日志输出
  ```bash
  grep -E "console.log.*token|console.error.*token" \
    ~/.claude/.cursor/hooks/subagent-start.js
  # 应该没有结果
  ```

## 🔄 轮换检查

定期轮换 Token：

- [ ] Token 创建日期记录
  ```
  创建日期: ________
  轮换周期: 90 天
  下次轮换: ________
  ```
- [ ] 上次轮换日期
  ```
  上次轮换: ________
  轮换原因: [ ] 定期 [ ] 泄露 [ ] 其他
  ```

## 📋 合规检查

- [ ] 遵守组织的 Secret 管理政策
- [ ] 遵守数据保护和隐私规定
- [ ] Token 不被共享给团队成员
- [ ] 新成员被通知 Secret 管理规则
- [ ] 离职员工的 Token 已撤销或轮换

## 🆘 应急响应

如果怀疑 Token 泄露：

1. **立即**停止使用该 Token
2. 从 MiniMax 生成新 Token
3. 更新 `~/.claude/.env`：
   ```bash
   MINIMAX_TOKEN=sk-cp-new_token_here
   ```
4. 验证新 Token 有效：
   ```bash
   bash ~/.claude/test-agent-teams.sh
   ```
5. 检查旧 Token 的使用记录（如有日志）
6. 文档记录该事件：
   ```
   日期: ________
   发现方式: ________
   影响: ________
   轮换完成: ________
   ```

## 📞 安全联系

- **Token 问题**: 联系 MiniMax 支持
- **代码安全**: 内部安全团队
- **紧急响应**: 立即停止使用，生成新 Token

---

## 检查频率

| 检查项 | 频率 |
|--------|------|
| Token 有效性 | 每周 |
| 文件权限 | 每月 |
| 日志审计 | 每月 |
| 完整安全审查 | 每季度 |
| Token 轮换 | 每90天 |

---

## 最后检查时间

- 日期: ________
- 检查人: ________
- 结果: [ ] 通过 [ ] 失败（问题: ________）
- 签名: ________

---

**安全第一！定期检查确保 Agent Teams 系统的安全。**
