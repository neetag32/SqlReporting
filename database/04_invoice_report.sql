USE CustomerReportingDb;
GO

IF OBJECT_ID('dbo.Invoice', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Invoice
    (
        InvoiceId       INT IDENTITY(1,1) PRIMARY KEY,
        InvoiceNumber   NVARCHAR(30) NOT NULL UNIQUE,
        CustomerId      INT NOT NULL,
        InvoiceDate     DATE NOT NULL,
        DueDate         DATE NOT NULL,
        Subtotal        DECIMAL(18,2) NOT NULL,
        TaxAmount       DECIMAL(18,2) NOT NULL CONSTRAINT DF_Invoice_Tax DEFAULT (0),
        TotalAmount     AS (Subtotal + TaxAmount) PERSISTED,
        Status          NVARCHAR(20) NOT NULL,
        CONSTRAINT FK_Invoice_Customer FOREIGN KEY (CustomerId) REFERENCES dbo.Customer(CustomerId)
    );
END;
GO

IF OBJECT_ID('dbo.usp_InvoiceReport', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_InvoiceReport;
GO
CREATE PROCEDURE dbo.usp_InvoiceReport
    @FromDate DATE,
    @ToDate DATE,
    @Status NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT i.InvoiceNumber, c.CustomerName, i.InvoiceDate, i.DueDate,
           i.Subtotal, i.TaxAmount, i.TotalAmount, i.Status
    FROM dbo.Invoice AS i
    INNER JOIN dbo.Customer AS c ON c.CustomerId = i.CustomerId
    WHERE i.InvoiceDate >= @FromDate
      AND i.InvoiceDate < DATEADD(DAY, 1, @ToDate)
      AND (@Status IS NULL OR i.Status = @Status)
    ORDER BY i.InvoiceDate DESC, i.InvoiceNumber;
END;
GO

-- Sample invoices; assumes the sample customer rows from 03_sample_data.sql exist.
IF NOT EXISTS (SELECT 1 FROM dbo.Invoice WHERE InvoiceNumber = 'INV-2026-1001')
BEGIN
    INSERT dbo.Invoice (InvoiceNumber, CustomerId, InvoiceDate, DueDate, Subtotal, TaxAmount, Status)
    SELECT 'INV-2026-1001', MIN(CustomerId), '2026-11-01', '2026-12-01', 1250.00, 100.00, 'Paid'
    FROM dbo.Customer;
END;
IF NOT EXISTS (SELECT 1 FROM dbo.Invoice WHERE InvoiceNumber = 'INV-2026-1002')
BEGIN
    INSERT dbo.Invoice (InvoiceNumber, CustomerId, InvoiceDate, DueDate, Subtotal, TaxAmount, Status)
    SELECT 'INV-2026-1002', MIN(CustomerId), '2026-11-15', '2026-12-15', 850.00, 68.00, 'Pending'
    FROM dbo.Customer;
END;
GO
