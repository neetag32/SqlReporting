USE CustomerReportingDb;
GO
IF NOT EXISTS (SELECT 1 FROM dbo.Customer)
BEGIN
    INSERT dbo.Customer(CustomerNumber, FullName, Email, Status, CreatedAt)
    VALUES
    (N'C1001', N'Alex Morgan', N'alex.morgan@example.test', N'Active', '2026-01-10'),
    (N'C1002', N'Jordan Lee', N'jordan.lee@example.test', N'Active', '2026-02-14'),
    (N'C1003', N'Taylor Patel', N'taylor.patel@example.test', N'Inactive', '2026-03-20');
END;
GO
