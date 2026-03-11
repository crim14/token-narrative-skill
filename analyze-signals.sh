#!/bin/bash
# analyze-signals.sh - 分析 OnchainOS 信号列表中的多个代币
# 用法：./analyze-signals.sh [数量] [chain]

set -e

COUNT="${1:-3}"
CHAIN="${2:-solana}"

# 配置
PUMP_API="https://frontend-api-v3.pump.fun/coins-v2"
TWITTER_API="https://ai.6551.io/open/twitter_search"
BEARER_TOKEN="${TWITTER_BEARER_TOKEN:-}"

# 读取配置文件的 token
if [ -z "$BEARER_TOKEN" ] && [ -f "$(dirname "$0")/config/twitter-auth.json" ]; then
    BEARER_TOKEN=$(cat "$(dirname "$0")/config/twitter-auth.json" | grep -o '"bearer_token"[[:space:]]*:[[:space:]]*"[^"]*"' | cut -d'"' -f4)
fi

echo "🦞 OnchainOS 信号叙事分析"
echo "━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 从 onchainos 获取信号列表
SIGNALS=$(onchainos market signal-list "$CHAIN" 2>/dev/null | grep -E '"tokenAddress"|"name"|"symbol"|"marketCapUsd"' | head -$((COUNT * 4)))

# 解析信号数据（简化处理，实际需要更健壮的 JSON 解析）
declare -a ADDRESSES
declare -a NAMES
declare -a SYMBOLS
declare -a CAPS

# 这里需要更复杂的解析逻辑，暂时用示例数据演示
echo "⚠️ 此脚本需要完整的 JSON 解析支持"
echo "建议直接在 OpenClaw 会话中使用 browser/exec 工具调用 API"
echo ""
echo "快速用法:"
echo "  curl -s \"\$PUMP_API/<合约地址>\" | jq '.'"
echo "  curl -s -X POST \"\$TWITTER_API\" -H \"Authorization: Bearer \$TOKEN\" -d '{\"keywords\": \"xxx\", \"maxResults\": 5}'"
