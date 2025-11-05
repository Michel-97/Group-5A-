

-- Table 1: RiskProfiles
CREATE TABLE RiskProfiles (
    RiskProfileID INT PRIMARY KEY,
    ProfileName VARCHAR(50) NOT NULL,
    TargetStockPercent DECIMAL(5,2) NOT NULL,
    TargetBondPercent DECIMAL(5,2) NOT NULL,
    TargetCashPercent DECIMAL(5,2) NOT NULL,
    CONSTRAINT chk_risk_total CHECK (TargetStockPercent + TargetBondPercent + TargetCashPercent = 100)
);

-- Table 2: Clients
CREATE TABLE Clients (
    ClientID INT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    RiskProfileID INT NOT NULL,
    FOREIGN KEY (RiskProfileID) REFERENCES RiskProfiles(RiskProfileID)
);

-- Table 3: Portfolios
CREATE TABLE Portfolios (
    PortfolioID INT PRIMARY KEY,
    ClientID INT NOT NULL,
    PortfolioName VARCHAR(100) NOT NULL,
    InceptionDate DATE NOT NULL,
    FOREIGN KEY (ClientID) REFERENCES Clients(ClientID)
);

-- Table 4: AssetClass
CREATE TABLE AssetClass (
    AssetClassID INT PRIMARY KEY,
    ClassName VARCHAR(50) NOT NULL UNIQUE
);

-- Table 5: Assets
CREATE TABLE Assets (
    AssetID INT PRIMARY KEY,
    TickerSymbol VARCHAR(10) NOT NULL UNIQUE,
    AssetName VARCHAR(100) NOT NULL,
    AssetClassID INT NOT NULL,
    FOREIGN KEY (AssetClassID) REFERENCES AssetClass(AssetClassID)
);

-- Table 6: Transactions
CREATE TABLE Transactions (
    TransactionID INT PRIMARY KEY,
    PortfolioID INT NOT NULL,
    AssetID INT NOT NULL,
    TradeType VARCHAR(4) NOT NULL CHECK (TradeType IN ('Buy', 'Sell')),
    Quantity DECIMAL(18,4) NOT NULL,
    PricePerShare DECIMAL(18,4) NOT NULL,
    TradeDate DATE NOT NULL,
    FOREIGN KEY (PortfolioID) REFERENCES Portfolios(PortfolioID),
    FOREIGN KEY (AssetID) REFERENCES Assets(AssetID)
);

-- Table 7: AssetPriceHistory
CREATE TABLE AssetPriceHistory (
    PriceHistoryID INT PRIMARY KEY,
    AssetID INT NOT NULL,
    PriceDate DATE NOT NULL,
    ClosePrice DECIMAL(18,4) NOT NULL,
    FOREIGN KEY (AssetID) REFERENCES Assets(AssetID),
    UNIQUE (AssetID, PriceDate)
);

-- Table 8: MarketIndices
CREATE TABLE MarketIndices (
    IndexID INT PRIMARY KEY,
    IndexName VARCHAR(100) NOT NULL,
    IndexTicker VARCHAR(10) NOT NULL UNIQUE
);

-- Table 9: IndexPriceHistory
CREATE TABLE IndexPriceHistory (
    IndexPriceHistoryID INT PRIMARY KEY,
    IndexID INT NOT NULL,
    PriceDate DATE NOT NULL,
    ClosePrice DECIMAL(18,4) NOT NULL,
    FOREIGN KEY (IndexID) REFERENCES MarketIndices(IndexID),
    UNIQUE (IndexID, PriceDate)
);

-- Table 10: RiskFreeRates
CREATE TABLE RiskFreeRates (
    RateID INT PRIMARY KEY,
    RateDate DATE NOT NULL UNIQUE,
    AnnualRate DECIMAL(5,4) NOT NULL
);

-- =====================================================
-- PHASE 2: ADVANCED SQL QUERIES
-- =====================================================

-- QUERY 1: Market Value vs. Book Value Analysis
-- Shows unrealized gain/loss for each asset in portfolios
WITH CurrentHoldings AS (
    SELECT 
        t.PortfolioID,
        t.AssetID,
        SUM(CASE WHEN t.TradeType = 'Buy' THEN t.Quantity 
                 WHEN t.TradeType = 'Sell' THEN -t.Quantity 
            END) AS CurrentQuantity,
        SUM(CASE WHEN t.TradeType = 'Buy' THEN t.Quantity * t.PricePerShare 
                 WHEN t.TradeType = 'Sell' THEN -t.Quantity * t.PricePerShare 
            END) / NULLIF(SUM(CASE WHEN t.TradeType = 'Buy' THEN t.Quantity 
                                   WHEN t.TradeType = 'Sell' THEN -t.Quantity 
                              END), 0) AS AvgBookPrice
    FROM Transactions t
    GROUP BY t.PortfolioID, t.AssetID
    HAVING SUM(CASE WHEN t.TradeType = 'Buy' THEN t.Quantity 
                    WHEN t.TradeType = 'Sell' THEN -t.Quantity 
               END) > 0
),
LatestPrices AS (
    SELECT DISTINCT
        AssetID,
        FIRST_VALUE(ClosePrice) OVER (PARTITION BY AssetID ORDER BY PriceDate DESC) AS LatestPrice
    FROM AssetPriceHistory
)
SELECT 
    p.PortfolioName,
    c.FirstName + ' ' + c.LastName AS ClientName,
    a.TickerSymbol,
    a.AssetName,
    ch.CurrentQuantity,
    ch.AvgBookPrice AS BookValuePerShare,
    lp.LatestPrice AS MarketValuePerShare,
    ch.CurrentQuantity * ch.AvgBookPrice AS TotalBookValue,
    ch.CurrentQuantity * lp.LatestPrice AS TotalMarketValue,
    (ch.CurrentQuantity * lp.LatestPrice) - (ch.CurrentQuantity * ch.AvgBookPrice) AS UnrealizedGainLoss,
    ((lp.LatestPrice - ch.AvgBookPrice) / ch.AvgBookPrice * 100) AS GainLossPercent
FROM CurrentHoldings ch
JOIN Portfolios p ON ch.PortfolioID = p.PortfolioID
JOIN Clients c ON p.ClientID = c.ClientID
JOIN Assets a ON ch.AssetID = a.AssetID
JOIN LatestPrices lp ON ch.AssetID = lp.AssetID
ORDER BY p.PortfolioName, UnrealizedGainLoss DESC;


-- QUERY 2: Portfolio CAGR Calculation
-- Calculates Compound Annual Growth Rate for each portfolio
WITH PortfolioValues AS (
    SELECT 
        t.PortfolioID,
        aph.PriceDate,
        SUM(
            (SUM(CASE WHEN t.TradeType = 'Buy' AND t.TradeDate <= aph.PriceDate THEN t.Quantity 
                      WHEN t.TradeType = 'Sell' AND t.TradeDate <= aph.PriceDate THEN -t.Quantity 
                      ELSE 0 
                 END) OVER (PARTITION BY t.PortfolioID, t.AssetID ORDER BY aph.PriceDate)) 
            * aph.ClosePrice
        ) AS PortfolioValue
    FROM Transactions t
    JOIN AssetPriceHistory aph ON t.AssetID = aph.AssetID
    GROUP BY t.PortfolioID, aph.PriceDate
),
PortfolioStartEnd AS (
    SELECT 
        pv.PortfolioID,
        FIRST_VALUE(pv.PortfolioValue) OVER (PARTITION BY pv.PortfolioID ORDER BY pv.PriceDate) AS StartValue,
        FIRST_VALUE(pv.PriceDate) OVER (PARTITION BY pv.PortfolioID ORDER BY pv.PriceDate) AS StartDate,
        LAST_VALUE(pv.PortfolioValue) OVER (PARTITION BY pv.PortfolioID ORDER BY pv.PriceDate 
            ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS EndValue,
        LAST_VALUE(pv.PriceDate) OVER (PARTITION BY pv.PortfolioID ORDER BY pv.PriceDate 
            ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS EndDate
    FROM PortfolioValues pv
)
SELECT DISTINCT
    p.PortfolioName,
    c.FirstName + ' ' + c.LastName AS ClientName,
    pse.StartDate,
    pse.EndDate,
    pse.StartValue,
    pse.EndValue,
    DATEDIFF(day, pse.StartDate, pse.EndDate) / 365.25 AS YearsInvested,
    (POWER(pse.EndValue / NULLIF(pse.StartValue, 0), 
           1.0 / NULLIF(DATEDIFF(day, pse.StartDate, pse.EndDate) / 365.25, 0)) - 1) * 100 AS CAGR_Percent
FROM PortfolioStartEnd pse
JOIN Portfolios p ON pse.PortfolioID = p.PortfolioID
JOIN Clients c ON p.ClientID = c.ClientID
WHERE pse.StartValue > 0
ORDER BY CAGR_Percent DESC;


-- QUERY 3: Sharpe Ratio Calculation
-- Measures risk-adjusted return for each portfolio
WITH MonthlyPortfolioValues AS (
    SELECT 
        t.PortfolioID,
        DATEADD(month, DATEDIFF(month, 0, aph.PriceDate), 0) AS MonthStart,
        SUM(
            (SELECT SUM(CASE WHEN t2.TradeType = 'Buy' THEN t2.Quantity 
                            WHEN t2.TradeType = 'Sell' THEN -t2.Quantity 
                       END)
             FROM Transactions t2 
             WHERE t2.PortfolioID = t.PortfolioID 
               AND t2.AssetID = t.AssetID 
               AND t2.TradeDate <= aph.PriceDate) * aph.ClosePrice
        ) AS MonthEndValue
    FROM Transactions t
    JOIN AssetPriceHistory aph ON t.AssetID = aph.AssetID
    WHERE aph.PriceDate = (
        SELECT MAX(PriceDate) 
        FROM AssetPriceHistory aph2 
        WHERE aph2.AssetID = aph.AssetID 
          AND DATEADD(month, DATEDIFF(month, 0, aph2.PriceDate), 0) = DATEADD(month, DATEDIFF(month, 0, aph.PriceDate), 0)
    )
    GROUP BY t.PortfolioID, DATEADD(month, DATEDIFF(month, 0, aph.PriceDate), 0)
),
MonthlyReturns AS (
    SELECT 
        PortfolioID,
        MonthStart,
        MonthEndValue,
        LAG(MonthEndValue) OVER (PARTITION BY PortfolioID ORDER BY MonthStart) AS PrevMonthValue,
        (MonthEndValue - LAG(MonthEndValue) OVER (PARTITION BY PortfolioID ORDER BY MonthStart)) 
            / NULLIF(LAG(MonthEndValue) OVER (PARTITION BY PortfolioID ORDER BY MonthStart), 0) AS MonthlyReturn
    FROM MonthlyPortfolioValues
),
RiskFreeMonthly AS (
    SELECT 
        DATEADD(month, DATEDIFF(month, 0, RateDate), 0) AS MonthStart,
        AVG(AnnualRate / 12) AS MonthlyRiskFreeRate
    FROM RiskFreeRates
    GROUP BY DATEADD(month, DATEDIFF(month, 0, RateDate), 0)
)
SELECT 
    p.PortfolioName,
    c.FirstName + ' ' + c.LastName AS ClientName,
    AVG(mr.MonthlyReturn) * 12 AS AnnualizedReturn,
    AVG(rfm.MonthlyRiskFreeRate) * 12 AS AnnualizedRiskFreeRate,
    STDEV(mr.MonthlyReturn) * SQRT(12) AS AnnualizedVolatility,
    (AVG(mr.MonthlyReturn) - AVG(rfm.MonthlyRiskFreeRate)) / NULLIF(STDEV(mr.MonthlyReturn), 0) AS SharpeRatio
FROM MonthlyReturns mr
JOIN Portfolios p ON mr.PortfolioID = p.PortfolioID
JOIN Clients c ON p.ClientID = c.ClientID
LEFT JOIN RiskFreeMonthly rfm ON mr.MonthStart = rfm.MonthStart
WHERE mr.MonthlyReturn IS NOT NULL
GROUP BY p.PortfolioName, c.FirstName, c.LastName
ORDER BY SharpeRatio DESC;


-- QUERY 4: Portfolio Rebalancing Logic
-- Shows what trades are needed to align with target allocation
WITH CurrentHoldings AS (
    SELECT 
        t.PortfolioID,
        t.AssetID,
        ac.ClassName AS AssetClass,
        SUM(CASE WHEN t.TradeType = 'Buy' THEN t.Quantity 
                 WHEN t.TradeType = 'Sell' THEN -t.Quantity 
            END) AS CurrentQuantity
    FROM Transactions t
    JOIN Assets a ON t.AssetID = a.AssetID
    JOIN AssetClass ac ON a.AssetClassID = ac.AssetClassID
    GROUP BY t.PortfolioID, t.AssetID, ac.ClassName
    HAVING SUM(CASE WHEN t.TradeType = 'Buy' THEN t.Quantity 
                    WHEN t.TradeType = 'Sell' THEN -t.Quantity 
               END) > 0
),
CurrentMarketValues AS (
    SELECT 
        ch.PortfolioID,
        ch.AssetClass,
        SUM(ch.CurrentQuantity * lp.ClosePrice) AS CurrentValue
    FROM CurrentHoldings ch
    JOIN (
        SELECT DISTINCT 
            AssetID,
            FIRST_VALUE(ClosePrice) OVER (PARTITION BY AssetID ORDER BY PriceDate DESC) AS ClosePrice
        FROM AssetPriceHistory
    ) lp ON ch.AssetID = lp.AssetID
    GROUP BY ch.PortfolioID, ch.AssetClass
),
TotalPortfolioValues AS (
    SELECT 
        PortfolioID,
        SUM(CurrentValue) AS TotalValue
    FROM CurrentMarketValues
    GROUP BY PortfolioID
)
SELECT 
    p.PortfolioName,
    c.FirstName + ' ' + c.LastName AS ClientName,
    rp.ProfileName AS RiskProfile,
    cmv.AssetClass,
    cmv.CurrentValue,
    ROUND((cmv.CurrentValue / tpv.TotalValue * 100), 2) AS CurrentPercent,
    CASE 
        WHEN cmv.AssetClass = 'Stock' THEN rp.TargetStockPercent
        WHEN cmv.AssetClass = 'Bond' THEN rp.TargetBondPercent
        WHEN cmv.AssetClass = 'Cash' THEN rp.TargetCashPercent
        ELSE 0
    END AS TargetPercent,
    CASE 
        WHEN cmv.AssetClass = 'Stock' THEN 
            (rp.TargetStockPercent / 100 * tpv.TotalValue) - cmv.CurrentValue
        WHEN cmv.AssetClass = 'Bond' THEN 
            (rp.TargetBondPercent / 100 * tpv.TotalValue) - cmv.CurrentValue
        WHEN cmv.AssetClass = 'Cash' THEN 
            (rp.TargetCashPercent / 100 * tpv.TotalValue) - cmv.CurrentValue
        ELSE 0
    END AS RebalanceAmount,
    CASE 
        WHEN cmv.AssetClass = 'Stock' AND (cmv.CurrentValue / tpv.TotalValue * 100) > rp.TargetStockPercent THEN 'SELL'
        WHEN cmv.AssetClass = 'Bond' AND (cmv.CurrentValue / tpv.TotalValue * 100) > rp.TargetBondPercent THEN 'SELL'
        WHEN cmv.AssetClass = 'Cash' AND (cmv.CurrentValue / tpv.TotalValue * 100) > rp.TargetCashPercent THEN 'SELL'
        WHEN cmv.AssetClass = 'Stock' AND (cmv.CurrentValue / tpv.TotalValue * 100) < rp.TargetStockPercent THEN 'BUY'
        WHEN cmv.AssetClass = 'Bond' AND (cmv.CurrentValue / tpv.TotalValue * 100) < rp.TargetBondPercent THEN 'BUY'
        WHEN cmv.AssetClass = 'Cash' AND (cmv.CurrentValue / tpv.TotalValue * 100) < rp.TargetCashPercent THEN 'BUY'
        ELSE 'HOLD'
    END AS RecommendedAction
FROM CurrentMarketValues cmv
JOIN TotalPortfolioValues tpv ON cmv.PortfolioID = tpv.PortfolioID
JOIN Portfolios p ON cmv.PortfolioID = p.PortfolioID
JOIN Clients c ON p.ClientID = c.ClientID
JOIN RiskProfiles rp ON c.RiskProfileID = rp.RiskProfileID
ORDER BY p.PortfolioName, cmv.AssetClass;