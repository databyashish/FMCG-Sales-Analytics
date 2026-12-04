USE fmcg_sales_analytics;

-- Top 10 retailers by net sales and revenue share
SELECT r.RetailerID,
       r.RetailerName,
       r.RetailChannel,
       c.City,
       COUNT(s.SalesID) AS 'No_of_Sales',
       SUM(s.Quantity) AS Total_Units,
       SUM(s.SalesAmount) AS Total_Sales,
       ROUND(SUM(s.SalesAmount) / SUM(SUM(s.SalesAmount)) OVER() * 100, 2) AS 'Sales_Share_Pct',
       SUM(s.Profit) AS Total_Profit
FROM sales AS s
INNER JOIN retailers AS r
ON s.RetailerID = r.RetailerID
JOIN city_master AS c
ON r.CityID = c.CityID
GROUP BY r.RetailerID, r.RetailerName, r.RetailChannel, c.City
ORDER BY Total_Sales DESC
LIMIT 10;


-- Retailers with no recorded sales
SELECT r.RetailerID,
       r.RetailerName,
       r.RetailChannel,
       r.OutletType,
       r.RetailerStatus,
       c.City,
       c.District
FROM retailers AS r
LEFT JOIN sales AS s
ON r.RetailerID = s.RetailerID
LEFT JOIN city_master c
ON r.CityID = c.CityID
WHERE s.SalesID IS NULL
ORDER BY r.RetailerName;


-- Performance by retail channel and outlet type
SELECT 
        r.RetailChannel,
        r.OutletType,
        COUNT(DISTINCT r.RetailerID) AS 'Active_Retailers',
        COUNT(s.SalesID) AS 'No_of_Transactions',
        SUM(s.SalesAmount) AS 'Net_Sales',
        SUM(s.Profit) AS Total_Profit,
        ROUND(AVG(s.SalesAmount), 2) AS 'Avg_Order_Value'
FROM retailers r
INNER JOIN sales s
ON r.RetailerID = s.RetailerID
GROUP BY r.RetailChannel, r.OutletType
ORDER BY r.RetailChannel, Net_Sales DESC;


-- Retailer segmentation based on order frequency
SELECT r.RetailerID,
       r.RetailerName,
       r.RetailChannel,
       COUNT(s.SalesID) AS 'No_of_Orders',
       COALESCE(SUM(s.SalesAmount), 0) AS Total_Sales,
       CASE
           WHEN COUNT(s.SalesID) = 0 THEN 'No Activity'
           WHEN COUNT(s.SalesID) >= 6 THEN 'High Frequency'
           WHEN COUNT(s.SalesID) >= 3 THEN 'Regular'
           ELSE 'Low Frequency'
       END AS Activity_Status
FROM retailers AS r
LEFT JOIN sales AS s
ON r.RetailerID = s.RetailerID
GROUP BY r.RetailerID, r.RetailerName, r.RetailChannel
ORDER BY No_of_Orders DESC, Total_Sales DESC;


-- Sales rep performance and profit ranking
SELECT sr.SalesRepID,
       sr.SalesRepName,
       sr.District,
       COUNT(s.SalesID) AS 'Total_Transactions',
       COUNT(DISTINCT s.RetailerID) as 'Retailers_Served',
       SUM(s.SalesAmount) AS 'Net_Sales',
       SUM(s.Profit) AS 'Total_Profit',
       ROUND(SUM(s.Profit) / NULLIF(SUM(s.SalesAmount), 0) * 100, 2) AS 'Profit_Margin_Pct',
       DENSE_RANK() OVER(ORDER BY SUM(s.Profit) DESC) AS 'Profit_Rank'
FROM sales_representatives AS sr
LEFT JOIN sales s
ON sr.SalesRepID = s.SalesRepID
GROUP BY sr.SalesRepID, sr.SalesRepName
ORDER BY Profit_Rank;


-- Assigned retailers vs active buying retailers per sales rep
SELECT sr.SalesRepID,
       sr.SalesRepName,
       COUNT(DISTINCT r.RetailerID) AS 'Assigned_Retailers',
       COUNT(DISTINCT s.RetailerID) AS 'Active_Retailers',
       ROUND(COUNT(DISTINCT s.RetailerID) / NULLIF(COUNT(DISTINCT r.RetailerID), 0) * 100, 2) as 'Activation_Rate_Pct',
       SUM(s.SalesAmount) AS 'Net_Sales'
FROM sales_representatives sr
LEFT JOIN retailers r
ON sr.SalesRepID = r.SalesRepID
LEFT JOIN sales s
ON r.RetailerID = s.RetailerID
GROUP BY sr.SalesRepID, sr.SalesRepName
ORDER BY Activation_Rate_Pct DESC;


-- Sales rep performance split by retail channel
SELECT sr.SalesRepName,
       r.RetailChannel,
       COUNT(s.SalesID) AS 'No_of_Sales',
       SUM(s.SalesAmount) AS 'Net_Sales',
       SUM(s.Profit) AS 'Total_Profit'
FROM sales AS s
INNER JOIN sales_representatives AS sr
ON s.SalesRepID = sr.SalesRepID
INNER JOIN retailers AS r
ON s.RetailerID = r.RetailerID
GROUP BY sr.SalesRepName, r.RetailChannel
ORDER BY sr.SalesRepName, Net_Sales DESC;