# Power Query ETL

Data prep phase for the FMCG Sales Analytics project. Cleaned 3 raw Excel files and built 2 reference tables (City_Master, Sales_Representatives) totaling 955 rows for MySQL, Excel, and Power BI.

## What was done
- Fixed data types and formatting across Sales, Products, and Retailers.
- Merged cities into retailers (normalized for MySQL) and products into sales for cost amounts.
- Added business metrics (gross, discount, GST, invoice, cost, profit, margin) and recalculated sales amount to validate raw data.
- Checked for missing values, duplicates, and verified totals.

## File Deliverables
- M-Code: 6 Power Query scripts
- Screenshots: transformation and quality checks

Simulated 2025 FMCG dataset. Next stage: MySQL database setup and business analysis.
