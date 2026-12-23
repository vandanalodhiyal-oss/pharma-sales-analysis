# PharmaCare Analytics — Pharma Sales Analysis (2014–2019)

End-to-end Data Analytics case study analyzing **8 ATC medicine categories** (`127.60K` total volume across **2,106 days**, Jan 2014 – Oct 2019; 2019 partial through Oct 8) using **Python (pandas)**, **PostgreSQL**, and **Power BI**.

## Key Findings
- **Dominant Category:** `N02BE` drives **49.38%** of total volume; top 4 categories account for **81.40%**.
- **Seasonality:** Demand peaks around Oct/Jan/Dec and dips in Jul; 2017 shows a notable drop requiring baseline review.
- **Weekday vs Weekend:** Weekend average (**63.40/day**) edges weekday average (**59.46/day**).
- **Data Quality:** **26 zero-sale days** flagged for downtime vs true zero-demand verification.

## Dashboard Walkthrough (4 Pages)
1. **Executive Overview:** Headline KPIs, yearly trend, category share, monthly seasonality, and top categories bar.

![Executive Overview](executive_overview.jpeg)

2. **Category & Seasonality:** Pareto combo chart, yearly comparison, and gradient seasonality matrix.

![Category & Seasonality](category_seasonality.jpeg)

3. **Weekday & Hourly Demand:** Day-of-week column chart, hourly curve, and weekday vs weekend split.

![Weekday & Hourly Demand](weekday_hourly_demand.jpeg)

4. **Summary & Actions:** Core inventory, seasonal supply, weekend staffing, and data quality recommendations.

![Summary & Actions](summary_action.jpeg)

## Pipeline & Cross-Verification
- **Python:** Data cleaning, date/cutoff validation, EDA, and zero-sale audit.
- **SQL (PostgreSQL):** Structured tables (`sales_daily`, `sales_daily_long`, `sales_hourly`) and aggregation checks.
- **Power BI:** Explicit `_Measures` DAX table, controlled interactions, and healthcare-themed layout.
