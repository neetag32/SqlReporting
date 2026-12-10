USE CustomerReportingDb;
GO

IF SCHEMA_ID(N'stg') IS NULL EXEC(N'CREATE SCHEMA stg');
GO

IF OBJECT_ID(N'dbo.Customer', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Customer
    (
        CustomerId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Customer PRIMARY KEY,
        CustomerNumber nvarchar(30) NOT NULL,
        FullName nvarchar(150) NOT NULL,
        Email nvarchar(254) NOT NULL,
        Status nvarchar(20) NOT NULL,
        CreatedAt datetime2(0) NOT NULL CONSTRAINT DF_Customer_CreatedAt DEFAULT SYSUTCDATETIME(),
        ModifiedAt datetime2(0) NOT NULL CONSTRAINT DF_Customer_ModifiedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT UQ_Customer_CustomerNumber UNIQUE(CustomerNumber)
    );
    CREATE INDEX IX_Customer_Status_CreatedAt ON dbo.Customer(Status, CreatedAt)
        INCLUDE(CustomerNumber, FullName, Email);
END;
GO

IF OBJECT_ID(N'stg.CustomerImport', N'U') IS NULL
BEGIN
    CREATE TABLE stg.CustomerImport
    (
        CustomerNumber nvarchar(30) NULL,
        FullName nvarchar(150) NULL,
        Email nvarchar(254) NULL,
        Status nvarchar(20) NULL,
        SourceFile nvarchar(260) NULL,
        LoadDts datetime2(0) NOT NULL CONSTRAINT DF_CustomerImport_LoadDts DEFAULT SYSUTCDATETIME()
    );
END;
GO

IF OBJECT_ID(N'stg.CustomerImportError', N'U') IS NULL
BEGIN
    CREATE TABLE stg.CustomerImportError
    (
        ErrorId bigint IDENTITY(1,1) PRIMARY KEY,
        CustomerNumber nvarchar(30) NULL,
        FullName nvarchar(150) NULL,
        Email nvarchar(254) NULL,
        Status nvarchar(20) NULL,
        ErrorReason nvarchar(4000) NOT NULL,
        SourceFile nvarchar(260) NULL,
        LoadDts datetime2(0) NOT NULL CONSTRAINT DF_CustomerImportError_LoadDts DEFAULT SYSUTCDATETIME()
    );
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_SearchCustomers
    @Search nvarchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT CustomerId, CustomerNumber, FullName, Email, Status, CreatedAt
    FROM dbo.Customer
    WHERE @Search IS NULL
       OR CustomerNumber LIKE N'%' + @Search + N'%'
       OR FullName LIKE N'%' + @Search + N'%'
       OR Email LIKE N'%' + @Search + N'%'
    ORDER BY CreatedAt DESC, CustomerId DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_UpsertCustomersFromStage
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRANSACTION;

    UPDATE target
       SET target.FullName = source.FullName,
           target.Email = source.Email,
           target.Status = source.Status,
           target.ModifiedAt = SYSUTCDATETIME()
    FROM dbo.Customer AS target
    INNER JOIN stg.CustomerImport AS source
        ON source.CustomerNumber = target.CustomerNumber
    WHERE source.CustomerNumber IS NOT NULL
      AND source.FullName IS NOT NULL
      AND source.Email IS NOT NULL
      AND source.Status IS NOT NULL;

    INSERT dbo.Customer(CustomerNumber, FullName, Email, Status)
    SELECT source.CustomerNumber, source.FullName, source.Email, source.Status
    FROM stg.CustomerImport AS source
    WHERE source.CustomerNumber IS NOT NULL
      AND source.FullName IS NOT NULL
      AND source.Email IS NOT NULL
      AND source.Status IS NOT NULL
      AND NOT EXISTS
      (
          SELECT 1 FROM dbo.Customer AS target
          WHERE target.CustomerNumber = source.CustomerNumber
      );

    COMMIT TRANSACTION;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CustomerSummary
    @FromDate date,
    @ToDate date
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Status,
           COUNT(*) AS CustomerCount,
           MIN(CreatedAt) AS FirstCreatedAt,
           MAX(CreatedAt) AS LastCreatedAt
    FROM dbo.Customer
    WHERE CreatedAt >= @FromDate
      AND CreatedAt < DATEADD(day, 1, @ToDate)
    GROUP BY Status
    ORDER BY Status;
END;
GO
