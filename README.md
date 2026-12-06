# FA_CCA
Market data cleaning, return analysis, portfolio risk metrics, anomaly detection, and visualizations built with Snowflake SQL and Python.

# Financial Analytics (FA_CCA) by PAYAL A BHAVESH  (1BY23CB039)

Market data ingestion, cleaning, return computation, portfolio risk analytics, anomaly detection, and financial visualizations built using **Snowflake SQL** and **Python (Google Colab)**.

---

## Project Details
- **Student Name:** PAYAL A BHAVESH 
- **USN:** `1BY23CB039`
- **Roll Number ($R$):** `39`
- **Course:** Financial Analytics (`BCB701`) — Continuous Comprehensive Assessment (CCA)
- **Institution:** BMS Institute of Technology and Management, Bengaluru (Department of Computer Science and Business Systems, Semester VII, AY 2026–27)
- **Cloud Data Platform:** Snowflake (`Warehouse: FA_WH`, `Database: FA_DB`, `Schema: MARKET`)
- **Analysis Window:** 1 November 2022 – 31 October 2025 (Daily OHLCV Data)

---

## Assigned Instruments & Parameters ($R = 39$)

### 1. Equity Basket, Benchmark & Crypto-Asset
| Role | Ticker | Yahoo Finance Symbol | Sector / Category | Derivation ($R = 39$) |
| :--- | :--- | :--- | :--- | :--- |
| Stock 1 ($k=0$) | **EICHERMOT** | `EICHERMOT.NS` | Auto | $(39 + 0) \bmod 67 = 39$ |
| Stock 2 ($k=1$) | **GODREJCP** | `GODREJCP.NS` | FMCG | $(39 + 13) \bmod 67 = 52$ |
| Stock 3 ($k=2$) | **ICICIPRULI** | `ICICILIFE.NS` | Insurance | $(39 + 26) \bmod 67 = 65$ |
| Stock 4 ($k=3$) | **AXISBANK** | `AXISBANK.NS` | Bank | $(39 + 39) \bmod 67 = 11$ |
| Stock 5 ($k=4$) | **M&M** | `M&M.NS` | Auto | $(39 + 52) \bmod 67 = 24$ |
| Benchmark Index | **NSEI** | `^NSEI` | NIFTY 50 Index | Fixed for all students |
| Crypto-Asset | **XRP_USD** | `XRP-USD` | Cryptocurrency | $39 \bmod 4 = 3$ |

### 2. Risk & Portfolio Parameters
- **Risk-Free Rate ($R_f$):** `6.9%` ($6.0\% + (39 \bmod 10) \times 0.1\%$)
- **VaR Confidence Level:** `95%` ($R = 39$ is odd $\rightarrow$ 5th percentile / $0.05$)
- **VaR Holding Horizon ($h$):** `8 days` ($5 + (39 \bmod 6)$)
- **VaR Notional Position:** `₹10,00,000` (in the highest-weight stock of the Maximum-Sharpe portfolio)
- **Max Single-Stock Weight Cap:** `50%` ($30\% + (39 \bmod 5) \times 5\%$)
- **Credit Risk Scenario:**
  - **Base Probability of Default ($PD$):** `5%` | **Stressed $PD$ ($3\times$):** `15%`
  - **Recovery Rate:** `70%` $\rightarrow$ **Loss Given Default ($LGD$):** `30%`
  - **Exposure at Default ($EAD$):** `₹8,00,000` (`₹8 lakh`)
  - **Expected Loss ($EL = PD \times LGD \times EAD$):** `₹12,000` (Baseline) $\rightarrow$ `₹36,000` (Stressed)

---

## Repository Structure

```text
FA_CCA/
├── Outputs/                         # High-resolution charts (PNG) and exported Snowflake result CSVs
├── FA_CCA_39.ipynb                  # Google Colab notebook (data fetch, Snowflake ingestion, SLSQP optimization & charts)
├── FA_Snowflake.sql                 # Complete Snowflake SQL worksheet (views, stats, CORR, VaR, Beta, 3-sigma anomalies)
├── Pushkar_Reddy_FA_CCA_Report.pdf  # Final submitted CCA report (Cover Page + Sections A–H)
├── all_prices.csv                   # Raw daily OHLCV dataset across all 7 instruments
└── README.md                        # Project documentation
