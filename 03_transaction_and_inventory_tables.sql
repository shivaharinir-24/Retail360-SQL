USE RETAIL360;
GO

CREATE TABLE Finance.Payments
(
    PaymentID INT IDENTITY(1,1) PRIMARY KEY,

    PaymentReference VARCHAR(50) NOT NULL UNIQUE,

    OrderID INT NOT NULL,

    PaymentDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    Amount DECIMAL(12,2) NOT NULL
        CHECK (Amount > 0),

    PaymentMethod VARCHAR(30) NOT NULL
        CHECK (PaymentMethod IN
        ('Cash', 'Credit Card', 'Debit Card',
         'UPI', 'Net Banking', 'Wallet')),

    PaymentStatus VARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (PaymentStatus IN
        ('Pending', 'Successful', 'Failed')),

    FailureReason VARCHAR(255),

    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_Payments_Orders
        FOREIGN KEY (OrderID)
        REFERENCES Sales.Orders(OrderID),

    CONSTRAINT CHK_Payments_FailureReason
        CHECK (
            (PaymentStatus = 'Failed'
             AND FailureReason IS NOT NULL)
            OR
            (PaymentStatus <> 'Failed'
             AND FailureReason IS NULL)
        )
);

SELECT * FROM FINANCE.PAYMENTS;

CREATE TABLE Inventory.Stock
(
    StockID INT IDENTITY(1,1) PRIMARY KEY,

    ProductID INT NOT NULL,
    StoreID INT NOT NULL,

    QuantityOnHand INT NOT NULL DEFAULT 0
        CHECK (QuantityOnHand >= 0),

    ReservedQuantity INT NOT NULL DEFAULT 0
        CHECK (ReservedQuantity >= 0),

    AvailableQuantity AS
        (QuantityOnHand - ReservedQuantity),

    ReorderLevel INT NOT NULL DEFAULT 10
        CHECK (ReorderLevel >= 0),

    ReorderQuantity INT NOT NULL DEFAULT 50
        CHECK (ReorderQuantity > 0),

    StockStatus AS
        CASE
            WHEN QuantityOnHand - ReservedQuantity = 0
                THEN 'Out of Stock'
            WHEN QuantityOnHand - ReservedQuantity
                 <= ReorderLevel
                THEN 'Low Stock'
            ELSE 'In Stock'
        END,

    LastUpdated DATETIME2 NOT NULL
        DEFAULT SYSDATETIME(),

    CONSTRAINT FK_Stock_Products
        FOREIGN KEY (ProductID)
        REFERENCES Inventory.Products(ProductID),

    CONSTRAINT FK_Stock_Stores
        FOREIGN KEY (StoreID)
        REFERENCES Operations.Stores(StoreID),

    CONSTRAINT UQ_Stock_Product_Store
        UNIQUE (ProductID, StoreID),

    CONSTRAINT CHK_Stock_ReservedQuantity
        CHECK (ReservedQuantity <= QuantityOnHand)
);

SELECT * FROM Inventory.Stock;

CREATE TABLE Sales.Returns
(
    ReturnID INT IDENTITY(1,1) PRIMARY KEY,

    ReturnReference VARCHAR(30) NOT NULL UNIQUE,

    OrderItemID INT NOT NULL,

    ReturnDate DATETIME2 NOT NULL
        DEFAULT SYSDATETIME(),

    ReturnQuantity INT NOT NULL
        CHECK (ReturnQuantity > 0),

    ReturnReason VARCHAR(50) NOT NULL
        CHECK (ReturnReason IN
        ('Defective Product', 'Wrong Product',
         'Damaged Product', 'Size Issue',
         'Changed Mind', 'Other')),

    ProductCondition VARCHAR(30) NOT NULL
        CHECK (ProductCondition IN
        ('Unopened', 'Opened', 'Damaged', 'Defective')),

    RefundAmount DECIMAL(23,2) NOT NULL DEFAULT 0
        CHECK (RefundAmount >= 0),

    ReturnStatus VARCHAR(20) NOT NULL DEFAULT 'Requested'
        CHECK (ReturnStatus IN
        ('Requested', 'Approved', 'Rejected', 'Completed')),

    RefundStatus VARCHAR(20) NOT NULL DEFAULT 'Not Initiated'
        CHECK (RefundStatus IN
        ('Not Initiated', 'Pending', 'Refunded', 'Failed')),

    Remarks VARCHAR(255),

    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT FK_Returns_OrderItems
        FOREIGN KEY (OrderItemID)
        REFERENCES Sales.OrderItems(OrderItemID),

    CONSTRAINT CHK_Returns_RefundStatus
        CHECK (
            RefundStatus = 'Not Initiated'
            OR ReturnStatus IN ('Approved', 'Completed')
        )
);

SELECT * FROM Sales.Returns;

SELECT
    s.name AS SchemaName,
    t.name AS TableName
FROM sys.tables AS t
INNER JOIN sys.schemas AS s
    ON t.schema_id = s.schema_id
ORDER BY s.name, t.name;

SELECT
    s.name AS SchemaName,
    COUNT(t.object_id) AS TotalTables
FROM sys.tables AS t
INNER JOIN sys.schemas AS s
    ON t.schema_id = s.schema_id
GROUP BY s.name
ORDER BY TotalTables DESC, s.name;

SELECT
    SCHEMA_NAME(t.schema_id) AS SchemaName,
    t.name AS TableName,
    k.name AS PrimaryKeyName
FROM sys.key_constraints AS k
INNER JOIN sys.tables AS t
    ON k.parent_object_id = t.object_id
WHERE k.type = 'PK'
ORDER BY SchemaName, TableName;

SELECT
    fk.name AS ForeignKeyName,

    OBJECT_SCHEMA_NAME(fk.parent_object_id)
        AS ChildSchema,

    OBJECT_NAME(fk.parent_object_id)
        AS ChildTable,

    OBJECT_SCHEMA_NAME(fk.referenced_object_id)
        AS ParentSchema,

    OBJECT_NAME(fk.referenced_object_id)
        AS ParentTable

FROM sys.foreign_keys AS fk
ORDER BY ChildSchema, ChildTable, ForeignKeyName;

SELECT
    OBJECT_SCHEMA_NAME(object_id) AS SchemaName,
    OBJECT_NAME(object_id) AS TableName,
    name AS ColumnName,
    definition AS Calculation
FROM sys.computed_columns
ORDER BY SchemaName, TableName, ColumnName;

SELECT
    OBJECT_SCHEMA_NAME(parent_object_id)
        AS SchemaName,
    OBJECT_NAME(parent_object_id)
        AS TableName,
    name AS ConstraintName,
    definition AS BusinessRule,
    is_disabled,
    is_not_trusted
FROM sys.check_constraints
ORDER BY SchemaName, TableName;

