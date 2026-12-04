USE fmcg_sales_analytics;

-- Overall revenue, cost and profit summary
SELECT 
        COUNT(SalesID) AS 'No_of_Sales',
        SUM(GrossAmount) AS 'Gross_Sales',
        SUM(DiscountAmount) AS 'Total_Discount',
        SUM(SalesAmount) AS 'Net_Sales',
        SUM(CostAmount) AS 'Total_Cost',
        SUM(Profit) AS 'Total_Profit',
        ROUND(SUM(Profit) / NULLIF(SUM(SalesAmount), 0) * 100, 2) AS 'Profit_Margin_Pct',
        ROUND(AVG(Profit), 2) AS 'Avg_Profit'
FROM sales;


-- Monthly profit and margin trend
SELECT DATE_FORMAT(SalesDate, '%Y-%m') AS Sales_Month,
       SUM(SalesAmount) AS 'Net_Sales',
       SUM(CostAmount) AS 'Total_Cost',
       SUM(Profit) AS 'Total_Profit',
       ROUND(SUM(Profit) / NULLIF(SUM(SalesAmount), 0) * 100, 2) AS 'Profit_Margin'
FROM sales
GROUP BY DATE_FORMAT(SalesDate, '%Y-%m')
ORDER BY Sales_Month ASC;


-- Profitability by product category
SELECT p.Category,
       SUM(s.Quantity) AS 'Total_Units',
       SUM(s.SalesAmount) AS 'Net_Sales',
       SUM(s.CostAmount) AS 'Total_Cost',
       SUM(s.Profit) as 'Total_Profit',
       ROUND(SUM(s.Profit) / NULLIF(SUM(s.SalesAmount), 0) * 100, 2) AS Profit_Margin_Pct,
       ROUND(SUM(s.CostAmount) / NULLIF(SUM(s.SalesAmount), 0) * 100, 2) AS Cost_Ratio_Pct
FROM sales AS s
INNER JOIN products AS p
ON s.ProductID = p.ProductID
GROUP BY p.Category
ORDER BY Total_Profit DESC;


-- Profitability by retail channel
SELECT r.RetailChannel,
       COUNT(s.SalesID) AS 'No_of_Transactions',
       SUM(s.SalesAmount) AS 'Net_Sales',
       SUM(s.CostAmount) AS 'Total_Cost',
       SUM(s.Profit) AS 'Total_Profit',
       ROUND(SUM(s.Profit) / NULLIF(SUM(s.SalesAmount), 0) * 100, 2) AS Margin_Pct
FROM sales AS s
JOIN retailers AS r
ON s.RetailerID = r.RetailerID
GROUP BY r.RetailChannel
ORDER BY Total_Profit DESC;


-- Top 10 most profitable products
SELECT p.ProductID,
       p.ProductName,
       p.Brand,
       p.Category,
       SUM(s.Quantity) AS 'Qty_Sold',
       SUM(s.SalesAmount) AS 'Net_Sales',
       SUM(s.Profit) AS 'Total_Profit',
       ROUND(SUM(s.Profit) / NULLIF(SUM(s.SalesAmount), 0) * 100, 2) AS Margin_Pct
FROM products AS p
INNER JOIN sales AS s
ON p.ProductID = s.ProductID
GROUP BY p.ProductID, p.ProductName, p.Brand, p.Category
ORDER BY Total_Profit DESC
LIMIT 10;


-- How discount affects profitability
SELECT 
    CASE
        WHEN DiscountPercent = 0 THEN 'No Discount'
        WHEN DiscountPercent <= 5 THEN 'Up to 5%'
        WHEN DiscountPercent <= 10 THEN '5% to 10%'
        ELSE 'Above 10%'
    END AS Discount_Range,
    COUNT(SalesID) AS 'No_of_Sales',
    SUM(SalesAmount) AS 'Net_Sals',
    SUM(DiscountAmount) AS 'Total_Discount',
    SUM(Profit) AS 'Total_Profit',
    ROUND(SUM(Profit) / NULLIF(SUM(SalesAmount), 0) * 100, 2) AS Profit_Margin_Pct
FROM sales
GROUP BY Discount_Range
ORDER BY Profit_Margin_Pct DESC;


-- Retailer profitability status
SELECT r.RetailerID,
       r.RetailerName,
       r.RetailChannel,
       COUNT(s.SalesID) AS 'No_of_Sales',
       COALESCE(SUM(s.SalesAmount), 0) AS 'Net_Sales',
       COALESCE(SUM(s.Profit), 0) AS 'Total_Profit',
       round(SUM(s.Profit) / NULLIF(sum(s.SalesAmount), 0) * 100, 2) AS 'Profit_Margin',
       CASE
           WHEN COUNT(s.SalesID) = 0 THEN 'No Activity'
           WHEN SUM(s.Profit) <= 0 THEN 'Loss Making'
           WHEN (SUM(s.Profit) / NULLIF(SUM(s.SalesAmount), 0) * 100) >= 20 THEN 'High Margin'
           WHEN (SUM(s.Profit) / NULLIF(SUM(s.SalesAmount), 0) * 100) >= 10 THEN 'Medium Margin'
           ELSE 'Low Margin'
       END AS Business_Status
FROM retailers AS r
LEFT JOIN sales AS s
on r.RetailerID = s.RetailerID
GROUP BY r.RetailerID, r.RetailerName, r.RetailChannel
ORDER BY Total_Profit DESC;


-- High sales products with low profit margin (below 20%)
SELECT p.ProductID,
       p.ProductName,
       p.Category,
       SUM(s.SalesAmount) AS 'Net_Sales',
       SUM(s.Profit) AS 'Total_Profit',
       ROUND(SUM(s.Profit) / NULLIF(sum(s.SalesAmount), 0) * 100, 2) AS 'Margin_Pct'
FROM products AS p
INNER JOIN sales AS s
ON p.ProductID = s.ProductID
GROUP BY p.ProductID, p.ProductName, p.Category
HAVING SUM(s.SalesAmount) > 2000
   AND (SUM(s.Profit) / NULLIF(SUM(s.SalesAmount), 0) * 100) < 20
ORDER BY Net_Sales DESC;