#!/bin/bash
#
# 配置飞书 Channel 绑定 - 使用 OpenClaw 多账号方式
# Usage: ./config-feishu.sh <agent-id> <agent-name> <account-id> <app-id> <app-secret>
#
# 示例: ./config-feishu.sh stock-analyst "股票分析师" bot_stock cli_xxx secret_xxx
#

set -e

AGENT_ID="$1"
AGENT_NAME="$2"
ACCOUNT_ID="$3"
APP_ID="$4"
APP_SECRET="$5"

if [ -z "$AGENT_ID" ] || [ -z "$AGENT_NAME" ] || [ -z "$ACCOUNT_ID" ] || [ -z "$APP_ID" ] || [ -z "$APP_SECRET" ]; then
    echo "❌ 错误: 参数不完整"
    echo "用法: $0 <agent-id> <agent-name> <account-id> <app-id> <app-secret>"
    echo "示例: $0 stock-analyst '股票分析师' bot_stock cli_a93394cea1f8dcc4 rPaT68..."
    exit 1
fi

CONFIG_FILE="$HOME/.openclaw/openclaw.json"
WORKSPACE_DIR="$HOME/.openclaw/workspace_${AGENT_ID}"

echo "🔧 配置飞书绑定: ${AGENT_NAME}"
echo "================================"
echo ""
echo "Agent ID: ${AGENT_ID}"
echo "Agent Name: ${AGENT_NAME}"
echo "Account ID: ${ACCOUNT_ID}"
echo "App ID: ${APP_ID}"
echo ""

# 验证 openclaw.json 存在
if [ ! -f "$CONFIG_FILE" ]; then
    echo "❌ 错误: 找不到 ${CONFIG_FILE}"
    exit 1
fi

# 备份配置
cp "$CONFIG_FILE" "${CONFIG_FILE}.backup.$(date +%Y%m%d%H%M%S)"
echo "💾 已备份原配置"
echo ""

# 检查工作区存在
if [ ! -d "$WORKSPACE_DIR" ]; then
    echo "❌ 错误: 找不到工作区 ${WORKSPACE_DIR}"
    echo "请先运行 create-agent.sh 创建 Agent"
    exit 1
fi

echo "✅ 检查通过，开始配置..."
echo ""

# 生成配置片段
echo "请手动将以下配置添加到 ${CONFIG_FILE}:"
echo ""
echo "========== 1. 添加到 agents.list =========="
cat << EOF
    {
      "id": "${AGENT_ID}",
      "name": "${AGENT_NAME}",
      "workspace": "${WORKSPACE_DIR}",
      "agentDir": "${HOME}/.openclaw/agents/${AGENT_ID}/agent",
      "model": "tencent-coding-plan/kimi-k2.5"
    }
EOF

echo ""
echo "========== 2. 添加到 channels.feishu.accounts =========="
cat << EOF
      "${ACCOUNT_ID}": {
        "appId": "${APP_ID}",
        "appSecret": "${APP_SECRET}"
      }
EOF

echo ""
echo "========== 3. 添加到 bindings =========="
cat << EOF
    {
      "agentId": "${AGENT_ID}",
      "match": {
        "channel": "feishu",
        "accountId": "${ACCOUNT_ID}"
      }
    }
EOF

echo ""
echo "================================"
echo "⚠️  重要提醒:"
echo "================================"
echo ""
echo "1. 编辑 ${CONFIG_FILE}"
echo "2. 确保 JSON 格式正确（注意逗号）"
echo "3. 运行: openclaw gateway restart"
echo "4. 在飞书开放平台配置事件订阅:"
echo "   https://your-domain/webhook/feishu"
echo ""
echo "飞书配置检查清单:"
echo "  ✅ 凭证与基础信息 - App ID 和 Secret"
echo "  ✅ 事件订阅 - 配置请求地址"
echo "  ✅ 权限管理 - 添加机器人相关权限"
echo "  ✅ 版本管理与发布 - 创建版本并申请发布"
echo ""
echo "完成后，在飞书中 @${AGENT_NAME} 即可对话！"
