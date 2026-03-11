#!/bin/bash
# analyze-token.sh - 分析单个 Pump.fun 代币叙事
# 用法：./analyze-token.sh <合约地址>

set -e

TOKEN_ADDRESS="$1"
if [ -z "$TOKEN_ADDRESS" ]; then
    echo "用法：$0 <合约地址>"
    exit 1
fi

# 配置
PUMP_API="https://frontend-api-v3.pump.fun/coins-v2"
TWITTER_API="https://ai.6551.io/open/twitter_search"
BEARER_TOKEN="${TWITTER_BEARER_TOKEN:-}"

# 读取配置文件的 token
if [ -z "$BEARER_TOKEN" ] && [ -f "$(dirname "$0")/config/twitter-auth.json" ]; then
    BEARER_TOKEN=$(cat "$(dirname "$0")/config/twitter-auth.json" | grep -o '"bearer_token"[[:space:]]*:[[:space:]]*"[^"]*"' | cut -d'"' -f4)
fi

echo "🔍 分析代币：$TOKEN_ADDRESS"
echo ""

# 1. 调用 Pump.fun API
echo "📊 获取 Pump.fun 数据..."
PUMP_DATA=$(curl -s "$PUMP_API/$TOKEN_ADDRESS")

if [ -z "$PUMP_DATA" ] || echo "$PUMP_DATA" | grep -q '"initialized":false'; then
    echo "❌ 不是 Pump.fun 代币或 API 返回空数据"
    exit 1
fi

# 提取基本信息
NAME=$(echo "$PUMP_DATA" | grep -o '"name":"[^"]*"' | head -1 | cut -d'"' -f4)
SYMBOL=$(echo "$PUMP_DATA" | grep -o '"symbol":"[^"]*"' | head -1 | cut -d'"' -f4)
DESCRIPTION=$(echo "$PUMP_DATA" | grep -o '"description":"[^"]*"' | head -1 | cut -d'"' -f4)
MARKET_CAP=$(echo "$PUMP_DATA" | grep -o '"usd_market_cap":[0-9.]*' | cut -d':' -f2)
TWITTER_URL=$(echo "$PUMP_DATA" | grep -o '"twitter":"[^"]*"' | head -1 | cut -d'"' -f4)
WEBSITE_URL=$(echo "$PUMP_DATA" | grep -o '"website":"[^"]*"' | head -1 | cut -d'"' -f4)

# 转换市值为 K 单位
MARKET_CAP_K=$(echo "$MARKET_CAP" | awk '{printf "%.0f", $1/1000}')

echo "✅ 代币：$NAME ($SYMBOL)"
echo "✅ 市值：${MARKET_CAP_K}K"
echo ""

# 2. 调用 Twitter Search API
if [ -n "$BEARER_TOKEN" ]; then
    echo "🐦 搜索 Twitter 叙事..."
    KEYWORDS="$NAME $SYMBOL solana token"
    TWITTER_DATA=$(curl -s -X POST "$TWITTER_API" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $BEARER_TOKEN" \
        -d "{\"keywords\": \"$KEYWORDS\", \"maxResults\": 5}")
    
    # 提取推文数据（简化处理）
    TWEET_COUNT=$(echo "$TWITTER_DATA" | grep -o '"id":"[0-9]*"' | wc -l)
    echo "✅ 找到 $TWEET_COUNT 条相关推文"
else
    echo "⚠️ 未配置 Twitter API token，跳过搜索"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 3. 输出分析报告
echo "🦞 Onchainos 信号叙事分析"
echo ""
echo "### $NAME ($SYMBOL)"
echo "**合约**: \`$TOKEN_ADDRESS\`"
echo "**市值**: ${MARKET_CAP_K}K  **推特**: ${TWITTER_URL:-无}  **官网**: ${WEBSITE_URL:-无}"
echo ""
echo "**【核心叙事】**"
if [ -n "$DESCRIPTION" ]; then
    echo "$DESCRIPTION"
else
    echo "（待补充 - 需要手动分析 Twitter 数据）"
fi
echo ""
echo "**【叙事验证】**"
echo "✅ Pump.fun 已收录"
[ -n "$TWITTER_URL" ] && echo "✅ Twitter 社区链接存在"
[ -n "$WEBSITE_URL" ] && echo "✅ 官网链接存在"
echo "⚠️ 需要进一步验证社区活跃度"
echo ""

# 4. 记录到 memory 文件
MEMORY_FILE="/home/bz/.openclaw/workspace/memory/$(date +%Y-%m-%d).md"
mkdir -p "$(dirname "$MEMORY_FILE")"

cat >> "$MEMORY_FILE" << EOF

---

## Token Narrative Analysis - $(date +%Y-%m-%d %H:%M)

### $NAME ($SYMBOL)
- **合约**: $TOKEN_ADDRESS
- **市值**: ${MARKET_CAP_K}K
- **推特**: ${TWITTER_URL:-无}
- **官网**: ${WEBSITE_URL:-无}
- **描述**: $DESCRIPTION

---
EOF

echo "📝 已记录到 $MEMORY_FILE"
