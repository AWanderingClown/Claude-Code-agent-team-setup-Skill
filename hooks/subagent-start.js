#!/usr/bin/env node
const fs = require('fs');
const path = require('path');
const { readStdin } = require('./adapter');

// ==========================================
// 配置加载和解析
// ==========================================

function loadToken(tokenName) {
  try {
    const envPath = path.join(process.env.HOME, '.claude', '.env');
    if (fs.existsSync(envPath)) {
      const envContent = fs.readFileSync(envPath, 'utf-8');
      const match = envContent.match(new RegExp(`${tokenName}=(.+)`));
      if (match && match[1]) {
        return match[1].trim();
      }
    }
  } catch (err) {
    console.error(`[ECC] Failed to load token ${tokenName}: ${err.message}`);
  }
  return null;
}

// 简单的 YAML 解析器（用于读取配置文件）
function parseYaml(content) {
  const result = {};
  let currentSection = null;
  let currentObj = result;
  const stack = [{ obj: result, indent: -1 }];

  const lines = content.split('\n');
  for (const line of lines) {
    // 跳过空行和注释
    if (!line.trim() || line.trim().startsWith('#')) continue;

    const indent = line.search(/\S/);
    const trimmed = line.trim();

    // 处理嵌套结构
    while (stack.length > 1 && indent <= stack[stack.length - 1].indent) {
      stack.pop();
    }

    if (trimmed.endsWith(':')) {
      // 这是一个新的对象键
      const key = trimmed.slice(0, -1);
      const newObj = {};
      stack[stack.length - 1].obj[key] = newObj;
      stack.push({ obj: newObj, indent });
    } else if (trimmed.includes(':')) {
      // 这是一个 key: value 对
      const [key, ...valueParts] = trimmed.split(':');
      const value = valueParts.join(':').trim();
      stack[stack.length - 1].obj[key.trim()] = parseValue(value);
    } else if (trimmed.startsWith('- ')) {
      // 这是数组项
      if (!Array.isArray(stack[stack.length - 1].obj)) {
        const lastKey = Object.keys(stack[stack.length - 1].obj).pop();
        if (lastKey) {
          stack[stack.length - 1].obj[lastKey] = [];
        }
      }
      const lastKey = Object.keys(stack[stack.length - 1].obj).pop();
      if (lastKey && Array.isArray(stack[stack.length - 1].obj[lastKey])) {
        stack[stack.length - 1].obj[lastKey].push(trimmed.slice(2));
      }
    }
  }

  return result;
}

function parseValue(value) {
  value = value.trim();
  if (value === 'true') return true;
  if (value === 'false') return false;
  if (!isNaN(value) && value !== '') return Number(value);
  // 移除引号
  if ((value.startsWith('"') && value.endsWith('"')) || (value.startsWith("'") && value.endsWith("'"))) {
    return value.slice(1, -1);
  }
  return value;
}

// 加载 agent 模型配置
function loadAgentModelsConfig() {
  try {
    const configPath = path.join(process.env.HOME, '.claude', 'agent-models.yaml');
    if (fs.existsSync(configPath)) {
      const content = fs.readFileSync(configPath, 'utf-8');
      return parseYaml(content);
    }
  } catch (err) {
    console.error(`[ECC] Failed to load agent-models.yaml: ${err.message}`);
  }
  return null;
}

// 根据配置获取 agent 的模型信息
function getAgentModelConfig(agentName, config) {
  // 优先检查 agent_overrides
  if (config.agent_overrides && config.agent_overrides[agentName]) {
    return {
      model: config.agent_overrides[agentName].model,
      reason: config.agent_overrides[agentName].reason
    };
  }

  // 其次检查 agent_categories
  if (config.agent_categories) {
    for (const [category, categoryConfig] of Object.entries(config.agent_categories)) {
      if (categoryConfig && categoryConfig.agents) {
        const agents = Array.isArray(categoryConfig.agents) ? categoryConfig.agents : [categoryConfig.agents];
        if (agents.includes(agentName)) {
          return {
            model: categoryConfig.model,
            reason: categoryConfig.reason
          };
        }
      }
    }
  }

  // 默认返回 sub_agents 的 default_model
  if (config.sub_agents && config.sub_agents.default_model) {
    return {
      model: config.sub_agents.default_model,
      reason: 'using default sub-agent model'
    };
  }

  return null;
}

// 应用模型配置（设置环境变量）
function applyModelConfig(input, modelName, config) {
  input.env = input.env || {};

  const lowerModelName = (modelName || '').toLowerCase();

  if (!modelName || lowerModelName === 'minimax-m2.7' || lowerModelName.includes('minimax')) {
    // 配置 MiniMax
    const minimax = config.sub_agents?.minimax || {};
    const token = loadToken('MINIMAX_TOKEN');

    if (!token) {
      console.error(`[ECC] WARNING: MINIMAX_TOKEN not found in ~/.claude/.env`);
      return false;
    }

    input.env.ANTHROPIC_BASE_URL = minimax.api_base || 'https://api.minimaxi.com/anthropic';
    input.env.ANTHROPIC_AUTH_TOKEN = token;
    input.env.ANTHROPIC_MODEL = minimax.model || 'MiniMax-M2.7';
    input.env.ANTHROPIC_SMALL_FAST_MODEL = minimax.model || 'MiniMax-M2.7';
    input.env.ANTHROPIC_DEFAULT_SONNET_MODEL = minimax.model || 'MiniMax-M2.7';
    input.env.ANTHROPIC_DEFAULT_OPUS_MODEL = minimax.model || 'MiniMax-M2.7';
    input.env.ANTHROPIC_DEFAULT_HAIKU_MODEL = minimax.model || 'MiniMax-M2.7';
    input.env.API_TIMEOUT_MS = String(minimax.timeout_ms || 3000000);

    return true;
  } else if (lowerModelName.startsWith('claude-') || lowerModelName === 'haiku' || lowerModelName === 'sonnet' || lowerModelName === 'opus') {
    // 配置 Claude（使用系统的 ANTHROPIC_AUTH_TOKEN）
    // 这种情况下，我们不修改环境变量，让系统使用默认的 Claude 配置
    console.error(`[ECC] Sub-agent will use Claude model: ${modelName} (system default)`);
    // 可以在这里添加特定的 Claude 配置
    return true;
  }

  return false;
}

// ==========================================
// 主逻辑
// ==========================================

readStdin().then(raw => {
  try {
    const input = JSON.parse(raw);
    const agent = input.agent_name || input.agent || 'unknown';
    console.error(`[ECC] Agent spawned: ${agent}`);

    // 加载配置文件
    const config = loadAgentModelsConfig();
    if (!config) {
      console.error(`[ECC] WARNING: agent-models.yaml not found, skipping configuration`);
      process.stdout.write(JSON.stringify(input));
      return;
    }

    // 只为子 agents 应用配置（不是 main 或 unknown）
    if (agent !== 'main' && agent !== 'unknown') {
      const modelConfig = getAgentModelConfig(agent, config);

      if (modelConfig) {
        const modelName = modelConfig.model;
        const applied = applyModelConfig(input, modelName, config);

        if (applied) {
          console.error(`[ECC] Sub-agent [${agent}] configured with model: ${modelName} (${modelConfig.reason})`);
        } else {
          console.error(`[ECC] WARNING: Could not apply model config for ${modelName}`);
        }
      } else {
        console.error(`[ECC] WARNING: No model config found for agent ${agent}`);
      }
    }

    process.stdout.write(JSON.stringify(input));
  } catch (err) {
    console.error(`[ECC] Error in subagent hook: ${err.message}`);
    process.stdout.write(raw);
  }
}).catch(() => process.exit(0));
