# Power BI Dashboard Structure Guide

## Dashboard 1: Portfolio Overview

### Layout Structure:
```
┌─────────────────────────────────────────────────────────────┐
│                    PORTFOLIO OVERVIEW                        │
├─────────────────────────────────────────────────────────────┤
│ Client Slicer: [Dropdown]    Portfolio Slicer: [Dropdown]   │
├─────────────────────────────────────────────────────────────┤
│ ┌─────────────┐ ┌─────────────┐ ┌─────────────┐ ┌─────────┐ │
│ │Total Market │ │Total Book   │ │Unrealized   │ │  CAGR   │ │
│ │   Value     │ │   Value     │ │ Gain/Loss   │ │   %     │ │
│ │  $XXX,XXX   │ │  $XXX,XXX   │ │  $XX,XXX    │ │  XX.X%  │ │
│ └─────────────┘ └─────────────┘ └─────────────┘ └─────────┘ │
├─────────────────────────────────────────────────────────────┤
│ ┌─────────────┐                                             │
│ │   Sharpe    │        ┌─────────────────────────────────┐  │
│ │   Ratio     │        │                                 │  │
│ │    X.XX     │        │     Asset Allocation Donut     │  │
│ └─────────────┘        │        Chart                    │  │
│                        │   • Stocks: XX%                 │  │
│                        │   • Bonds: XX%                  │  │
│                        │   • Cash: XX%                   │  │
│                        │   • ETFs: XX%                   │  │
│                        └─────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

### Visual Components:
1. **Slicers**: Client (dropdown), Portfolio (dropdown)
2. **KPI Cards**: Total Market Value, Total Book Value, Unrealized Gain/Loss, CAGR, Sharpe Ratio
3. **Donut Chart**: Asset allocation by class

## Dashboard 2: Performance Analysis

### Layout Structure:
```
┌─────────────────────────────────────────────────────────────┐
│                   PERFORMANCE ANALYSIS                      │
├─────────────────────────────────────────────────────────────┤
│ Client Slicer: [Dropdown]    Portfolio Slicer: [Dropdown]   │
├─────────────────────────────────────────────────────────────┤
│ ┌─────────────────────────────────────────────────────────┐ │
│ │           Portfolio vs S&P 500 Performance             │ │
│ │                    (Line Chart)                        │ │
│ │  Value                                                 │ │
│ │    ↑                                                   │ │
│ │    │  ──── Portfolio Value                             │ │
│ │    │  ---- S&P 500 Index                              │ │
│ │    │                                                   │ │
│ │    └────────────────────────────────────→ Time        │ │
│ └─────────────────────────────────────────────────────────┘ │
├─────────────────────────────────────────────────────────────┤
│ ┌─────────────────────────────────────────────────────────┐ │
│ │        Market Value vs Book Value by Asset             │ │
│ │                  (Bar Chart)                           │ │
│ │                                                        │ │
│ │ AAPL  ████████████ Market Value                        │ │
│ │       ██████ Book Value                                │ │
│ │                                                        │ │
│ │ MSFT  ████████████████ Market Value                    │ │
│ │       ████████ Book Value                              │ │
│ │                                                        │ │
│ │ GOOGL ██████████ Market Value                          │ │
│ │       ████████████ Book Value                          │ │
│ └─────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

### Visual Components:
1. **Line Chart**: Portfolio value vs S&P 500 over time
2. **Clustered Bar Chart**: Market value vs Book value by individual assets

## Dashboard 3: Rebalancing Actions

### Layout Structure:
```
┌─────────────────────────────────────────────────────────────┐
│                   REBALANCING ACTIONS                       │
├─────────────────────────────────────────────────────────────┤
│ Client Slicer: [Dropdown]    Portfolio Slicer: [Dropdown]   │
├─────────────────────────────────────────────────────────────┤
│ ┌─────────────────────────────────────────────────────────┐ │
│ │              Rebalancing Matrix                         │ │
│ │                                                         │ │
│ │ Asset Class │Current %│Target %│Difference│Action │Amount│ │
│ │─────────────┼─────────┼────────┼──────────┼───────┼──────│ │
│ │ Stocks      │  65.2%  │ 70.0%  │  -4.8%   │ BUY   │$2,400│ │
│ │ Bonds       │  25.8%  │ 25.0%  │  +0.8%   │ HOLD  │  $0  │ │
│ │ Cash        │   9.0%  │  5.0%  │  +4.0%   │ SELL  │$2,000│ │
│ │ ETFs        │   0.0%  │  0.0%  │   0.0%   │ HOLD  │  $0  │ │
│ └─────────────────────────────────────────────────────────┘ │
├─────────────────────────────────────────────────────────────┤
│ ┌─────────────────────────────────────────────────────────┐ │
│ │            Current vs Target Allocation                 │ │
│ │                 (Clustered Bar Chart)                   │ │
│ │                                                         │ │
│ │ Stocks  ████████████████ Current                        │ │
│ │         ██████████████████ Target                       │ │
│ │                                                         │ │
│ │ Bonds   ██████ Current                                  │ │
│ │         ██████ Target                                   │ │
│ │                                                         │ │
│ │ Cash    ██ Current                                      │ │
│ │         █ Target                                        │ │
│ └─────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

### Visual Components:
1. **Matrix Table**: Shows rebalancing recommendations
2. **Clustered Bar Chart**: Current vs Target allocation comparison

## Data Model Relationships

```
Clients (1) ──→ (∞) Portfolios
Portfolios (1) ──→ (∞) Transactions
Assets (1) ──→ (∞) Transactions
Assets (1) ──→ (∞) AssetPriceHistory
AssetClass (1) ──→ (∞) Assets
RiskProfiles (1) ──→ (∞) Clients
MarketIndices (1) ──→ (∞) IndexPriceHistory
```

## Key Filters and Slicers
- **Client Name**: Dropdown slicer
- **Portfolio Name**: Dropdown slicer  
- **Date Range**: Date slicer for time-based analysis
- **Asset Class**: Multi-select for filtering by asset types

## Color Scheme Recommendations
- **Positive Values**: Green (#00B050)
- **Negative Values**: Red (#FF0000)
- **Neutral/Hold**: Gray (#808080)
- **Primary Brand**: Blue (#0078D4)
- **Secondary**: Orange (#FF8C00)