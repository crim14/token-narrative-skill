#!/bin/bash
# onchainos-signals.sh - 从 OnchainOS 获取信号并分析叙事
# 用法：./onchainos-signals.sh [数量]

set -e

COUNT="${1:-3}"
BEARER_TOKEN="${TWITTER_BEARER_TOKEN:-eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyIjoidnRjV3NvVUFqTEV3amY3Q0w2bmRiY2JTVFBzTmgyZ21LbzNONDJXSERHVSIsIm5vbmNlIjoiYTUxOTYwZWQtMjdiMi00ZThkLWI0NmYtZTIwNjE5MTRhNzM3IiwiaWF0IjoxNzcyMTE4OTY4LCJqdGkiOiI1Mzg3MGQ3MS1kYTIxLTRiOGMtYWEzYi02NmFhM2QzZjQxNWIifQ.x3J1BXLYtwDjbCpACmixotb7mgp8KcsNLzRd3QfgstA}"

PUMP_API="https://frontend-api-v3.pump.fun/coins-v2"
TWITTER_API="https://ai.6551.io/open/twitter_search"

# 获取信号列表并提取前 N 个代币地址
echo "📡 获取 OnchainOS Solana 信号..."
SIGNAL_DATA=$(onchainos market signal-list solana 2>/dev/null)

# 提取代币地址（简化解析）
ADDRESSES=$(echo "$SIGNAL_DATA" | grep -o '"tokenAddress":"[^"]*"' | cut -d'"' -f4 | head -n "$COUNT")

if [ -z "$ADDRESSES" ]; then
    echo "❌ 无法获取信号列表"
    exit 1
fi

echo "✅ 找到 $(echo "$ADDRESSES" | wc -w | tr -d ' ') 个信号"
echo ""

# 逐个分析
for ADDR in $ADDRESSES; do
    echo "🔍 分析：$ADDR"
    
    # Pump.fun API
    PUMP_DATA=$(curl -s "$PUMP_API/$ADDR")
    
    if [ -z "$PUMP_DATA" ] || echo "$PUMP_DATA" | grep -q '"initialized":false'; then
        echo "   ⚠️ 非 Pump 代币，跳过"
        continue
    fi
    
    NAME=$(echo "$PUMP_DATA" | grep -o '"name":"[^"]*"' | head -1 | cut -d'"' -f4)
    SYMBOL=$(echo "$PUMP_DATA" | grep -o '"symbol":"[^"]*"' | head -1 | cut -d'"' -f4)
    MARKET_CAP=$(echo "$PUMP_DATA" | grep -o '"usd_market_cap":[0-9.]*' | cut -d':' -f2)
    TWITTER_URL=$(echo "$PUMP_DATA" | grep -o '"twitter":"[^"]*"' | head -1 | cut -d'"' -f4)
    WEBSITE_URL=$(echo "$PUMP_DATA" | grep -o '"website":"[^"]*"' | head -1 | cut -d'"' -f4)
    DESCRIPTION=$(echo "$PUMP_DATA" | grep -o '"description":"[^"]*"' | head -1 | cut -d'"' -f4)
    
    MARKET_CAP_K=$(echo "$MARKET_CAP" | awk '{printf "%.0f", $1/1000}')
    
    # Twitter 搜索
    KEYWORDS="$NAME $SYMBOL solana"
    TWITTER_RESULT=$(curl -s -X POST "$TWITTER_API" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $BEARER_TOKEN" \
        -d "{\"keywords\": \"$KEYWORDS\", \"maxResults\": 3}" 2>/dev/null || echo '{}')
    
    echo "   ✅ $NAME ($SYMBOL) - ${MARKET_CAP_K}K"
    echo ""
done

echo "━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ 分析完成"
