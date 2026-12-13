# FMCG Sales Analytics

An end-to-end business data analytics project simulating a West Bengal FMCG distributor. This project takes raw sales data, processes it into a relational database, and builds management reporting dashboards in both Excel and Power BI.

## Project Architecture

The project follows a standard data pipeline:
Raw Data -> Power Query ETL -> MySQL Database -> Excel MIS & Power BI.

## Phases

- **Data:** 3 raw Excel source files (`Raw/`) and 6 cleaned CSV tables (`Processed/`).
  -> [View Data Folder](./Data/)

1. **Power Query ETL:** Cleaned 955 raw records, mapped location codes, and calculated business metrics like GST, cost, and profit.
   -> [View ETL Phase](./Power-Query-ETL/)

2. **MySQL Analysis:** Designed a 5-table relational database and wrote 114 SQL queries covering sales trends, product performance, and rep benchmarking.
   -> [View SQL Phase](./MySQL%20Analysis/)

3. **Excel MIS Reporting:** Built a Power Pivot data model with DAX measures, an executive dashboard, and static MIS reports using XLOOKUP and SUMIFS.
   -> [View Excel Phase](./Excel-MIS-Reporting/)

4. **Power BI Dashboard:** Connected directly to the MySQL database to build a 3-page interactive dashboard using a Snowflake Schema, advanced DAX (Time Intelligence), and maps.
   -> [View Power BI Phase](./Power-BI/)

## Key Business Insights

- Generated ₹4,83,305 in sales and ₹1,15,199 in profit (23.84% margin) across 500 orders.
- Wholesale Outlets drive 61.64% of total sales. General Trade yields a slightly higher profit margin than Modern Trade due to lower discounting.
- Bardhaman is the top-performing city, and Shubham Srivastava is the top Sales Representative.

## Technical Stack

- Data Preparation: Power Query, M-Code
- Database: MySQL (CTEs, Window Functions, Views)
- Reporting: Microsoft Excel (Power Pivot, DAX, Advanced Formulas)
- Visualization: Microsoft Power BI (DAX, Snowflake Schema, Bing Maps)

*Note: This project uses a simulated dataset covering January to December 2025. No real business or individual records are represented.*
