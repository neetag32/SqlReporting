# Invoice Register SSRS Report

1. Run `database/04_invoice_report.sql` after the database, schema, and sample data scripts.
2. Open `InvoiceRegister.rdl` in Visual Studio with the Microsoft Reporting Services Projects extension, or upload it to the SSRS web portal.
3. Configure the shared/data source to point to `CustomerReportingDb` on your SQL Server instance. The RDL currently uses Windows Integrated Security and `localhost` as a development placeholder.
4. Preview with a date range and status (`All`, `Paid`, `Pending`, or `Overdue`).
5. Deploy to the SSRS report folder, then test PDF and Excel exports.

The report displays invoice number, customer, invoice date, due date, subtotal, tax, total, and status. It is a starter report: adapt the invoice schema and sample rows to your actual business rules before production use.
