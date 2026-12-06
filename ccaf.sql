-- Phase 1 Setup: Create Compute Warehouse, Database, and Schema
CREATE WAREHOUSE IF NOT EXISTS fa_wh
  WAREHOUSE_SIZE = 'XSMALL'
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE;

CREATE DATABASE IF NOT EXISTS fa_db;
CREATE SCHEMA IF NOT EXISTS fa_db.market;

USE WAREHOUSE fa_wh;
USE DATABASE fa_db;
USE SCHEMA market;


SELECT ticker, COUNT(*) AS row_count, MIN(trade_date) AS first_date, MAX(trade_date) AS last_date
FROM fa_db.market.all_prices
GROUP BY ticker
ORDER BY ticker;





-- ============================================================================
-- FINANCIAL ANALYTICS (BCB701) - CCA MINI-PROJECT
-- Name: Pushkar Reddy S | Roll Number: 39
-- Basket: EICHERMOT, GODREJCP, ICICIPRULI, AXISBANK, M&M | Crypto: XRP_USD
-- ============================================================================

USE WAREHOUSE fa_wh;
USE DATABASE fa_db;
USE SCHEMA market;

-- ----------------------------------------------------------------------------
-- QUERY 1 (PART A): Verify Row Counts & Date Range per Instrument
-- ----------------------------------------------------------------------------
SELECT 
    ticker, 
    COUNT(*) AS row_count, 
    MIN(trade_date) AS start_date, 
    MAX(trade_date) AS end_date
FROM fa_db.market.all_prices
GROUP BY ticker
ORDER BY ticker;

-- ----------------------------------------------------------------------------
-- QUERY 2 (PART B): Create Daily Log-Returns View using LAG()
-- Formula: r_t = LN(P_t / P_{t-1})
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW fa_db.market.returns AS
SELECT 
    ticker,
    trade_date,
    close,
    LN(close / LAG(close) OVER (PARTITION BY ticker ORDER BY trade_date)) AS log_ret
FROM fa_db.market.all_prices;

-- Verify the view output (first 15 rows)
SELECT * 
FROM fa_db.market.returns 
WHERE log_ret IS NOT NULL
ORDER BY ticker, trade_date
LIMIT 15;

-- ----------------------------------------------------------------------------
-- QUERY 3 (PART C & PART G): Descriptive & Distributional Statistics
-- Computes Mean, Median, Daily SD, Annualised Vol, Skewness & Excess Kurtosis
-- ----------------------------------------------------------------------------
SELECT 
    ticker,
    COUNT(log_ret) AS trading_days,
    ROUND(AVG(log_ret) * 100, 4) AS mean_daily_ret_pct,
    ROUND(MEDIAN(log_ret) * 100, 4) AS median_daily_ret_pct,
    ROUND(STDDEV(log_ret) * 100, 4) AS daily_vol_pct,
    ROUND(STDDEV(log_ret) * SQRT(252) * 100, 2) AS annualised_vol_pct,
    ROUND(SKEW(log_ret), 4) AS skewness,
    ROUND(KURTOSIS(log_ret), 4) AS excess_kurtosis
FROM fa_db.market.returns
WHERE log_ret IS NOT NULL
GROUP BY ticker
ORDER BY ticker;

-- ----------------------------------------------------------------------------
-- QUERY 4 (PART D): 5x5 Pairwise Correlation Matrix (Stocks Only)
-- ----------------------------------------------------------------------------
SELECT 
    a.ticker AS stock_1,
    b.ticker AS stock_2,
    ROUND(CORR(a.log_ret, b.log_ret), 4) AS correlation
FROM fa_db.market.returns a
JOIN fa_db.market.returns b 
  ON a.trade_date = b.trade_date
WHERE a.ticker IN ('EICHERMOT', 'GODREJCP', 'ICICIPRULI', 'AXISBANK', 'M&M')
  AND b.ticker IN ('EICHERMOT', 'GODREJCP', 'ICICIPRULI', 'AXISBANK', 'M&M')
  AND a.log_ret IS NOT NULL
GROUP BY a.ticker, b.ticker
ORDER BY a.ticker, b.ticker;

-- ----------------------------------------------------------------------------
-- QUERY 5 (PART E): Historical-Simulation VaR (95% Confidence, 8-Day Horizon)
-- Roll 39 Parameters: R=39 (odd) -> 95% VaR (0.05) | Horizon h = 5+(39 mod 6) = 8 days
-- Notional Position: Rs 10,00,000
-- ----------------------------------------------------------------------------
SELECT 
    ticker,
    ROUND(-PERCENTILE_CONT(0.05) WITHIN GROUP (ORDER BY log_ret) * 100, 4) AS hist_var95_1day_pct,
    ROUND(-PERCENTILE_CONT(0.05) WITHIN GROUP (ORDER BY log_ret) * 1000000, 2) AS hist_var95_1day_inr,
    ROUND(-PERCENTILE_CONT(0.05) WITHIN GROUP (ORDER BY log_ret) * 1000000 * SQRT(8), 2) AS hist_var95_8day_inr
FROM fa_db.market.returns
WHERE log_ret IS NOT NULL
  AND ticker IN ('EICHERMOT', 'GODREJCP', 'ICICIPRULI', 'AXISBANK', 'M&M')
GROUP BY ticker
ORDER BY hist_var95_1day_inr DESC;

-- ----------------------------------------------------------------------------
-- QUERY 6 (PART F): Stock Beta vs. NIFTY 50 (NSEI) using REGR_SLOPE
-- ----------------------------------------------------------------------------
SELECT 
    s.ticker,
    ROUND(REGR_SLOPE(s.log_ret, m.log_ret), 4) AS beta_vs_nifty
FROM fa_db.market.returns s
JOIN fa_db.market.returns m 
  ON s.trade_date = m.trade_date 
 AND m.ticker = 'NSEI'
WHERE s.ticker IN ('EICHERMOT', 'GODREJCP', 'ICICIPRULI', 'AXISBANK', 'M&M')
  AND s.log_ret IS NOT NULL
GROUP BY s.ticker
ORDER BY beta_vs_nifty DESC;

-- ----------------------------------------------------------------------------
-- QUERY 7 (PART F): 30-Day Rolling Volatility for EICHERMOT
-- ----------------------------------------------------------------------------
SELECT 
    trade_date,
    ROUND(STDDEV(log_ret) OVER (
        ORDER BY trade_date 
        ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
    ) * 100, 4) AS rolling_30d_vol_pct
FROM fa_db.market.returns
WHERE ticker = 'EICHERMOT'
  AND log_ret IS NOT NULL
ORDER BY trade_date;

-- ----------------------------------------------------------------------------
-- QUERY 8A (PART G): Count of 3-Sigma Anomaly / Outlier Days per Instrument
-- ----------------------------------------------------------------------------
WITH stats AS (
    SELECT 
        ticker, 
        AVG(log_ret) AS m, 
        STDDEV(log_ret) AS s
    FROM fa_db.market.returns
    WHERE log_ret IS NOT NULL
    GROUP BY ticker
)
SELECT 
    r.ticker, 
    COUNT(*) AS abnormal_days_count
FROM fa_db.market.returns r
JOIN stats x ON r.ticker = x.ticker
WHERE ABS(r.log_ret - x.m) > 3 * x.s
GROUP BY r.ticker
ORDER BY abnormal_days_count DESC;

-- ----------------------------------------------------------------------------
-- QUERY 8B (PART G): Exact Dates & Z-Scores of 3-Sigma Stock Outliers
-- ----------------------------------------------------------------------------
WITH stats AS (
    SELECT 
        ticker, 
        AVG(log_ret) AS m, 
        STDDEV(log_ret) AS s
    FROM fa_db.market.returns
    WHERE log_ret IS NOT NULL
    GROUP BY ticker
)
SELECT 
    r.ticker,
    r.trade_date,
    ROUND(r.log_ret * 100, 2) AS daily_return_pct,
    ROUND((r.log_ret - x.m) / x.s, 2) AS z_score
FROM fa_db.market.returns r
JOIN stats x ON r.ticker = x.ticker
WHERE ABS(r.log_ret - x.m) > 3 * x.s
  AND r.ticker IN ('EICHERMOT', 'GODREJCP', 'ICICIPRULI', 'AXISBANK', 'M&M')
ORDER BY ABS((r.log_ret - x.m) / x.s) DESC;