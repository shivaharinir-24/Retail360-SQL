USE RETAIL360;
GO

INSERT INTO Operations.Stores
    (StoreCode, StoreName, City, State,
     StoreType, OpeningDate, MonthlyTarget)
VALUES
    ('CHN001', 'Retail360 Chennai Flagship',
     'Chennai', 'Tamil Nadu', 'Flagship',
     '2020-01-15', 5000000);

USE RETAIL360;
GO

INSERT INTO Operations.Stores
    (StoreCode, StoreName, City, State,
     StoreType, OpeningDate, MonthlyTarget)
VALUES
  

    ('CHN002', 'Retail360 Chennai Supermarket',
     'Chennai', 'Tamil Nadu', 'Supermarket',
     '2021-06-10', 2500000),

    ('CBE001', 'Retail360 Coimbatore Outlet',
     'Coimbatore', 'Tamil Nadu', 'Outlet',
     '2022-03-20', 1200000),

    ('MDU001', 'Retail360 Madurai Supermarket',
     'Madurai', 'Tamil Nadu', 'Supermarket',
     '2023-05-12', 1800000),

    ('BLR001', 'Retail360 Bengaluru Flagship',
     'Bengaluru', 'Karnataka', 'Flagship',
     '2020-08-01', 5500000),

    ('BLR002', 'Retail360 Bengaluru Supermarket',
     'Bengaluru', 'Karnataka', 'Supermarket',
     '2022-07-15', 2800000),

    ('MUM001', 'Retail360 Mumbai Flagship',
     'Mumbai', 'Maharashtra', 'Flagship',
     '2019-11-10', 6000000),

    ('PUN001', 'Retail360 Pune Supermarket',
     'Pune', 'Maharashtra', 'Supermarket',
     '2021-09-18', 2400000),

    ('HYD001', 'Retail360 Hyderabad Flagship',
     'Hyderabad', 'Telangana', 'Flagship',
     '2020-12-05', 4500000),

    ('HYD002', 'Retail360 Hyderabad Outlet',
     'Hyderabad', 'Telangana', 'Outlet',
     '2023-02-10', 1500000),

    ('DEL001', 'Retail360 Delhi Flagship',
     'Delhi', 'Delhi', 'Flagship',
     '2019-04-25', 5800000),

    ('DEL002', 'Retail360 Delhi Supermarket',
     'Delhi', 'Delhi', 'Supermarket',
     '2022-11-20', 3000000),

    ('KOL001', 'Retail360 Kolkata Supermarket',
     'Kolkata', 'West Bengal', 'Supermarket',
     '2021-04-14', 2200000),

    ('AHM001', 'Retail360 Ahmedabad Outlet',
     'Ahmedabad', 'Gujarat', 'Outlet',
     '2023-08-15', 1400000),

    ('KOC001', 'Retail360 Kochi Supermarket',
     'Kochi', 'Kerala', 'Supermarket',
     '2022-05-10', 2000000);

SELECT *
FROM Operations.Stores;

SELECT
    COUNT(*) AS TotalStores,
    COUNT(DISTINCT City) AS TotalCities,
    COUNT(DISTINCT State) AS TotalStates,
    SUM(MonthlyTarget) AS TotalMonthlyTarget
FROM Operations.Stores;

SELECT * FROM OPERATIONS.STORES;

SELECT SUM(MONTHLYTARGET) AS TOTALMONTHLYREVENUE
FROM OPERATIONS.STORES;

SELECT StoreType, COUNT(*) AS TotalStores
FROM Operations.Stores
GROUP BY StoreType;

SELECT * FROM OPERATIONS.STORES
WHERE STORETYPE = 'FLAGSHIP';

SELECT * FROM OPERATIONS.STORES
WHERE STORECODE LIKE 'CHN%';

SELECT * FROM OPERATIONS.STORES;

SELECT TOP 5
STORECODE, STORENAME, CITY, MONTHLYTARGET
FROM OPERATIONS.STORES
ORDER BY MONTHLYTARGET DESC;

SELECT
    State,
    SUM(MonthlyTarget) AS TotalMonthlyTarget
FROM Operations.Stores
GROUP BY State
ORDER BY TotalMonthlyTarget DESC;

SELECT
    StoreType,
    ROUND(AVG(MonthlyTarget), 2) AS AverageMonthlyTarget
FROM Operations.Stores
GROUP BY StoreType
ORDER BY AverageMonthlyTarget DESC;

SELECT
    StoreCode,
    StoreName,
    City,
    OpeningDate,
    YEAR(OpeningDate) AS OpeningYear
FROM Operations.Stores
WHERE YEAR(OpeningDate) >= 2022
ORDER BY OpeningDate DESC;

USE RETAIL360;
GO

-- Verify category IDs

SELECT
    CategoryID,
    CategoryName
FROM Inventory.Categories
ORDER BY CategoryID;

-- Verify supplier IDs

SELECT
    SupplierID,
    SupplierName
FROM Inventory.Suppliers
ORDER BY SupplierID;

-- Verify existing product count

SELECT COUNT(*) AS ExistingProducts
FROM Inventory.Products;

USE RETAIL360;
GO

DECLARE @Counter INT = 1;
DECLARE @CategoryID INT;
DECLARE @SupplierID INT;
DECLARE @ProductNumber INT;
DECLARE @ProductName VARCHAR(150);
DECLARE @SKU VARCHAR(50);
DECLARE @CostPrice DECIMAL(12,2);
DECLARE @SellingPrice DECIMAL(12,2);
DECLARE @BasePrice INT;

WHILE @Counter <= 200
BEGIN

    -- Assign 20 products to each category
    SET @CategoryID = ((@Counter - 1) / 20) + 1;

    -- Product number within each category
    SET @ProductNumber = ((@Counter - 1) % 20) + 1;

    -- Rotate between three corresponding suppliers
    SET @SupplierID = @CategoryID
        + (((@ProductNumber - 1) % 3) * 10);

    -- Generate product names
    SET @ProductName =
        CASE @CategoryID
            WHEN 1 THEN 'Electronics Product'
            WHEN 2 THEN 'Fashion Product'
            WHEN 3 THEN 'Beauty Product'
            WHEN 4 THEN 'Grocery Product'
            WHEN 5 THEN 'Kitchen Product'
            WHEN 6 THEN 'Wellness Product'
            WHEN 7 THEN 'Fitness Product'
            WHEN 8 THEN 'Stationery Product'
            WHEN 9 THEN 'Gaming Product'
            WHEN 10 THEN 'Furniture Product'
        END;

    SET @ProductName =
        CONCAT(@ProductName, ' ', @ProductNumber);

    -- Generate unique SKU
    SET @SKU = CONCAT('RTL-SKU-', @Counter);

    -- Assign category-specific base prices
    SET @BasePrice =
        CASE @CategoryID
            WHEN 1 THEN 2000
            WHEN 2 THEN 300
            WHEN 3 THEN 150
            WHEN 4 THEN 50
            WHEN 5 THEN 500
            WHEN 6 THEN 200
            WHEN 7 THEN 400
            WHEN 8 THEN 30
            WHEN 9 THEN 500
            WHEN 10 THEN 3000
        END;

    -- Generate variable cost prices
    SET @CostPrice = @BasePrice +
        ABS(CAST(CHECKSUM(NEWID()) AS BIGINT))
        % @BasePrice;

    -- Apply a 20% to 50% markup
    SET @SellingPrice = ROUND(
        @CostPrice * (
            1.20 +
            (ABS(CAST(CHECKSUM(NEWID()) AS BIGINT))
            % 31) / 100.0
        ), 2
    );

    -- Insert product record
    INSERT INTO Inventory.Products
    (
        ProductName,
        SKU,
        CategoryID,
        SupplierID,
        CostPrice,
        SellingPrice
    )
    VALUES
    (
        @ProductName,
        @SKU,
        @CategoryID,
        @SupplierID,
        @CostPrice,
        @SellingPrice
    );

    -- Increment counter
    SET @Counter = @Counter + 1;

END;

SELECT COUNT(*) AS TotalProducts
FROM Inventory.Products;

SELECT TOP 20 *
FROM Inventory.Products
ORDER BY ProductID;

SELECT
    CategoryID,
    COUNT(*) AS TotalProducts
FROM Inventory.Products
GROUP BY CategoryID
ORDER BY CategoryID;

SELECT
    P.ProductID,
    P.ProductName,
    C.CategoryName,
    P.CostPrice,
    P.SellingPrice
FROM Inventory.Products AS P
INNER JOIN Inventory.Categories AS C
    ON P.CategoryID = C.CategoryID;