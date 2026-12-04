USE fmcg_sales_analytics;

-- Retailers whose total profit is higher than the average profit of all retailers
SELECT R1.RetailerID,
       R1.RetailerName,
       R1.Total_Profit
FROM      
    (SELECT R.RetailerID,
            R.RetailerName,
            COALESCE(SUM(S.Profit), 0) AS 'Total_Profit'
     FROM retailers AS R
     LEFT JOIN sales AS S 
     ON R.RetailerID = S.RetailerID
     GROUP BY R.RetailerID, R.RetailerName) AS R1
WHERE R1.Total_Profit > 
    (SELECT AVG(RT.Total_Profit)
       FROM
           (SELECT COALESCE(SUM(s.Profit), 0) AS 'Total_Profit'
            FROM retailers AS r 
            LEFT JOIN sales AS s
            ON r.RetailerID = s.RetailerID
            GROUP BY r.RetailerID) AS RT)
ORDER BY R1.Total_Profit DESC;


-- Retailers whose profit is above the average profit within their city
SELECT *
 FROM (
    SELECT r.RetailerID,
           r.RetailerName,
           c.City,
           COALESCE(sum(s.Profit), 0) AS 'Total_Profit',
           round(AVG(COALESCE(sum(s.Profit), 0)) OVER(PARTITION BY c.CityID), 2) AS 'City_Avg_Profit'
    FROM retailers AS r
    LEFT JOIN sales AS s
    ON  r.RetailerID = s.RetailerID
    INNER JOIN city_master AS c
    ON  r.CityID = c.CityID
    GROUP BY r.RetailerID, r.RetailerName, c.CityID, c.City
 ) AS t
WHERE t.Total_Profit > t.City_Avg_Profit
ORDER BY t.City, t.Total_Profit DESC;


-- Ranking retailers by total profit
SELECT 
    RetailerID,
    RetailerName,
    Total_Profit,
    DENSE_RANK() OVER(ORDER BY Total_Profit DESC) AS 'Profit_Rank'
FROM (
        SELECT r.RetailerID,
            r.RetailerName,
            COALESCE(sum(s.Profit), 0) AS 'Total_Profit'
        FROM retailers AS r
        LEFT JOIN sales AS s
        ON r.RetailerID = s.RetailerID
        GROUP BY r.RetailerID, r.RetailerName
) AS RetailerProfit;


-- Products performing above their category average profit
WITH Product_Profit as (
    SELECT p.ProductID,
           p.ProductName,
           p.Category,
           COALESCE(sum(s.Profit), 0) AS 'Total_Profit'
    FROM products AS p
    LEFT JOIN sales AS s
    ON p.ProductID = s.ProductID
    GROUP BY p.ProductID, p.ProductName, p.Category
)
SELECT *
FROM (
    SELECT ProductID,
           ProductName,
           Category,
           Total_Profit,
           ROUND(AVG(Total_Profit) OVER(PARTITION BY Category), 2) AS 'Category_Avg_Profit',
           DENSE_RANK() OVER(PARTITION BY Category ORDER BY Total_Profit DESC) AS 'Category_Rank'
    FROM Product_Profit
) AS t
WHERE t.Total_Profit > t.Category_Avg_Profit
ORDER BY t.Category, t.Category_Rank;


-- Sales rep performance compared with average sales rep profit
WITH Rep_Performance AS
    (
        SELECT sr.SalesRepID,
            sr.SalesRepName,
            COALESCE(sum(s.SalesAmount), 0) AS 'Total_Sales',
            COALESCE(sum(s.Profit), 0) AS 'Total_Profit'
        FROM sales_representatives AS sr
        LEFT JOIN sales AS s
        ON sr.SalesRepID = s.SalesRepID
        GROUP BY sr.SalesRepID, sr.SalesRepName
    )
        SELECT SalesRepID,
            SalesRepName,
            Total_Sales,
            Total_Profit,
            round(AVG(Total_Profit) OVER(), 2) AS 'Avg_Rep_Profit',
            CASE
                WHEN Total_Profit > AVG(Total_Profit) OVER() THEN 'Above Average'
                WHEN Total_Profit < AVG(Total_Profit) OVER() THEN 'Below Average'
                ELSE 'Average'
            END AS Profit_Benchmark
        FROM Rep_Performance
        ORDER BY Total_Profit desc;


-- City wise sales compared with average city sales
SELECT *
FROM (
    SELECT c.City,
           c.District,
           COALESCE(SUM(s.SalesAmount), 0) AS 'Total_Sales',
           ROUND(AVG(COALESCE(sum(s.SalesAmount), 0)) OVER(), 2) AS 'Avg_City_Sales'
    FROM city_master AS c
    LEFT JOIN retailers AS r
    ON c.CityID = r.CityID
    LEFT JOIN sales AS s
    ON r.RetailerID = s.RetailerID
    GROUP BY c.CityID, c.City, c.District
) AS City_Summary
ORDER BY Total_Sales DESC;


-- Mothly sales compared against overall monthly average
SELECT Sales_Month,
       Monthly_Sales,
       ROUND(AVG(Monthly_Sales) OVER(), 2) AS 'Avg_Monthly_Sales',
       ROUND(Monthly_Sales - AVG(Monthly_Sales) OVER(), 2) AS 'Variance_From_Avg'
FROM (
    SELECT DATE_FORMAT(SalesDate, '%Y-%m') AS 'Sales_Month',
           SUM(SalesAmount) AS 'Monthly_Sales'
    FROM sales
    GROUP BY DATE_FORMAT(SalesDate, '%Y-%m')
) AS m
ORDER BY Sales_Month ASC;