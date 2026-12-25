USE RETAIL360;
GO

INSERT INTO INVENTORY.CATEGORIES (CATEGORYNAME, DESCRIPTION)
VALUES ('ELECTRONICS', 'Electronic devices and accessories'),
('FASHION', 'Clothing and fashion accessories'),
('BEAUTY AND PERSONAL CARE', 'Skincare and cosmetic products'),
('Groceries', 'Food and household essentials'),
('Home and Kitchen', 'Kitchen appliances and household products'),
('Health and Wellness', 'Health and wellness products'),
('Sports and Fitness', 'Sports equipment and fitness accessories'),
('Books and Stationery', 'Books and office supplies'),
('Toys and Gaming', 'Toys and gaming accessories'),
('Furniture', 'Home and office furniture');

SELECT * FROM Inventory.Categories;

SELECT * FROM INVENTORY.CATEGORIES ORDER BY CATEGORYID ASC;

SELECT COUNT(*) AS TOTALCATEGORIES FROM INVENTORY.CATEGORIES;

SELECT CATEGORYNAME, DESCRIPTION FROM INVENTORY.CATEGORIES;

SELECT * FROM INVENTORY.CATEGORIES WHERE ISACTIVE = 1;

SELECT CATEGORYNAME FROM INVENTORY.CATEGORIES 
ORDER BY CATEGORYNAME ASC;

SELECT IsActive, COUNT(*) AS TotalCategories
FROM Inventory.Categories
GROUP BY IsActive;


USE RETAIL360;
GO

INSERT INTO Inventory.Suppliers
    (SupplierName, City, State, Rating, LeadTimeDays)
VALUES
    ('Nova Electronics', 'Chennai', 'Tamil Nadu', 4.80, 5),
    ('Urban Fashion Traders', 'Mumbai', 'Maharashtra', 4.20, 7),
    ('PureGlow Distributors', 'Bengaluru', 'Karnataka', 4.60, 4),
    ('FreshHarvest Foods', 'Coimbatore', 'Tamil Nadu', 4.10, 3),
    ('Prime Home Solutions', 'Hyderabad', 'Telangana', 4.50, 8),
    ('VitalLife Supplies', 'Pune', 'Maharashtra', 3.90, 6),
    ('ActiveEdge Sports', 'Delhi', 'Delhi', 4.30, 10),
    ('Scholar Stationery', 'Kolkata', 'West Bengal', 3.80, 9),
    ('PixelPlay Distributors', 'Bengaluru', 'Karnataka', 4.70, 5),
    ('ComfortSpace Furniture', 'Ahmedabad', 'Gujarat', 4.00, 12);

SELECT * FROM Inventory.Suppliers;

SELECT COUNT(*) AS TotalSuppliers
FROM Inventory.Suppliers;

SELECT AVG(Rating) AS AverageRating
FROM Inventory.Suppliers;

SELECT MAX(Rating) AS HighestRating
FROM Inventory.Suppliers;

SELECT MIN(LeadTimeDays) AS ShortestLeadTime
FROM Inventory.Suppliers;

SELECT SupplierName, Rating
FROM Inventory.Suppliers
WHERE Rating >= 4.50;

SELECT SupplierName, City, Rating
FROM Inventory.Suppliers
ORDER BY Rating DESC;

SELECT
    COUNT(*) AS TotalSuppliers,
    AVG(Rating) AS AverageRating,
    MAX(Rating) AS HighestRating,
    MIN(Rating) AS LowestRating,
    AVG(CAST(LeadTimeDays AS DECIMAL(10,2)))
        AS AverageLeadTime,
    MIN(LeadTimeDays) AS ShortestLeadTime,
    MAX(LeadTimeDays) AS LongestLeadTime
FROM Inventory.Suppliers;

INSERT INTO Inventory.Suppliers
    (SupplierName, City, State, Rating, LeadTimeDays)
VALUES
    ('TechBridge Solutions', 'Chennai', 'Tamil Nadu', 4.60, 4),
    ('StyleCraft Apparel', 'Surat', 'Gujarat', 4.10, 8),
    ('NatureBloom Cosmetics', 'Mumbai', 'Maharashtra', 4.80, 5),
    ('GreenBasket Foods', 'Kochi', 'Kerala', 3.70, 3),
    ('SmartKitchen Enterprises', 'Pune', 'Maharashtra', 4.30, 7),
    ('WellCare Distributors', 'Hyderabad', 'Telangana', 4.20, 6),
    ('PowerFit Equipment', 'Delhi', 'Delhi', 3.50, 12),
    ('EduPoint Supplies', 'Kolkata', 'West Bengal', 4.00, 9),
    ('GameZone Wholesale', 'Bengaluru', 'Karnataka', 4.90, 4),
    ('WoodCraft Interiors', 'Jaipur', 'Rajasthan', 3.60, 15),
    ('DigitalHub Traders', 'Noida', 'Uttar Pradesh', 4.40, 6),
    ('TrendLine Textiles', 'Tiruppur', 'Tamil Nadu', 4.50, 5),
    ('SkinEssence Supplies', 'Chennai', 'Tamil Nadu', 4.70, 3),
    ('DailyFresh Distributors', 'Madurai', 'Tamil Nadu', 3.80, 2),
    ('HomeEase Products', 'Ahmedabad', 'Gujarat', 4.10, 8),
    ('NutriCore Wellness', 'Pune', 'Maharashtra', 4.60, 7),
    ('Champion Sports', 'Meerut', 'Uttar Pradesh', 3.20, 14),
    ('PaperTrail Stationery', 'Coimbatore', 'Tamil Nadu', 4.30, 5),
    ('PlaySphere Technologies', 'Hyderabad', 'Telangana', 4.80, 6),
    ('RoyalLiving Furniture', 'Jodhpur', 'Rajasthan', 3.40, 18);

SELECT DISTINCT City
FROM Inventory.Suppliers;

SELECT *
FROM Inventory.Suppliers
WHERE Rating BETWEEN 4.00 AND 4.50;

SELECT TOP 5 SupplierName, Rating
FROM Inventory.Suppliers
ORDER BY Rating DESC, SupplierID ASC;

SELECT State, COUNT(*) AS TotalSuppliers
FROM Inventory.Suppliers
GROUP BY State
HAVING COUNT(*) >= 3;

SELECT COUNT(*) AS TotalSuppliers
FROM Inventory.Suppliers;

SELECT DISTINCT STATE
FROM INVENTORY.SUPPLIERS;

SELECT * FROM INVENTORY.SUPPLIERS 
WHERE RATING BETWEEN 3 AND 4;

SELECT TOP 5
    SupplierName,
    City,
    LeadTimeDays
FROM Inventory.Suppliers
ORDER BY LeadTimeDays ASC, SupplierID ASC;

SELECT
    State,
    COUNT(*) AS TotalSuppliers
FROM Inventory.Suppliers
GROUP BY State
ORDER BY TotalSuppliers DESC, State ASC;

SELECT
    State,
    COUNT(*) AS TotalSuppliers
FROM Inventory.Suppliers
GROUP BY State
HAVING COUNT(*) >= 3
ORDER BY TotalSuppliers DESC, State ASC;

SELECT
    State,
    COUNT(*) AS TotalSuppliers,
    CAST(AVG(Rating) AS DECIMAL(5,2))
        AS AverageRating
FROM Inventory.Suppliers
GROUP BY State
ORDER BY AverageRating DESC, State ASC;

SELECT
    SupplierName,
    City,
    State,
    Rating,
    LeadTimeDays
FROM Inventory.Suppliers
WHERE LeadTimeDays > 10
ORDER BY LeadTimeDays DESC;

SELECT
    COUNT(*) AS TotalSuppliers,
    COUNT(DISTINCT State) AS TotalStates,
    COUNT(DISTINCT City) AS TotalCities,
    CAST(AVG(Rating) AS DECIMAL(5,2))
        AS AverageRating,
    MAX(Rating) AS HighestRating,
    MIN(Rating) AS LowestRating,
    MIN(LeadTimeDays) AS FastestDelivery,
    MAX(LeadTimeDays) AS SlowestDelivery
FROM Inventory.Suppliers;
