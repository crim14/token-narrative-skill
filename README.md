# Token Narrative Analysis 🦞

分析 OnchainOS 信号中的 Pump.fun 代币叙事，输出标准化格式的分析报告。

## 快速开始

### 在 OpenClaw 中使用

```
分析这个代币的叙事：6G1H1ArhaciP4io5f7k9zkJkEmVk6cGFnje7SZmvpump
```

OpenClaw 会自动：
1. 调用 Pump.fun API 验证代币
2. 调用 Twitter Search 搜索社区叙事
3. 输出标准格式的分析报告

### 命令行使用

```bash
cd skills/token-narrative

# 分析单个代币
./analyze-token.sh <合约地址>

# 分析最新 3 个信号
./onchainos-signals.sh 3
```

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

## 配置

### Twitter API Token

复制示例配置并填入你的 token：

```bash
cp config/twitter-auth.example.json config/twitter-auth.json
# 编辑 config/twitter-auth.json 填入你的 6551.io JWT Token
```

或使用环境变量：

```bash
export TWITTER_BEARER_TOKEN="你的 JWT Token"
```

## API 说明

| API | Endpoint | 成本 | 用途 |
|-----|----------|------|------|
| Pump.fun | `https://frontend-api-v3.pump.fun/coins-v2/{addr}` | 免费 | 验证代币、获取元数据 |
| Twitter Search | `https://ai.6551.io/open/twitter_search` | 1 配额/次 | 搜索社区叙事 |
| OnchainOS | `onchainos market signal-list solana` | 免费 | 获取聪明钱信号 |

## 叙事验证标准

### ✅ 正面信号
- Twitter Community 已建立
- 官网链接指向权威媒体
- CheckDEX 等第三方收录
- KOL 自发传播（粉丝>1K）
- 有明确的项目定位/受益人
- 市值>50K 且有流动性

### ⚠️ 风险信号
- 无官方 Twitter/官网
- 存在多个合约版本
- HONEYPOT/安全警告
- 从 ATH 回调>50%
- 创建时间<24 小时
- 持币集中度高

## 案例

参见 `memory/2026-03-11.md` 中的实际分析案例：
- The Emoji Inventor ($Shigetaka) - CNN 背书的 emoji 发明者代币
- United Oasis Reserve ($UXR) - HONEYPOT 警告的储备资产
- Tung Tung Tung Sahur ($TripleT) - TikTok 病毒文化代币

## 配额优化

- 每个代币分析成本：约 1 配额（Twitter Search）
- Pump.fun API 免费
- 建议批量分析时控制数量（3-5 个/次）

## 文件结构

```
skills/token-narrative/
├── SKILL.md                    # 技能说明
├── README.md                   # 使用文档
├── analyze-token.sh            # 单代币分析脚本
├── onchainos-signals.sh        # 信号列表分析脚本
└── config/
    └── twitter-auth.example.json  # API 配置示例
```

## 注意事项

1. 【叙事验证】中**不要**包含 Pump.fun 描述确认
2. **必须**包含完整合约地址
3. 有推特/官网**必须**带完整 URL
4. 核心叙事控制在 1-2 句
5. 验证点用 ✅ / ⚠️ 标记

---

🦞 Built for OpenClaw
