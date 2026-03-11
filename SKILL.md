# Token Narrative Analysis Skill

分析 OnchainOS 信号中的 Pump.fun 代币叙事，输出标准化格式的分析报告。

## 用途

- 从 OnchainOS 获取 Solana 链上的聪明钱信号
- 调用 Pump.fun API 验证代币并获取元数据
- 调用 Twitter Search API 搜索社区叙事
- 输出标准化格式的分析报告（含合约地址、推特链接、官网链接）

## 输出格式

```
🦞 Onchainos 信号叙事分析

1️⃣ 代币名称 (符号)
合约：`完整合约地址`
市值：xxxK  推特：URL (或无)  官网：URL (或无)

【核心叙事】
1-2 句总结项目是做什么的

【叙事验证】
✅ 验证点 1
✅ 验证点 2
⚠️ 风险点 (如有)
```

## 使用方法

### 分析单个代币

```bash
./analyze-token.sh <合约地址>
```

### 分析最新信号（默认 3 条）

```bash
./analyze-signals.sh [数量]
```

### 从 OnchainOS 获取信号并分析

```bash
./onchainos-signals.sh [数量]
```

## API 配置

### Pump.fun API (免费)
- Endpoint: `https://frontend-api-v3.pump.fun/coins-v2/{tokenAddress}`
- 用途：验证是否为 Pump 代币，获取名称、描述、推特、官网等

### Twitter Search API (6551.io)
- Endpoint: `https://ai.6551.io/open/twitter_search`
- 用途：搜索代币相关推文，验证社区叙事
- 配额消耗：1 配额/次搜索

### OnchainOS API
- Endpoint: `onchainos market signal-list solana`
- 用途：获取聪明钱信号列表

## 文件结构

```
skills/token-narrative/
├── SKILL.md              # 技能说明文档
├── analyze-token.sh      # 分析单个代币
├── analyze-signals.sh    # 分析多个信号
├── onchainos-signals.sh  # 从 OnchainOS 获取并分析
└── config/
    └── twitter-auth.json # Twitter API 认证配置
```

## 配置步骤

1. 创建配置文件 `config/twitter-auth.json`:
```json
{
  "bearer_token": "你的 6551.io JWT Token"
}
```

2. 或者设置环境变量:
```bash
export TWITTER_BEARER_TOKEN="你的 JWT Token"
```

## 叙事验证标准

### ✅ 正面验证
- Twitter Community 已建立
- 官网链接指向权威媒体/知名平台
- CheckDEX 等第三方收录推广
- KOL 自发传播（粉丝>1K）
- 有明确的项目定位/受益人
- 市值>50K 且有一定流动性

### ⚠️ 风险警示
- 无官方 Twitter/官网
- 存在多个合约版本
- HONEYPOT/安全警告
- 从 ATH 回调>50%
- 创建时间<24 小时
- 持币集中度高

## 配额优化

- Pump.fun API 调用：免费
- Twitter Search：1 配额/代币
- 总成本：约 1 配额/代币

## 记忆记录

分析结果自动追加到 `memory/YYYY-MM-DD.md`，包含：
- 分析的代币列表
- 输出格式变更记录
- 配额消耗统计

## 注意事项

1. **不要**在【叙事验证】中包含 Pump.fun 描述确认
2. **必须**包含完整合约地址
3. **有推特/官网**必须带完整 URL
4. 核心叙事控制在 1-2 句
5. 验证点用 ✅ / ⚠️ 标记

## 案例

参见 `memory/2026-03-11.md` 中的实际分析案例。
