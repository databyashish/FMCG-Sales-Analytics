# DAX Measures (`Key_Measures`)

All 31 semantic model measures and 1 visual calculation exported via `INFO.VIEW.MEASURES()`.

| Measure | Table | Formula |
| :--- | :--- | :--- |
| Total Sales | Key_Measures | `SUM(sales[SalesAmount])` |
| Total Profit | Key_Measures | `SUM(sales[Profit])` |
| Total Discount | Key_Measures | `SUM(sales[DiscountAmount])` |
| Total Cost | Key_Measures | `SUM(sales[CostAmount])` |
| Total Orders | Key_Measures | `DISTINCTCOUNT(sales[InvoiceNO])` |
| Total Quantity | Key_Measures | `SUM(sales[Quantity])` |
| Avg Order Value | Key_Measures | `DIVIDE([Total Sales], [Total Orders], 0)` |
| Avg Order Discount | Key_Measures | `DIVIDE([Total Discount], [Total Orders])` |
| Avg Order Profit | Key_Measures | `DIVIDE([Total Profit], [Total Orders])` |
| Avg Profit Unit | Key_Measures | `DIVIDE([Total Profit], [Total Quantity])` |
| Profit Margin % | Key_Measures | `DIVIDE([Total Profit], [Total Sales], 0)` |
| Discount % | Key_Measures | `DIVIDE([Total Discount], SUM(sales[GrossAmount]), 0)` |
| Previous Month Sales | Key_Measures | `CALCULATE([Total Sales], DATEADD(DateTable[Date], -1, MONTH))` |
| MOM Sales Growth % | Key_Measures | `DIVIDE([Total Sales] - [Previous Month Sales], [Previous Month Sales])` |
| Previous Month Profit | Key_Measures | `CALCULATE([Total Profit], DATEADD(DateTable[Date], -1, MONTH))` |
| MOM Profit Growth % | Key_Measures | `DIVIDE([Total Profit] - [Previous Month Profit], [Previous Month Profit])` |
| Active SKUs | Key_Measures | `DISTINCTCOUNT(sales[ProductID])` |
| Total Catalog SKUs | Key_Measures | `COUNTROWS(products)` |
| Unsold SKUs | Key_Measures | `[Total Catalog SKUs] - [Active SKUs]` |
| Unsold SKUs % | Key_Measures | `DIVIDE([Unsold SKUs], [Total Catalog SKUs], 0)` |
| Active Retailers | Key_Measures | `DISTINCTCOUNT(sales[RetailerID])` |
| Active Sales Reps | Key_Measures | `DISTINCTCOUNT(sales[SalesRepID])` |
| Active City | Key_Measures | `CALCULATE(DISTINCTCOUNT(retailers[CityID]), sales)` |
| Avg Retailer Sales | Key_Measures | `DIVIDE([Total Sales], [Active Retailers])` |
| Avg Retailer Orders | Key_Measures | `DIVIDE([Total Orders], [Active Retailers])` |
| Avg Rep Sales | Key_Measures | `DIVIDE([Total Sales], [Active Sales Reps])` |
| Avg Rep Profit | Key_Measures | `DIVIDE([Total Profit], [Active Sales Reps])` |
| Avg Rep Orders | Key_Measures | `DIVIDE([Total Orders], [Active Sales Reps])` |
| Avg City Sales | Key_Measures | `DIVIDE([Total Sales], [Active City])` |
| Avg City Profit | Key_Measures | `DIVIDE([Total Profit], [Active City])` |
| Avg City Orders | Key_Measures | `DIVIDE([Total Orders], [Active City])` |
| YTD Sales *(Visual Calc)* | Quarterly Matrix | `RUNNINGSUM([Total Sales])` |
