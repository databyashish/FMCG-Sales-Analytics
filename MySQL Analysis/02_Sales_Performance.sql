USE fmcg_sales_analytics;

-- Overall sales summary
SELECT 
        count(SalesID) AS 'Total_Transactions',
        SUM(Quantity) AS 'Total_Qty_Sold',
        SUM(GrossAmount) AS 'Gross_Sales',
        SUM(DiscountAmount) AS 'Total_Discount',
        SUM(SalesAmount) AS 'Net_Sales',
        SUM(InvoiceAmount) AS 'Total_Invoice_Amount',
        SUM(Profit) AS 'Total_Profit',
        ROUND(avg(SalesAmount), 2) AS 'Avg_Order_Value'
FROM sales;


-- Monthly sales and transaction trend
SELECT DATE_FORMAT(SalesDate, '%Y-%m') AS 'Sales_Month',
       COUNT(SalesID) AS 'No_of_Sales',
       SUM(Quantity) AS 'Total_Qty',
       SUM(SalesAmount) AS 'Total_Sales',
       SUM(Profit) AS 'Total_Profit'
FROM sales
GROUP BY DATE_FORMAT(SalesDate, '%Y-%m')
ORDER BY Sales_Month ASC;


-- Month over month sales comparison
SELECT t.Sales_Month,
       t.Total_Sales,
       LAG(t.Total_Sales) OVER(ORDER BY t.Sales_Month) AS 'Prev_Month_Sales',
       round(
           (t.Total_Sales - LAG(t.Total_Sales) OVER(ORDER BY t.Sales_Month)) 
           / NULLIF(LAG(t.Total_Sales) OVER(ORDER BY t.Sales_Month), 0) * 100 , 2) AS 'MoM_Growth_Pct'
FROM (
        SELECT DATE_FORMAT(SalesDate, '%Y-%m') AS 'Sales_Month',
            SUM(SalesAmount) AS 'Total_Sales'
        FROM sales
        GROUP BY DATE_FORMAT(SalesDate, '%Y-%m')
) t;


-- Quarterly performance
SELECT CONCAT('Q', QUARTER(SalesDate)) AS 'Quarter_Name',
       COUNT(SalesID) AS 'Total_Transactions',
       SUM(SalesAmount) AS 'Total_Sales',
       SUM(Profit) AS Total_Profit,
       ROUND(AVG(SalesAmount), 2) AS 'Avg_Sale_Value'
FROM sales
GROUP BY Quarter_Name
ORDER BY Quarter_Name;


-- Sales split by retail channel
SELECT r.RetailChannel,
       COUNT(s.SalesID) AS 'No_of_Sales',
       SUM(s.SalesAmount) AS 'Total_Sales',
       ROUND(SUM(s.SalesAmount) / SUM(SUM(s.SalesAmount)) OVER() * 100, 2) as 'Sales_Share_Pct',
       SUM(s.Profit) AS 'Total_Profit'
FROM sales AS s
INNER JOIN retailers AS r
ON s.RetailerID = r.RetailerID
GROUP BY r.RetailChannel
Order by Total_Sales desc;


-- City wise sales distribution
SELECT c.City,
       c.District,
       COUNT(s.SalesID) AS No_of_Sales,
       SUM(s.SalesAmount) AS 'Total_Sales',
       SUM(s.Profit) AS 'Total_Profit'
FROM sales AS s
INNER JOIN retailers AS r
on s.RetailerID = r.RetailerID
INNER JOIN city_master AS c
on r.CityID = c.CityID
GROUP BY c.City, c.District
ORDER BY Total_Sales DESC;


-- Transaction size distribution
SELECT 
        CASE
            WHEN SalesAmount >= 2000 THEN 'High Value'
            WHEN SalesAmount >= 800 THEN 'Medium Value'
            ELSE 'Low Value'
        END AS Order_Bracket,
        COUNT(SalesID) AS 'No_of_Orders',
        SUM(SalesAmount) AS 'Total_Sales',
        ROUND(avg(SalesAmount), 2) AS 'Avg_Order_Value'
FROM sales
GROUP BY Order_Bracket
ORDER BY Total_Sales DESC;