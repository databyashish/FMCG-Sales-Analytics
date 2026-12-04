USE fmcg_sales_analytics;

-- Category wise sales and revenue share
SELECT p.Category,
       COUNT(DISTINCT p.ProductID) AS 'Active_Products_Sold',
       SUM(s.Quantity) AS 'Total_Qty',
       SUM(s.SalesAmount) AS 'Net_Sales',
       ROUND(SUM(s.SalesAmount) / SUM(SUM(s.SalesAmount)) OVER() * 100, 2) AS Sales_Share_Pct,
       SUM(s.Profit) AS 'Total_Profit'
FROM sales AS s
INNER JOIN products AS p
ON s.ProductID = p.ProductID
GROUP BY p.Category
ORDER BY Net_Sales DESC;


-- Brand performance overview
SELECT p.Brand,
       COUNT(s.SalesID) AS No_of_Transactions,
       SUM(s.Quantity) AS 'Units_Sold',
       SUM(s.SalesAmount) AS Total_Sales,
       SUM(s.Profit) AS 'Total_Profit',
       ROUND(AVG(p.SellingPrice), 2) AS Avg_Selling_Price
From sales AS s
JOIN products AS p
on s.ProductID = p.ProductID
GROUP BY p.Brand
ORDER BY Total_Sales desc;


-- Top 10 products by net sales and margin
SELECT  p.ProductID,
        p.ProductName,
        p.Brand,
        p.Category,
        SUM(s.Quantity) AS Qty_Sold,
        SUM(s.SalesAmount) AS 'Total_Sales',
        SUM(s.Profit) AS 'Total_Profit',
        ROUND(SUM(s.Profit) / NULLIF(SUM(s.SalesAmount), 0) * 100, 2) AS Profit_Margin_Pct
FROM products AS p
INNER JOIN sales AS s
ON p.ProductID = s.ProductID
GROUP BY p.ProductID, p.ProductName, p.Brand, p.Category
ORDER BY Total_Sales DESC
LIMIT 10;


-- Top 10 products by quantity sold
SELECT p.ProductID,
       p.ProductName,
       p.Brand,
       p.Category,
       SUM(s.Quantity) AS 'Total_Qty_Sold',
       COUNT(s.SalesID) AS 'No_of_Transactions'
FROM products AS p
INNER JOIN sales AS s
ON p.ProductID = s.ProductID
GROUP BY p.ProductID, p.ProductName, p.Brand, p.Category
ORDER BY Total_Qty_Sold DESC
limit 10;


-- Bottom 10 slow moving products (only products with at least 1 sale)
SELECT p.ProductID,
       p.ProductName,
       p.Category,
       count(s.SalesID) AS 'No_of_Sales',
       SUM(s.Quantity) AS Total_Qty,
       SUM(s.SalesAmount) AS Net_Sales
From products AS p
INNER JOIN sales AS s
ON p.ProductID = s.ProductID
GROUP BY p.ProductID, p.ProductName, p.Category
Order by Net_Sales ASC
limit 10;


-- Products with zero sales
SELECT p.ProductID,
       p.ProductName,
       p.Brand,
       p.Category,
       p.SellingPrice,
       p.ProductStatus
FROM products AS p
LEFT JOIN sales AS s
ON p.ProductID = s.ProductID
WHERE s.SalesID IS NULL
ORDER BY p.Category, p.SellingPrice DESC;


-- Unsold product count by category
SELECT p.Category,
       count(p.ProductID) AS 'Total_Products',
       SUM(CASE WHEN s.ProductID IS NULL THEN 1 ELSE 0 END) AS 'Unsold_Products'
FROM products AS p
        LEFT JOIN (
            SELECT DISTINCT ProductID FROM sales
        ) AS s
ON p.ProductID = s.ProductID
GROUP BY p.Category
ORDER BY Unsold_Products DESC;


-- Sales by manufacturing plant
SELECT p.ManufacturingPlant,
       COUNT(DISTINCT p.ProductID) AS 'Products_Sold',
       SUM(s.Quantity) AS 'Total_Units',
       SUM(s.SalesAmount) AS 'Total_Sales',
       SUM(s.Profit) AS 'Total_Profit'
FROM sales AS s
INNER JOIN products AS p
ON s.ProductID = p.ProductID
GROUP BY p.ManufacturingPlant
ORDER BY Total_Sales DESC;


-- Top 3 products in each category by sales
SELECT *
        FROM (
            SELECT p.Category,
                p.ProductID,
                p.ProductName,
                SUM(s.SalesAmount) AS 'Total_Sales',
                DENSE_RANK() OVER(PARTITION BY p.Category ORDER BY SUM(s.SalesAmount) DESC) AS Category_Rank
            FROM products AS p
            INNER JOIN sales AS s
            ON p.ProductID = s.ProductID
            GROUP BY p.Category, p.ProductID, p.ProductName
        ) AS t
WHERE t.Category_Rank <= 3;