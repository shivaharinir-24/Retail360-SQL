USE RETAIL360;
GO

SELECT
    StoreID,
    StoreCode,
    StoreName,
    OpeningDate
FROM Operations.Stores
ORDER BY StoreID;

SELECT COUNT(*) AS TotalEmployees
FROM Operations.Employees;

EXEC sp_help 'Operations.Employees';

USE RETAIL360;
GO

DECLARE @StoreID INT;
DECLARE @ManagerID INT;
DECLARE @OpeningDate DATE;
DECLARE @EmployeeCode VARCHAR(20);
DECLARE @FirstName VARCHAR(50);
DECLARE @LastName VARCHAR(50);
DECLARE @Email VARCHAR(100);
DECLARE @Salary DECIMAL(12,2);

-- Start with the first available store
SELECT @StoreID = MIN(StoreID)
FROM Operations.Stores;

WHILE @StoreID IS NOT NULL
BEGIN

    -- Retrieve store opening date
    SELECT @OpeningDate = OpeningDate
    FROM Operations.Stores
    WHERE StoreID = @StoreID;

    -- Generate unique employee code
    SET @EmployeeCode = CONCAT(
        'MGR-',
        RIGHT('000' + CAST(@StoreID AS VARCHAR(10)), 3)
    );

    -- Generate synthetic employee names
    SET @FirstName =
        CASE (@StoreID - 1) % 5
            WHEN 0 THEN 'Arjun'
            WHEN 1 THEN 'Priya'
            WHEN 2 THEN 'Karthik'
            WHEN 3 THEN 'Meera'
            WHEN 4 THEN 'Rahul'
        END;

    SET @LastName =
        CASE (@StoreID - 1) % 3
            WHEN 0 THEN 'Sharma'
            WHEN 1 THEN 'Kumar'
            WHEN 2 THEN 'Rajan'
        END;

    -- Generate unique synthetic email
    SET @Email = CONCAT(
        LOWER(@FirstName), '.',
        LOWER(@LastName), '.',
        @StoreID, '@retail360.example'
    );

    -- Generate salary between 55000 and 75000
    SET @Salary = 55000 +
        ABS(CAST(CHECKSUM(NEWID()) AS BIGINT))
        % 20001;

    -- Insert store manager
    INSERT INTO Operations.Employees
    (
        EmployeeCode,
        FirstName,
        LastName,
        Email,
        StoreID,
        ManagerID,
        JobTitle,
        Salary,
        HireDate
    )
    VALUES
    (
        @EmployeeCode,
        @FirstName,
        @LastName,
        @Email,
        @StoreID,
        NULL,
        'Store Manager',
        @Salary,
        DATEADD(DAY, -30, @OpeningDate)
    );

    -- Retrieve generated employee ID
    SET @ManagerID = CAST(SCOPE_IDENTITY() AS INT);

    PRINT CONCAT(
        'Manager created: ', @ManagerID,
        ' | Store: ', @StoreID
    );

    -- Move to the next available store
    SELECT @StoreID = MIN(StoreID)
    FROM Operations.Stores
    WHERE StoreID > @StoreID;

END;

SELECT COUNT(*) AS TotalManagers
FROM Operations.Employees
WHERE JobTitle = 'Store Manager';

SELECT
    E.EmployeeID,
    E.EmployeeCode,
    E.FirstName,
    E.LastName,
    S.StoreName,
    E.JobTitle,
    E.Salary,
    E.HireDate,
    E.ManagerID
FROM Operations.Employees AS E
INNER JOIN Operations.Stores AS S
    ON E.StoreID = S.StoreID
ORDER BY E.EmployeeID;

SELECT
    StoreID,
    COUNT(*) AS TotalManagers
FROM Operations.Employees
WHERE JobTitle = 'Store Manager'
GROUP BY StoreID;

INSERT INTO Operations.Employees
(
    EmployeeCode,
    FirstName,
    LastName,
    Email,
    StoreID,
    ManagerID,
    JobTitle,
    Salary,
    HireDate
)
SELECT
    CONCAT('AMG-', RIGHT('000' +
        CAST(S.StoreID AS VARCHAR(10)), 3)),

    CASE (S.StoreID - 1) % 5
        WHEN 0 THEN 'Divya'
        WHEN 1 THEN 'Vikram'
        WHEN 2 THEN 'Ananya'
        WHEN 3 THEN 'Sanjay'
        WHEN 4 THEN 'Sneha'
    END,

    CASE (S.StoreID - 1) % 3
        WHEN 0 THEN 'Rao'
        WHEN 1 THEN 'Krishnan'
        WHEN 2 THEN 'Patel'
    END,

    CONCAT('assistant.manager.',
        S.StoreID, '@retail360.example'),

    S.StoreID,

    M.EmployeeID,

    'Assistant Manager',

    35000 +
        ABS(CAST(CHECKSUM(NEWID()) AS BIGINT))
        % 10001,

    DATEADD(DAY, -15, S.OpeningDate)

FROM Operations.Stores AS S

INNER JOIN Operations.Employees AS M
    ON S.StoreID = M.StoreID

WHERE M.JobTitle = 'Store Manager';

SELECT COUNT(*) AS TotalAssistantManagers
FROM Operations.Employees
WHERE JobTitle = 'Assistant Manager';

SELECT
    JobTitle,
    COUNT(*) AS TotalEmployees
FROM Operations.Employees
GROUP BY JobTitle;

SELECT
    EmployeeID,
    EmployeeCode,
    FirstName,
    StoreID,
    ManagerID,
    JobTitle,
    Salary
FROM Operations.Employees
WHERE JobTitle = 'Assistant Manager'
ORDER BY StoreID;

USE RETAIL360;
GO

DECLARE @StoreID INT;
DECLARE @ManagerID INT;
DECLARE @OpeningDate DATE;
DECLARE @Counter INT;

DECLARE @EmployeeCode VARCHAR(20);
DECLARE @FirstName VARCHAR(50);
DECLARE @LastName VARCHAR(50);
DECLARE @Email VARCHAR(100);
DECLARE @JobTitle VARCHAR(50);
DECLARE @Salary DECIMAL(12,2);
DECLARE @MinSalary INT;
DECLARE @MaxSalary INT;

-- Retrieve first store
SELECT @StoreID = MIN(StoreID)
FROM Operations.Stores;

-- Outer loop: Stores
WHILE @StoreID IS NOT NULL
BEGIN

    SELECT @OpeningDate = OpeningDate
    FROM Operations.Stores
    WHERE StoreID = @StoreID;

    -- Retrieve assistant manager
    SET @ManagerID = NULL;

    SELECT @ManagerID = EmployeeID
    FROM Operations.Employees
    WHERE StoreID = @StoreID
      AND JobTitle = 'Assistant Manager';

    IF @ManagerID IS NULL
        THROW 50001, 'Assistant manager not found.', 1;

    SET @Counter = 1;

    -- Inner loop: Employees
    WHILE @Counter <= 8
    BEGIN

        -- Assign job title
        SET @JobTitle =
            CASE
                WHEN @Counter <= 4
                    THEN 'Sales Executive'
                WHEN @Counter <= 6
                    THEN 'Cashier'
                WHEN @Counter = 7
                    THEN 'Inventory Executive'
                ELSE 'Customer Service Executive'
            END;

        -- Assign minimum salary
        SET @MinSalary =
            CASE
                WHEN @Counter <= 4 THEN 20000
                WHEN @Counter <= 6 THEN 18000
                WHEN @Counter = 7 THEN 22000
                ELSE 20000
            END;

        -- Assign maximum salary
        SET @MaxSalary =
            CASE
                WHEN @Counter <= 4 THEN 30000
                WHEN @Counter <= 6 THEN 25000
                WHEN @Counter = 7 THEN 30000
                ELSE 28000
            END;

        -- Generate random salary
        SET @Salary = @MinSalary +
            ABS(CAST(CHECKSUM(NEWID()) AS BIGINT))
            % (@MaxSalary - @MinSalary + 1);

        -- Generate employee code
        SET @EmployeeCode = CONCAT(
            'EMP-', @StoreID, '-', @Counter
        );

        -- Generate synthetic first name
        SET @FirstName =
            CASE @Counter
                WHEN 1 THEN 'Aarav'
                WHEN 2 THEN 'Ishita'
                WHEN 3 THEN 'Rohan'
                WHEN 4 THEN 'Kavya'
                WHEN 5 THEN 'Aditya'
                WHEN 6 THEN 'Nisha'
                WHEN 7 THEN 'Vijay'
                WHEN 8 THEN 'Anjali'
            END;

        -- Generate synthetic last name
        SET @LastName =
            CASE (@StoreID + @Counter) % 5
                WHEN 0 THEN 'Kumar'
                WHEN 1 THEN 'Sharma'
                WHEN 2 THEN 'Rao'
                WHEN 3 THEN 'Patel'
                WHEN 4 THEN 'Rajan'
            END;

        -- Generate unique email
        SET @Email = CONCAT(
            'employee.', @StoreID, '.',
            @Counter, '@retail360.example'
        );

        -- Insert employee
        INSERT INTO Operations.Employees
        (
            EmployeeCode,
            FirstName,
            LastName,
            Email,
            StoreID,
            ManagerID,
            JobTitle,
            Salary,
            HireDate
        )
        VALUES
        (
            @EmployeeCode,
            @FirstName,
            @LastName,
            @Email,
            @StoreID,
            @ManagerID,
            @JobTitle,
            @Salary,
            @OpeningDate
        );

        SET @Counter = @Counter + 1;

    END;

    -- Move to next store
    SELECT @StoreID = MIN(StoreID)
    FROM Operations.Stores
    WHERE StoreID > @StoreID;

END;

SELECT COUNT(*) AS TotalEmployees
FROM Operations.Employees;

SELECT
    JobTitle,
    COUNT(*) AS TotalEmployees
FROM Operations.Employees
GROUP BY JobTitle
ORDER BY TotalEmployees DESC;

SELECT
    S.StoreName,
    COUNT(E.EmployeeID) AS TotalEmployees
FROM Operations.Stores AS S
LEFT JOIN Operations.Employees AS E
    ON S.StoreID = E.StoreID
GROUP BY S.StoreID, S.StoreName
ORDER BY S.StoreID;

SELECT
    E.EmployeeID,
    E.EmployeeCode,

    CONCAT(E.FirstName, ' ', E.LastName)
        AS EmployeeName,

    E.JobTitle AS EmployeeDesignation,

    E.ManagerID,

    CASE
        WHEN M.EmployeeID IS NULL
            THEN 'No Reporting Manager'
        ELSE CONCAT(M.FirstName, ' ', M.LastName)
    END AS ManagerName,

    M.JobTitle AS ManagerDesignation

FROM Operations.Employees AS E

LEFT JOIN Operations.Employees AS M
    ON E.ManagerID = M.EmployeeID

ORDER BY E.StoreID, E.EmployeeID;

SELECT
    E.EmployeeID,
    E.EmployeeCode,

    CONCAT(E.FirstName, ' ', E.LastName)
        AS EmployeeName,

    E.JobTitle,

    COALESCE(
        M.FirstName + ' ' + M.LastName,
        'No Reporting Manager'
    ) AS ManagerName,

    COALESCE(M.JobTitle, 'Not Applicable')
        AS ManagerDesignation,

    S.StoreName,
    S.StoreType,
    S.City,
    S.State,
    E.Salary AS MonthlySalary,
    E.HireDate

FROM Operations.Employees AS E

LEFT JOIN Operations.Employees AS M
    ON E.ManagerID = M.EmployeeID

INNER JOIN Operations.Stores AS S
    ON E.StoreID = S.StoreID

ORDER BY S.StoreID, E.EmployeeID;

SELECT
    M.EmployeeID AS ManagerID,

    CONCAT(M.FirstName, ' ', M.LastName)
        AS ManagerName,

    M.JobTitle AS ManagerDesignation,

    S.StoreName,
    S.City,

    COUNT(E.EmployeeID) AS DirectReports

FROM Operations.Employees AS M

LEFT JOIN Operations.Employees AS E
    ON M.EmployeeID = E.ManagerID

INNER JOIN Operations.Stores AS S
    ON M.StoreID = S.StoreID

GROUP BY
    M.EmployeeID,
    M.FirstName,
    M.LastName,
    M.JobTitle,
    S.StoreName,
    S.City

HAVING COUNT(E.EmployeeID) > 0

ORDER BY DirectReports DESC, M.EmployeeID;