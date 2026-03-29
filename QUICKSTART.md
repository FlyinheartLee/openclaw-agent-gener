# Agent Gener - 快速开始

用 AI 创造 AI - 快速创建独立 Agent 并绑定到飞书。

---

## 一键创建

最简单的方式，运行交互式向导：

```bash
~/.openclaw/skills/agentGener/scripts/agent-wizard.sh
```

按照提示输入：
1. Agent 名称
2. 用途描述
3. 性格模板
4. 飞书凭证

---

## 分步创建

### 步骤1: 创建 Agent 工作区

```bash
~/.openclaw/skills/agentGener/scripts/create-agent.sh \
  sales-assistant \
  professional
```

参数说明：
- `sales-assistant`: Agent 名称
- `professional`: 性格模板 (professional/friendly/precise/creative)

### 步骤2: 配置飞书绑定

```bash
~/.openclaw/skills/agentGener/scripts/config-feishu.sh \
  sales-assistant \
  "销售助手" \
  bot_sales \
  cli_xxxxxxxxxxxxxxxx \
  xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
```

参数说明：
- `sales-assistant`: Agent ID（英文标识）
- `"销售助手"`: Agent 显示名称
- `bot_sales`: 飞书账号 ID（用于 bindings 匹配）
- `cli_xxxxx`: 飞书 App ID
- `xxxxxx`: 飞书 App Secret
- `your-encrypt-key`: 飞书 Encrypt Key（可选）

### 步骤3: 手动更新 openclaw.json

编辑 `~/.openclaw/openclaw.json`，添加三部分配置：

#### 3.1 添加到 `agents.list`

```json
"list": [
  {
    "id": "main",
    "default": true,
    "name": "龙王",
    "workspace": "~/.openclaw/workspace",
    "agentDir": "~/.openclaw/agents/main/agent",
    "model": "tencent-coding-plan/kimi-k2.5"
  },
  {
    "id": "sales-assistant",
    "name": "销售助手",
    "workspace": "~/.openclaw/workspace_sales-assistant",
    "agentDir": "~/.openclaw/agents/sales-assistant/agent",
    "model": "tencent-coding-plan/kimi-k2.5"
  }
]
```

#### 3.2 添加到 `channels.feishu.accounts`

```json
"channels": {
  "feishu": {
    "enabled": true,
    "accounts": {
      "bot_main": {
        "appId": "cli_主应用id",
        "appSecret": "主应用secret"
      },
      "bot_sales": {
        "appId": "cli_新应用id",
        "appSecret": "新应用secret"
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

#### 3.3 添加到 `bindings`

```json
"bindings": [
  {
    "agentId": "main",
    "match": {
      "channel": "feishu",
      "accountId": "bot_main"
    }
  },
  {
    "agentId": "sales-assistant",
    "match": {
      "channel": "feishu",
      "accountId": "bot_sales"
    }
  }
]
```

### 步骤4: 重启 Gateway

```bash
openclaw gateway restart
```

### 步骤5: 开始使用

在飞书中：
1. 搜索并添加机器人
2. 开始对话！

---

## 获取飞书凭证

详见 `references/feishu-setup.md` 完整指南。

快速步骤：
1. 访问 https://open.feishu.cn/
2. 创建"企业自建应用"
3. 开启"机器人"能力
4. 复制 **App ID** 和 **App Secret**
5. 配置事件订阅，获取 **Encrypt Key**
6. 申请发布

---

## 工作区结构

创建的 Agent 具有独立工作区：

```
~/.openclaw/
├── workspace/                    # 主 Agent
│   ├── SOUL.md
│   ├── AGENTS.md
│   └── ...
│
└── workspace_sales-assistant/    # 新 Agent（平级）
    ├── SOUL.md          # 独立性格定义
    ├── AGENTS.md        # 独立工作流
    ├── USER.md          # 用户档案
    ├── TOOLS.md         # 工具配置
    ├── IDENTITY.md      # 身份定义
    ├── MEMORY.md        # 长期记忆
    └── memory/          # 每日记忆
```

**关键点**: 新 Agent 与主 Agent 完全隔离，互不干扰。

---

## 性格模板

| 模板 | 特点 | 适用场景 |
|------|------|----------|
| **professional** | 专业、高效、简洁 | 商务办公、销售助手 |
| **friendly** | 友好、温暖、耐心 | 客服、陪伴型助手 |
| **precise** | 严谨、准确、详细 | 技术研究、学术助手 |
| **creative** | 创意、幽默、跳跃 | 内容创作、娱乐 |

---

## 使用场景

### 场景1: 销售团队助手

```bash
./create-agent.sh sales-assistant professional
# 绑定到飞书销售群
```

### 场景2: 技术研究助手

```bash
./create-agent.sh tech-researcher precise
# 集成 stock-analysis 等技能
```

### 场景3: 客服机器人

```bash
./create-agent.sh customer-service friendly
# 7x24小时响应
```

---

## 管理多个 Agent

### 查看所有 Agent

```bash
ls ~/.openclaw/workspace_*
```

### 查看 Agent 配置

```bash
cat ~/.openclaw/openclaw.json | jq '.agents'
```

### 停止某个 Agent

编辑 `openclaw.json`，将对应 channel 的 `enabled` 设为 `false`。

### 删除 Agent

```bash
rm -rf ~/.openclaw/workspace_agent-name
# 然后从 openclaw.json 中移除配置
```

---

## 故障排查

### Agent 无法启动

```bash
# 查看日志
openclaw logs

# 检查配置
openclaw doctor
```

### 飞书收不到消息

检查清单：
- 事件订阅地址可访问
- 订阅了 `im.message.receive_v1` 事件
- Encrypt Key 配置正确
- 应用已发布

### 技能未加载

确保技能安装在主 workspace 或 agent 的 workspace 中。

---

## 设计理念

**用 AI 创造 AI**

- 主 Agent 作为"Agent 工厂"
- 每个新 Agent 独立运行、独立记忆
- 平级工作区，避免递归嵌套
- 简单配置，一键创建

**让 Agent 成为生产力工具，而非玩具。**
