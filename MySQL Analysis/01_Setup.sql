DROP DATABASE IF EXISTS fmcg_sales_analytics;
CREATE DATABASE fmcg_sales_analytics;
USE fmcg_sales_analytics;

CREATE TABLE    city_master 
                ( CityID varchar(10) PRIMARY KEY,
                City VARCHAR(100) NOT NULL,
                District VARCHAR(100) NOT NULL,
                State VARCHAR(100) NOT NULL,
                PinCode VARCHAR(6) 	NOT NULL
 );

CREATE TABLE products (
                ProductID VARCHAR(10) PRIMARY KEY UNIQUE,
                SKU VARCHAR(20) NOT NULL UNIQUE,
                ProductName VARCHAR(150) NOT NULL,
                Brand VARCHAR(100) NOT NULL,
                Category VARCHAR(100) NOT NULL,
                SubCategory VARCHAR(100) NOT NULL,
                PackSize VARCHAR(50) NOT NULL,
                ManufacturingCost DECIMAL(10,2) NOT NULL,
                SellingPrice DECIMAL(10,2) NOT NULL,
                MRP DECIMAL(5,2) NOT NULL,
                GSTPercent DECIMAL(10,2) NOT null,
                ProductStatus VARCHAR(20) NOT NULL,
                LaunchDate DATE NOT NULL,
                ShelfLifeDays INT NOT NULL,
                ManufacturingPlant VARCHAR(100) NOT NULL
);


CREATE TABLE retailers (
                RetailerID VARCHAR(10) PRIMARY KEY,
                RetailerName VARCHAR(150) NOT NULL,
                RetailChannel VARCHAR(50) NOT NULL,
                OutletType VARCHAR(50) NOT NULL,
                DistributorID VARCHAR(10) NOT NULL,
                SalesRepID VARCHAR(10) NOT NULL,
                RetailerStatus VARCHAR(20) NOT NULL,
                CreatedDate DATE NOT NULL,
                MobileNumber VARCHAR(15) NOT NULL,
                CityID VARCHAR(10) NOT NULL
);

CREATE TABLE sales_representatives (
                SalesRepID VARCHAR(10) PRIMARY KEY,
                SalesRepName VARCHAR(100) NOT NULL,
                Village VARCHAR(100),
                District VARCHAR(100) NOT NULL,
                State VARCHAR(100) NOT NULL,
                MobileNumber VARCHAR(15) NOT NULL UNIQUE,
                Email VARCHAR(150) NOT NULL UNIQUE,
                JoiningDate DATE NOT NULL,
                SalesRepStatus VARCHAR(100) NOT NULL
);

-- Profit kept virtual to avoid csv calculation issues
CREATE TABLE sales (
                SalesID VARCHAR(10) PRIMARY KEY,
                InvoiceNO VARCHAR(20) NOT NULL,
                SalesDate DATE NOT NULL,
                RetailerID VARCHAR(10) NOT NULL,
                SalesRepID VARCHAR(10) NOT NULL,
                ProductID VARCHAR(10) NOT NULL,
                Quantity INT UNSIGNED Not null,
                UnitSellingPrice Decimal(10,2) NOT NULL,
                DiscountPercent Decimal(5,2) NOT NULL,
                GSTPercent DECIMAL(5,2) NOT NULL,
                GrossAmount DECIMAL(10,2) NOT NULL,
                DiscountAmount DECIMAL(10,2) NOT NULL,
                SalesAmount DECIMAL(10,2) NOT NULL,
                GSTAmount DECIMAL(10,2) NOT NULL,
                InvoiceAmount DECIMAL(10,2) NOT NULL,
                ManufacturingCost DECIMAL(10,2) NOT NULL,
                CostAmount DECIMAL(10,2) NOT NULL,
                Profit DECIMAL(10,2) GENERATED ALWAYS AS (
                ROUND(SalesAmount - CostAmount, 2)
                ) VIRTUAL
);


ALTER TABLE retailers
ADD CONSTRAINT Fk_retailers_City
FOREIGN KEY (CityID)
REFERENCES city_master(CityID);

ALTER TABLE retailers
ADD CONSTRAINT FK_Retailers_SalesRepresentatives
FOREIGN KEY (SalesRepID)
REFERENCES sales_representatives(SalesRepID);

ALTER TABLE sales
ADD CONSTRAINT FK_Sales_Products
FOREIGN KEY (ProductID)
REFERENCES products(ProductID);

ALTER TABLE sales
ADD CONSTRAINT FK_Sales_Retailers
FOREIGN KEY (RetailerID)
REFERENCES retailers(RetailerID);

ALTER TABLE sales 
ADD CONSTRAINT FK_Sales_SalesRepresentatives
FOREIGN KEY (SalesRepID)
REFERENCES sales_representatives(SalesRepID);


-- Loading csv files
LOAD DATA LOCAL INFILE 'C:/Users/ashis/FMCG-Sales-Analytics/Data/Processed/City_Master.csv'
INTO TABLE city_master
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(CityID, City, District, State, PinCode);

LOAD DATA LOCAL INFILE 'C:/Users/ashis/FMCG-Sales-Analytics/Data/Processed/Sales_Representatives.csv'
INTO TABLE sales_representatives
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
SalesRepID,
SalesRepName,
Village,
District,
State,
MobileNumber,
Email,
@JoiningDate,
SalesRepStatus
)
SET JoiningDate = STR_TO_DATE(@JoiningDate, '%d-%m-%Y');

LOAD DATA LOCAL INFILE 'C:/Users/ashis/FMCG-Sales-Analytics/data/Processed/Products.csv'
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
ProductID,
SKU,
ProductName,
Brand,
Category,
SubCategory,
PackSize,
ManufacturingCost,
SellingPrice,
MRP,
GSTPercent,
ProductStatus,
@LaunchDate,
ShelfLifeDays,
ManufacturingPlant
)
SET LaunchDate = STR_TO_DATE(@LaunchDate, '%d-%m-%Y');

LOAD DATA LOCAL INFILE 'C:/Users/ashis/FMCG-Sales-Analytics/Data/Processed/Retailers_Normalized.csv'
INTO TABLE retailers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(RetailerID, RetailerName, RetailChannel, OutletType, DistributorID, SalesRepID, RetailerStatus, @CreatedDate, MobileNumber, CityID)
SET CreatedDate = STR_TO_DATE(@CreatedDate, '%d-%m-%Y');

LOAD DATA LOCAL INFILE 'C:/Users/ashis/FMCG-Sales-Analytics/Data/Processed/sales.csv'
INTO TABLE sales
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
SalesID,
InvoiceNO,
@SalesDate,
RetailerID,
SalesRepID,
ProductID,
Quantity,
UnitSellingPrice,
DiscountPercent,
GSTPercent,
GrossAmount,
DiscountAmount,
SalesAmount,
GSTAmount,
InvoiceAmount,
ManufacturingCost,
CostAmount
)
SET SalesDate = STR_TO_DATE(@SalesDate, '%d-%m-%Y');


-- Checking row counts
SELECT 'city_master' AS 'Table_Name', COUNT(*) AS 'Total_Rows' FROM city_master
UNION ALL
SELECT 'sales_representatives', COUNT(*) FROM sales_representatives
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'retailers', COUNT(*) FROM retailers
UNION ALL
SELECT 'sales', COUNT(*) FROM sales;

SELECT MIN(SalesDate) AS First_Sale_Date,
       MAX(SalesDate) AS Last_Sale_Date
FROM sales;

-- Null record check
SELECT count(*) AS 'Unmatched_Retailers'
FROM sales AS s
LEFT JOIN retailers AS r
ON s.RetailerID = r.RetailerID
WHERE r.RetailerID is null;

SELECT count(*) AS Unmatched_Products
FROM sales AS s
LEFT JOIN products AS p
ON s.ProductID = p.ProductID
WHERE p.ProductID IS NULL;

SELECT count(*) AS 'Unmatched_Cities'
FROM retailers AS r
LEFT JOIN city_master AS c
on r.CityID = c.CityID
WHERE c.CityID IS NULL;