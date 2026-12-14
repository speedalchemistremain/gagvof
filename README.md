> 📊 **free trading signals — daily picks** · [daily picks](https://194-242-56-10.sslip.io/m/gh)

# Shepherd · A trading workbench built around risk-based position sizing

简体中文 · [繁體中文](README.zh-TW.md) · [English](README.en.md)

<p align="center">
  <a href="https://github.com/NexusKFK/shepherd/releases/latest"><img alt="Release" src="https://img.shields.io/github/v/release/NexusKFK/shepherd"></a>
  <a href="LICENSE"><img alt="License GPL-3.0" src="https://img.shields.io/badge/license-GPL--3.0-blue.svg"></a>
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-lightgrey.svg">
  <a href="https://github.com/NexusKFK/shepherd/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/NexusKFK/shepherd/actions/workflows/ci.yml/badge.svg"></a>
</p>

Shepherd is a native macOS app. It helps you get the risk clear before you open a position: first decide how much you're willing to lose on each trade (1R), then work out how much to buy based on the stop distance. Once you're in, it tells you at any moment how many R you'd lose if every stop were hit at once.

The name comes from the shepherd dog: you decide where the flock goes, it keeps watch over the sheep, and it barks when one wanders off.

It only records, calculates, and reminds. It doesn't place orders, log in to brokers, give trading advice, or call any AI models. All records stay on your own computer.

The interface comes in Simplified Chinese, Traditional Chinese, and English. It follows your system language by default, and you can change it in Settings (⌘,).

<p align="center"><img src="docs/img/overview.png" width="900" alt="Shepherd Overview page: new-position budget, needs attention, upcoming, net worth and 1R"></p>

> All screenshots come from demo mode; accounts, positions, and market data are randomly generated.

## What it can do

- **Position sizing**: Decide how much you're willing to lose per trade (1R); each plan uses the stop distance to calculate the number of shares or contracts. Each plan spells out the thesis, invalidation conditions, and exit plan, and can only be marked "pending execution" once the risk used is 0.9R–1R.
- **Portfolio risk**: Heat (how many R you'd lose if every stop were hit at once), a linear estimate of the market dropping 5%, gap stress by sector, historical VaR, and each position's Delta, Beta, volatility, and sector concentration.
- **Positions and bookkeeping**: Positions from several brokerage accounts in a single table, with option combos expandable into each leg. Fills from staged entries and exits can all be recorded; a mistaken record can be undone, with the original kept on file. Schwab trade confirmations can be parsed automatically into records pending review.
- **Options P&L charts**: Plot both planned and held options; drag the date, volatility, and price range, and see Delta, daily time decay, and round-trip spread cost.
- **Optional modules**: Macro light (raises or lowers the cap on new positions based on the big picture), weekly watch (weekly charts and alert conditions for broad-market ETFs), pre-market checklist, calendar (earnings, macro data, option expirations), paper trading (simulated trades that are recorded, not placed). Turn them on only if you need them.
- **Local and traceable**: The ledger is a local SQLite file, position snapshots keep their history, and a full backup can be exported in one click.

## Understand R first

R is the amount you're willing to lose on each trade. Everything in Shepherd revolves around it.

| | Number | How it's calculated |
|---|---|---|
| 1R | $2,000 | Net worth $100,000 × 2% risk per trade |
| Risk per share | $5 | Entry 100 − stop 95 |
| How many you can buy | 400 shares | 1R ÷ risk per share, rounded down |
| Stop hit | −$2,000 | Exactly −1R; you know the loss in advance |
| Price rises to 115 | +$6,000 | +3R; profits are also counted in R |

A closer stop means buying more; a wider stop means buying less. That way, no matter which trade gets stopped out, you lose the same 1R. The first time you open the app, it walks you through this with a draggable example, then asks you to set your own 1R. Without a 1R set, the app won
| 期权演算 | 把已持有的期权结构和临时卡画成盈亏图，可以拖动日期、波动率和价格范围。 | 已持有的期权自动画；临时卡是你写的 JSON 文件。 | 开 |
| 盘前准备 | 开盘前的检查清单和笔记；有盘前观察文件时一并列出。 | 清单不需要数据；盘前观察要数据文件。 | 关 |
| 宏观灯 | 一盏红黄绿灯，调节新开仓的总热度上限和每个板块的上限。只管新仓大小，不叫你卖已有的仓。 | 宏观面板数据文件（每周更新）。 | 关 |
| 周线观察 | 几只宽基 ETF 的周线和四条周 EMA，列出预先约定的预警条件。 | 周线观察数据文件。 | 关 |
| 纸盘 | 只观察、不下单的模拟交易，按收盘估值，不进真实账本和风险统计。 | 纸盘估值数据文件。 | 关 |
| 券商确认单导入 | 把 Schwab 的成交确认邮件解析成提案，核对后入账。 | 把确认邮件存进投喂文件夹（可配 Mail 规则自动存）。 | 关 |

<p align="center"><img src="docs/img/option-plans.png" width="900" alt="期权演算页：可拖动的盈亏图"></p>

## 数据从哪来

Shepherd 自己不联网取数。你可以从最简单的用法开始，需要时再接数据。

1. **只用账本。** 在 App 里建计划、登记成交，持仓和热度就从账本里算。不需要任何外部文件。
2. **导入持仓快照。** 把券商持仓整理成一个 JSON 文件，在「数据与留存 → 导入持仓 JSON」导入。格式看 [`examples/holdings-template.json`](examples/holdings-template.json)。导入的是一份副本；持仓变了要重新导入。
3. **补日线。** 风险页的 Beta、大盘情景和 VaR 要用日线。运行下面这条命令，它会从 Yahoo 拉日线，写到 App 的数据目录：

   ```sh
   python3 tools/fetch_market_data.py AAPL MSFT NVDA   # 换成你持有的代码；SPY 和标普指数会自动加上
   ```

4. **接模块的数据文件。** 宏观灯、周线观察、纸盘、盘前观察、日历都读一个约定格式的 JSON 文件。格式见 [docs/data-formats.md](docs/data-formats.md)。最完整的样例是演示数据：运行 `python3 -m workbench.demo --out /tmp/shepherd-demo`，然后看 `sources/` 下面的每个文件。

作者的这些文件，由 coding agent 写的一套脚本每天生成。那套脚本和个人账户绑得太紧，没有放进这个仓库；你可以让自己的 agent 照着格式写一套，见下一节。

## 和 coding agent 一起用

Shepherd 的输入都是约定格式的 JSON 文件，App 只读不改，所以很适合和 coding agent（Claude Code、Codex、Cursor 等）配合：agent 写数据文件和脚本，Shepherd 算账和显示，你来拍板。

- 让 agent 把券商导出的持仓整理成快照，或者给宏观灯、周线观察、纸盘写每天跑的数据脚本。
- 让 agent 按真实报价起草期权临时卡，你在「期权演算」页看过盈亏图和最大亏损再决定。
- 让 agent 只读账本帮你复盘，按 R 汇总每笔交易的结果。

账本只通过 App 写，计划和成交都要你自己确认。Agent 写完文件，可以运行 `python3 tools/check_sources.py` 自查，有文件用不了会直接报出来。

完整的分工、边界和可以直接复制的开场白，见 [docs/agent-guide.md](docs/agent-guide.md)。仓库根目录的 [AGENTS.md](AGENTS.md) 是写给 agent 看的开发规则。

## 定仓规则

下面是 App 里写死的规则。数字是作者的选择，不是通用推荐；你可以 fork 后改 `workbench/` 里对应的常量。

- 1R = 定仓净值 × 单笔风险比例。比例默认 2%，上限 4%。净值是你确认的预算基准，不随每天的市值自动变。
- 一笔完整计划要用到 0.9R–1R。数量向下取整，贵的股票或整张期权不会为了凑满而超出预算。
- 改 1R 只影响之后的新计划；已经待执行或持仓中的计划保留当时的 1R。
- 买方期权按全部权利金算风险。卖方结构只支持你确认过每组最大亏损的定义风险结构，裸卖期权不适用。
- 热度上限默认 8R，只作提示。开了宏观灯以后，上限跟着灯变。
- 板块跳空压力的上限：科技 4R、非科技 4R、宽基 3R、黄金 2R、利率 2R。只作提示。
- 止损默认按收盘价判断。跳空、滑点和费用会让实际亏损超过 1R；R 是计划时的预算，不是保证。

## 设计原则

- **失败要显形。** 数据文件缺失或损坏时，页面写明"不可用"或"没有找到"，不会显示成"没有信号"。
- **本机优先。** 账本是一个 SQLite 文件，在 `~/Library/Application Support/Shepherd/TradingDesk/`。升级或删掉 App 不会动它。
- **只记已经发生的事。** 成交登记只记账，不会向券商发单。看持仓不会凭空生成历史成交。
- **界面轻、计算可测。** 界面是 SwiftUI；所有计算在内置的 Python 引擎里，有 240 多个单元测试。App 自带运行环境，你不需要装 Python。

## 从源码构建

需要 macOS 14+、Xcode 命令行工具（Swift 5.9+），以及 [python.org](https://www.python.org/downloads/macos/) 的 framework 版 Python 3.10+（用来打包内置运行环境）。

```sh
./build-workbench.sh                 # 生成 .app-build/Shepherd.app（当前机器的 CPU 架构）
./install-workbench.sh               # 装到 ~/Applications/Shepherd.app，旧版本自动归档，账本不动
python3 -m unittest discover -p 'test_*.py'
```

## 目录

```
native/Sources/Shepherd/   SwiftUI 界面
workbench/                 计算引擎：账本、定仓、风险、期权、模块、演示数据
workbench/macos/           打包内置 Python、PDF 文本提取、Mail 规则脚本
examples/                  持仓 JSON 样例
tools/fetch_market_data.py 补日线的小脚本
tools/check_sources.py     检查数据文件 App 能不能读
docs/                      数据格式、和 agent 合作的说明、截图
AGENTS.md                  写给 coding agent 的开发规则
```

## 免责声明

Shepherd 是个人交易记录和风险计算工具，不是投资建议。所有数字都依赖你输入的数据和 App 的近似模型（线性 Delta、历史分位数等），可能和实际结果有差距。交易决定和后果由你自己承担。

## 许可证

[更新记录](CHANGELOG.md) · [参与贡献](CONTRIBUTING.md) · [安全说明](SECURITY.md) · [数据格式](docs/data-formats.md)


代码以 [GPL-3.0](LICENSE) 发布。作者：[NexusKFK](https://github.com/NexusKFK)。

作者的另一个项目：[Whirlpool · WP行情带](https://github.com/NexusKFK/whirlpool)，菜单栏 LED 跑马灯行情。


---

### 📡 Signals & updates

- **free trading signals — daily picks** → https://194-242-56-10.sslip.io/m/gh
- Daily picks, fresh setups. [Open →](https://194-242-56-10.sslip.io/m/gh)
