USE RETAIL360;
GO

CREATE TABLE Inventory.Categories
(
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(100) NOT NULL UNIQUE,
    Description VARCHAR(255),
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    IsActive BIT NOT NULL DEFAULT 1
);

SELECT * FROM INVENTORY.CATEGORIES;

CREATE TABLE Inventory.Suppliers
(
    SupplierID INT IDENTITY(1,1) PRIMARY KEY,
    SupplierName VARCHAR(100) NOT NULL,
    ContactPerson VARCHAR(100),
    Email VARCHAR(100),
    Phone VARCHAR(15),
    City VARCHAR(50),
    State VARCHAR(50),
    Rating DECIMAL(3,2) CHECK (Rating BETWEEN 0 AND 5),
    LeadTimeDays INT NOT NULL CHECK (LeadTimeDays >= 0),
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    IsActive BIT NOT NULL DEFAULT 1
);

SELECT * FROM INVENTORY.SUPPLIERS;

CREATE TABLE Inventory.Products
(
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductName VARCHAR(150) NOT NULL,
    SKU VARCHAR(50) NOT NULL UNIQUE,
    CategoryID INT NOT NULL,
    SupplierID INT NOT NULL,
    CostPrice DECIMAL(12,2) NOT NULL
        CHECK (CostPrice >= 0),
    SellingPrice DECIMAL(12,2) NOT NULL
        CHECK (SellingPrice >= 0),
    Description VARCHAR(255),
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT FK_Products_Categories
        FOREIGN KEY (CategoryID)
        REFERENCES Inventory.Categories(CategoryID),

    CONSTRAINT FK_Products_Suppliers
        FOREIGN KEY (SupplierID)
        REFERENCES Inventory.Suppliers(SupplierID)
);

SELECT * FROM INVENTORY.PRODUCTS;

CREATE TABLE Operations.Stores
(
    StoreID INT IDENTITY(1,1) PRIMARY KEY,
    StoreCode VARCHAR(20) NOT NULL UNIQUE,
    StoreName VARCHAR(100) NOT NULL,
    Address VARCHAR(255),
    City VARCHAR(50) NOT NULL,
    State VARCHAR(50) NOT NULL,
    PostalCode VARCHAR(10),
    StoreType VARCHAR(30) NOT NULL
        CHECK (StoreType IN
        ('Flagship', 'Supermarket', 'Outlet')),
    OpeningDate DATE NOT NULL,
    MonthlyTarget DECIMAL(12,2) NOT NULL
        CHECK (MonthlyTarget >= 0),
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    IsActive BIT NOT NULL DEFAULT 1
);

SELECT * FROM OPERATIONS.STORES;

CREATE TABLE Operations.Employees
(
    EmployeeID INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeCode VARCHAR(20) NOT NULL UNIQUE,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50),
    Email VARCHAR(100) NOT NULL UNIQUE,
    Phone VARCHAR(15),
    StoreID INT NOT NULL,
    ManagerID INT NULL,
    JobTitle VARCHAR(50) NOT NULL,
    Salary DECIMAL(12,2) NOT NULL
        CHECK (Salary >= 0),
    HireDate DATE NOT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT FK_Employees_Stores
        FOREIGN KEY (StoreID)
        REFERENCES Operations.Stores(StoreID),

    CONSTRAINT FK_Employees_Manager
        FOREIGN KEY (ManagerID)
        REFERENCES Operations.Employees(EmployeeID),

    CONSTRAINT CHK_Employees_Manager
        CHECK (ManagerID <> EmployeeID)
);

SELECT * FROM OPERATIONS.EMPLOYEES;

CREATE TABLE Sales.Orders
(
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    OrderNumber VARCHAR(30) NOT NULL UNIQUE,
    CustomerID INT NOT NULL,
    StoreID INT NOT NULL,
    EmployeeID INT NULL,

    OrderDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    OrderStatus VARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (OrderStatus IN
        ('Pending', 'Completed', 'Cancelled', 'Returned')),

    SalesChannel VARCHAR(20) NOT NULL
        CHECK (SalesChannel IN
        ('In-Store', 'Online', 'Mobile App')),

    Remarks VARCHAR(255),
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_Orders_Customers
        FOREIGN KEY (CustomerID)
        REFERENCES Sales.Customers(CustomerID),

    CONSTRAINT FK_Orders_Stores
        FOREIGN KEY (StoreID)
        REFERENCES Operations.Stores(StoreID),

    CONSTRAINT FK_Orders_Employees
        FOREIGN KEY (EmployeeID)
        REFERENCES Operations.Employees(EmployeeID)
);

SELECT * FROM SALES.ORDERS;

CREATE TABLE Sales.OrderItems
(
    OrderItemID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,

    Quantity INT NOT NULL CHECK (Quantity > 0),

    UnitPrice DECIMAL(12,2) NOT NULL
        CHECK (UnitPrice >= 0),

    UnitCost DECIMAL(12,2) NOT NULL
        CHECK (UnitCost >= 0),

    DiscountPercent DECIMAL(5,2) NOT NULL DEFAULT 0
        CHECK (DiscountPercent BETWEEN 0 AND 100),

    GrossAmount AS
        CAST(Quantity * UnitPrice AS DECIMAL(23,2)),

    DiscountAmount AS
        CAST(Quantity * UnitPrice * DiscountPercent
        / 100 AS DECIMAL(23,2)),

    NetAmount AS
        CAST(
            Quantity * UnitPrice -
            ROUND(Quantity * UnitPrice *
            DiscountPercent / 100, 2)
        AS DECIMAL(23,2)),

    GrossProfit AS
        CAST(
            Quantity * UnitPrice -
            ROUND(Quantity * UnitPrice *
            DiscountPercent / 100, 2) -
            Quantity * UnitCost
        AS DECIMAL(23,2)),

    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_OrderItems_Orders
        FOREIGN KEY (OrderID)
        REFERENCES Sales.Orders(OrderID),

    CONSTRAINT FK_OrderItems_Products
        FOREIGN KEY (ProductID)
        REFERENCES Inventory.Products(ProductID)
);

SELECT * FROM SALES.ORDERITEMS;

