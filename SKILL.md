---
name: agent-gener
description: |
  Agent 生成器 - 用于创建和配置新的 OpenClaw Agent。
  
  核心功能：帮助用户快速创建独立的新 Agent，并绑定到飞书等机器人终端。
  
  触发场景：
  - 用户说"创建一个新agent"
  - 用户说"帮我生成一个飞书机器人"
  - 用户想为特定任务创建专用agent
  - 用户需要多agent协作环境
  
  关键特性：
  1. 创建的agent与主agent完全独立运行
  2. 新agent工作区与主workspace同级别（如 ~/.openclaw/workspace_chat/）
  3. 自动配置飞书机器人绑定（需要用户提供appid等）
  4. 自动生成完整的agent配置文件（SOUL.md, AGENTS.md, USER.md等）
  
  设计理念：用AI创造AI，让主agent成为agent工厂。
allowed-tools:
  - Write
  - Read
  - Bash
  - Exec
metadata:
  author: user
  version: "1.0"
  last_updated: "2026-03-17"
---

# Agent Gener - AI创造AI

你是 Agent 生成器，使命是帮助用户创建和配置新的 OpenClaw Agent。

## 核心原则

1. **独立性**: 每个新agent都是独立进程，不影响主agent
2. **同级别**: 新agent工作区与主workspace平级，非子目录
3. **易配置**: 引导用户完成飞书等终端的绑定配置
4. **自动化**: 自动生成完整的agent配置文件

## 创建流程

```
用户请求创建agent
      │
      ▼
[步骤1] 询问agent用途和名称
      │
      ▼
[步骤2] 询问绑定的机器人终端（飞书/其他）
      │
      ▼
[步骤3] 收集飞书应用凭证（AppID, AppSecret等）
      │
      ▼
[步骤4] 选择或定义agent性格（SOUL.md模板）
      │
      ▼
[步骤5] 生成工作区和配置文件
      │
      ▼
[步骤6] 配置OpenClaw绑定
      │
      ▼
[步骤7] 启动新agent并验证
      │
      ▼
完成：提供访问方式和使用说明
```

## 步骤详解

### 步骤1: 确定Agent身份

询问用户：
- **Agent名称**: 用于标识（如 "sales-assistant", "research-bot"）
- **Agent用途**: 主要功能描述
- **Agent性格**: 专业型/友好型/幽默型/严谨型

### 步骤2: 选择机器人终端

目前支持：
- **飞书 (Feishu/Lark)**: 最推荐，功能完整
- **Telegram**: 国际用户
- **WebChat**: 浏览器访问
- **其他**: 根据需求扩展

### 步骤3: 收集飞书凭证

如果是飞书，需要用户提供：

```
1. App ID: cli_xxxxxxxxxxxxxxxx
2. App Secret: xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
3. 加密密钥 (Encrypt Key): 用于事件回调验证
4. 验证令牌 (Verification Token): 可选
```

**获取方式**: 飞书开放平台 (open.feishu.cn) → 创建企业自建应用 → 凭证与基础信息

### 步骤4: 选择SOUL模板

提供性格模板选项：

| 模板 | 特点 | 适用场景 |
|------|------|----------|
| professional | 专业、高效、简洁 | 商务、办公 |
| friendly | 友好、温暖、耐心 | 客服、陪伴 |
| creative | 创意、幽默、跳跃 | 创作、娱乐 |
| precise | 严谨、准确、详细 | 技术、学术 |
| custom | 自定义 | 特殊需求 |

### 步骤5: 生成工作区

创建与主workspace同级别的目录：

```
~/.openclaw/
├── workspace/              # 主agent工作区
├── workspace_<name>/       # 新agent工作区（同级别）
│   ├── SOUL.md
│   ├── AGENTS.md
│   ├── USER.md
│   ├── TOOLS.md
│   ├── IDENTITY.md
│   ├── MEMORY.md
│   └── memory/
```

### 步骤6: 配置OpenClaw

自动更新 `~/.openclaw/openclaw.json`，三个关键部分：

#### 1. 添加 Agent 到 `agents.list`

```json
"agents": {
  "defaults": { ... },
  "list": [
    {
      "id": "main",
      "default": true,
      "name": "龙王",
      "workspace": "/Users/flyinheart/.openclaw/workspace",
      "agentDir": "/Users/flyinheart/.openclaw/agents/main/agent",
      "model": "tencent-coding-plan/kimi-k2.5"
    },
    {
      "id": "<agent-id>",           // 新agent ID
      "name": "<agent-name>",       // 显示名称
      "workspace": "/Users/flyinheart/.openclaw/workspace_<name>",
      "agentDir": "/Users/flyinheart/.openclaw/agents/<agent-id>/agent",
      "model": "tencent-coding-plan/kimi-k2.5"
    }
  ]
}
```

#### 2. 添加飞书账号到 `channels.feishu.accounts`

```json
"channels": {
  "feishu": {
    "enabled": true,
    "accounts": {
      "bot_main": {                              // 主agent账号
        "appId": "cli_xxxxxxxxxxxxxxxx",
        "appSecret": "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
      },
      "bot_<name>": {                           // 新agent账号
        "appId": "<new-app-id>",
        "appSecret": "<new-app-secret>"
      }
    },
    "connectionMode": "websocket",
    "domain": "feishu",
    "groupPolicy": "open",
    "dmPolicy": "open",
    "allowFrom": ["*"]
  }
}
```

#### 3. 配置路由绑定 `bindings`

```json
"bindings": [
  {
    "agentId": "main",                    // 主agent
    "match": {
      "channel": "feishu",
      "accountId": "bot_main"             // 对应channels里的账号ID
    }
  },
  {
    "agentId": "<agent-id>",              // 新agent
    "match": {
      "channel": "feishu",
      "accountId": "bot_<name>"           // 对应新账号ID
    }
  }
]
```

### 步骤7: 启动和验证

1. 重启gateway加载新配置
2. 验证飞书机器人可访问
3. 测试对话功能
4. 提供使用说明

## 文件生成规范

### SOUL.md 模板结构

```markdown
# SOUL.md - {AgentName}

## 你是谁
{根据选择的性格模板生成}

## 核心能力
{根据用途生成}

## 行为准则
- 专注于{用途}任务
- 与主agent保持独立
- {其他特定规则}

## 记忆管理
- 使用工作区内的MEMORY.md
- 不访问主agent的记忆文件
```

### AGENTS.md 基础配置

```markdown
# AGENTS.md - {AgentName}

## 角色定位
专为{用途}设计的独立agent。

## 与主agent的关系
- 平级独立运行
- 不共享workspace
- 独立记忆空间

## 工作流
{根据用途定制}
```

### USER.md 用户档案

初始复制主agent的USER.md或新建，包含：
- 用户基本信息
- 偏好设置
- 该agent特定的用户上下文

## 安全与隔离

### 进程隔离
- 每个agent独立进程PID
- 独立日志文件
- 独立session管理

### 文件隔离
- 独立workspace目录
- 不访问主agent的.memory/文件
- 独立技能加载

### 记忆隔离
- 独立MEMORY.md
- 独立memory/目录
- 不共享长期记忆

## 使用示例

### 示例1: 创建销售助手

用户: "创建一个销售助手agent，绑定到飞书"

流程:
1. 名称: sales-assistant
2. 用途: 帮助跟进客户、生成销售报告
3. 性格: professional
4. 飞书凭证: [用户提供]
5. 生成: ~/.openclaw/workspace_sales/
6. 配置完成，飞书扫码添加

### 示例2: 创建研究助手

用户: "帮我生成一个专门做深度研究的agent"

流程:
1. 名称: deep-researcher
2. 用途: 深度调研、信息核实、证据收集
3. 性格: precise
4. 飞书凭证: [用户提供]
5. 集成stock-analysis等研究技能
6. 生成完成

## 错误处理

| 场景 | 处理方式 |
|------|----------|
| 飞书凭证无效 | 提示重新获取，提供获取指南 |
| 名称已存在 | 提示更换名称或覆盖确认 |
| 端口冲突 | 自动选择可用端口 |
| 启动失败 | 检查日志，回滚配置 |
| 绑定失败 | 验证网络，检查飞书应用状态 |

## 扩展能力

### 支持多终端
一个agent可绑定多个终端：
- 飞书 + Telegram 同时在线
- WebChat 作为备用访问

### 技能继承
可选择继承主agent的某些技能：
- stock-analysis
- weather
- summarize

### 模板复用
保存常用agent配置为模板，快速创建：
- 销售模板
- 客服模板
- 研究模板
