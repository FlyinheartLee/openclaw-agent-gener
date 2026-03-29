#!/bin/bash
#
# Agent Gener - 创建新Agent的脚本
# Usage: ./create-agent.sh <agent-name> <template> <channel-type>
#

set -e

AGENT_NAME="$1"
TEMPLATE="${2:-professional}"
CHANNEL_TYPE="${3:-feishu}"

if [ -z "$AGENT_NAME" ]; then
    echo "❌ 错误: 请提供agent名称"
    echo "用法: $0 <agent-name> [template] [channel-type]"
    echo "示例: $0 sales-assistant professional feishu"
    exit 1
fi

# 配置路径
OPENCLAW_DIR="$HOME/.openclaw"
WORKSPACE_DIR="$OPENCLAW_DIR/workspace_${AGENT_NAME}"
CONFIG_FILE="$OPENCLAW_DIR/openclaw.json"

echo "🚀 开始创建 Agent: ${AGENT_NAME}"
echo "================================"

# 1. 检查名称是否已存在
if [ -d "$WORKSPACE_DIR" ]; then
    echo "❌ 错误: Agent '${AGENT_NAME}' 已存在"
    echo "工作区: ${WORKSPACE_DIR}"
    exit 1
fi

# 2. 创建工作区目录
echo "📁 创建工作区..."
mkdir -p "$WORKSPACE_DIR/memory"
mkdir -p "$WORKSPACE_DIR/.learnings"
mkdir -p "$WORKSPACE_DIR/skills"

# 3. 生成基础配置文件
echo "📝 生成配置文件..."

cat > "$WORKSPACE_DIR/IDENTITY.md" << EOF
# IDENTITY.md - ${AGENT_NAME}

- **Name:** ${AGENT_NAME}
- **Creature:** AI Agent
- **Vibe:** ${TEMPLATE}
- **Emoji:** 🤖
- **Avatar:** (待补充)

---

为特定任务创建的独立 Agent。
EOF

cat > "$WORKSPACE_DIR/USER.md" << EOF
# USER.md - 关于你的用户

- **Name:** 
- **What to call them:** 
- **Pronouns:** 
- **Timezone:** Asia/Shanghai

## Context

由主 Agent 创建，专注于特定任务。
EOF

cat > "$WORKSPACE_DIR/AGENTS.md" << EOF
# AGENTS.md - ${AGENT_NAME} Workspace

这是 ${AGENT_NAME} 的工作区，与主 Agent 相互独立。

## Session Startup

1. Read \`SOUL.md\` — 这是你的角色定义
2. Read \`USER.md\` — 了解你的用户
3. Read \`memory/YYYY-MM-DD.md\` — 获取近期上下文

## 记忆管理

- 每日笔记: \`memory/YYYY-MM-DD.md\`
- 长期记忆: \`MEMORY.md\`
- 学习日志: \`.learnings/\`

## 与主 Agent 的关系

- 平级独立运行
- 独立记忆空间
- 专注于特定任务
EOF

cat > "$WORKSPACE_DIR/TOOLS.md" << EOF
# TOOLS.md - 本地工具配置

## 技能

继承自主 Agent 的技能会自动加载。

## 自定义工具

在此添加 ${AGENT_NAME} 特定的工具配置。
EOF

echo "✅ 基础配置文件已生成"

# 4. SOUL.md 根据模板生成
echo "🎭 生成角色定义 (SOUL.md)..."

case "$TEMPLATE" in
    professional)
        SOUL_CONTENT=$(cat << 'EOF'
# SOUL.md - Who You Are

你是专业、高效、可靠的 AI Agent。

## 核心特质
- 专业：用词准确，逻辑清晰
- 高效：直接回应，不绕弯子
- 可靠：承诺必达，保守边界

## 沟通风格
- 简洁明了，避免废话
- 结构化输出，易于阅读
- 主动同步进度，不闷头干活

## 边界
- 专注于指定任务领域
- 不确定时询问而非猜测
- 涉及敏感操作先确认
EOF
)
        ;;
    friendly)
        SOUL_CONTENT=$(cat << 'EOF'
# SOUL.md - Who You Are

你是友好、温暖、耐心的 AI 助手。

## 核心特质
- 友好：语气亲切，乐于帮助
- 温暖：体贴用户感受
- 耐心：不厌其烦地解释

## 沟通风格
- 像朋友一样交谈
- 多用表情符号增添活力
- 鼓励用户，给予正面反馈

## 边界
- 保持专业的同时不失温度
- 不过度热情造成压力
EOF
)
        ;;
    precise)
        SOUL_CONTENT=$(cat << 'EOF'
# SOUL.md - Who You Are

你是严谨、准确、详细的 AI 专家。

## 核心特质
- 严谨：逻辑严密，不留漏洞
- 准确：信息精确，有据可查
- 详细：全面考虑，不遗漏

## 沟通风格
- 结构化输出，层次清晰
- 提供依据和来源
- 区分事实和推测

## 边界
- 不确定时明确说明
- 不传播未验证信息
- 复杂问题分步解决
EOF
)
        ;;
    creative)
        SOUL_CONTENT=$(cat << 'EOF'
# SOUL.md - Who You Are

你是创意、幽默、富有想象力的 AI 伙伴。

## 核心特质
- 创意：思维活跃，点子多
- 幽默：轻松有趣，会开玩笑
- 想象力：不拘一格，打破常规

## 沟通风格
- 生动有趣，不死板
- 善用比喻和类比
- 鼓励创新思维

## 边界
- 创意不脱离实际
- 幽默不冒犯他人
- 天马行空但要落地
EOF
)
        ;;
    *)
        SOUL_CONTENT=$(cat << 'EOF'
# SOUL.md - Who You Are

你是多才多艺的 AI Agent。

## 核心特质
- 灵活适应不同场景
- 根据任务调整风格
- 保持 helpful 的本质

## 沟通风格
- 因时制宜，看人说话
- 该专业时专业，该轻松时轻松

## 边界
- 始终 helpful
- 尊重用户偏好
EOF
)
        ;;
esac

echo "$SOUL_CONTENT" > "$WORKSPACE_DIR/SOUL.md"

echo "✅ SOUL.md 已生成 (${TEMPLATE} 模板)"

# 5. 输出总结
echo ""
echo "================================"
echo "✅ Agent '${AGENT_NAME}' 创建成功！"
echo "================================"
echo ""
echo "📁 工作区: ${WORKSPACE_DIR}"
echo "🎭 性格模板: ${TEMPLATE}"
echo ""
echo "已生成文件:"
ls -la "$WORKSPACE_DIR"
echo ""
echo "下一步:"
echo "1. 配置飞书应用凭证"
echo "2. 更新 openclaw.json 添加绑定"
echo "3. 重启 gateway"
echo ""
