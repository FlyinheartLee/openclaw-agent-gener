#!/bin/bash
#
# Agent Gener - 交互式创建向导
# Usage: ./agent-wizard.sh
#

set -e

echo "🚀 Agent Gener - AI 创造 AI"
echo "================================"
echo ""
echo "欢迎使用 Agent 创建向导！"
echo "我将引导你完成新 Agent 的创建和配置。"
echo ""

# 步骤1: Agent名称
echo "步骤 1/5: Agent 身份"
echo "--------------------"
read -p "请输入 Agent 名称 (小写字母、数字、连字符): " AGENT_NAME

if [ -z "$AGENT_NAME" ]; then
    echo "❌ 名称不能为空"
    exit 1
fi

# 验证名称格式
if ! [[ "$AGENT_NAME" =~ ^[a-z0-9-]+$ ]]; then
    echo "❌ 名称只能包含小写字母、数字和连字符"
    exit 1
fi

# 检查是否已存在
WORKSPACE_DIR="$HOME/.openclaw/workspace_${AGENT_NAME}"
if [ -d "$WORKSPACE_DIR" ]; then
    echo "❌ Agent '${AGENT_NAME}' 已存在"
    read -p "是否覆盖? (y/N): " OVERWRITE
    if [[ ! "$OVERWRITE" =~ ^[Yy]$ ]]; then
        echo "已取消"
        exit 0
    fi
    rm -rf "$WORKSPACE_DIR"
fi

echo ""
read -p "Agent 用途描述: " AGENT_PURPOSE

echo ""
echo "步骤 2/5: 选择性格模板"
echo "--------------------"
echo ""
echo "1) professional - 专业、高效、简洁 (商务办公)"
echo "2) friendly   - 友好、温暖、耐心 (客服陪伴)"
echo "3) precise    - 严谨、准确、详细 (技术学术)"
echo "4) creative   - 创意、幽默、跳跃 (创作娱乐)"
echo "5) custom     - 后续自定义"
echo ""
read -p "请选择 (1-5) [默认: 1]: " TEMPLATE_CHOICE

case "$TEMPLATE_CHOICE" in
    2) TEMPLATE="friendly" ;;
    3) TEMPLATE="precise" ;;
    4) TEMPLATE="creative" ;;
    5) TEMPLATE="custom" ;;
    *) TEMPLATE="professional" ;;
esac

echo "已选择: ${TEMPLATE}"

echo ""
echo "步骤 3/5: 机器人终端"
echo "--------------------"
echo ""
echo "1) 飞书 (Feishu) - 推荐，功能完整"
echo "2) Telegram - 国际用户"
echo "3) WebChat - 浏览器访问"
echo "4) 暂不配置 - 稍后手动设置"
echo ""
read -p "请选择 (1-4) [默认: 1]: " CHANNEL_CHOICE

case "$CHANNEL_CHOICE" in
    2) CHANNEL="telegram" ;;
    3) CHANNEL="webchat" ;;
    4) CHANNEL="none" ;;
    *) CHANNEL="feishu" ;;
esac

echo "已选择: ${CHANNEL}"

# 如果选择了飞书，收集凭证
if [ "$CHANNEL" = "feishu" ]; then
    echo ""
    echo "步骤 4/5: 飞书应用凭证"
    echo "--------------------"
    echo ""
    echo "请在飞书开放平台 (open.feishu.cn) 获取以下信息:"
    echo ""
    read -p "App ID (如: cli_xxxxxxxxxxxxxxxx): " FEISHU_APP_ID
    read -s -p "App Secret: " FEISHU_APP_SECRET
    echo ""
    read -p "Encrypt Key (可选): " FEISHU_ENCRYPT_KEY
    
    if [ -z "$FEISHU_APP_ID" ] || [ -z "$FEISHU_APP_SECRET" ]; then
        echo "⚠️  凭证不完整，将跳过飞书配置"
        CHANNEL="none"
    fi
fi

echo ""
echo "步骤 5/5: 确认"
echo "--------------------"
echo ""
echo "即将创建以下 Agent:"
echo "  名称: ${AGENT_NAME}"
echo "  用途: ${AGENT_PURPOSE:-未指定}"
echo "  性格: ${TEMPLATE}"
echo "  终端: ${CHANNEL}"
echo "  工作区: ${WORKSPACE_DIR}"
echo ""
read -p "确认创建? (Y/n): " CONFIRM

if [[ ! "$CONFIRM" =~ ^[Yy]$ ]] && [ -n "$CONFIRM" ]; then
    echo "已取消"
    exit 0
fi

# 执行创建
echo ""
echo "🚀 开始创建..."
echo ""

# 获取脚本目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 创建工作区
"${SCRIPT_DIR}/create-agent.sh" "$AGENT_NAME" "$TEMPLATE"

# 如果配置了飞书，显示配置信息
if [ "$CHANNEL" = "feishu" ]; then
    echo ""
    "${SCRIPT_DIR}/config-feishu.sh" "$AGENT_NAME" "$FEISHU_APP_ID" "$FEISHU_APP_SECRET" "$FEISHU_ENCRYPT_KEY"
fi

echo ""
echo "================================"
echo "✅ Agent '${AGENT_NAME}' 创建完成！"
echo "================================"
echo ""
echo "📁 工作区: ${WORKSPACE_DIR}"
echo ""
if [ "$CHANNEL" = "feishu" ]; then
    echo "🤖 飞书机器人: 请完成上述配置并重启 gateway"
    echo ""
    echo "使用方式:"
    echo "  1. 在飞书中添加该应用"
    echo "  2. 在单聊或群聊中 @机器人"
    echo "  3. 开始对话！"
else
    echo "🤖 机器人终端: 未配置"
    echo "  稍后可通过 config-feishu.sh 配置"
fi

echo ""
echo "管理命令:"
echo "  查看日志: tail -f ~/.openclaw/logs/${AGENT_NAME}.log"
echo "  编辑配置: open ~/.openclaw/openclaw.json"
echo "  重启服务: openclaw gateway restart"
echo ""
