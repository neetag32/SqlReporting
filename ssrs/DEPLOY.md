# SSRS report deployment

1. Open `CustomerSummary.rdl` in Report Builder or a Visual Studio Reporting Services project.
2. Edit the embedded data source connection string for your SQL Server instance.
3. Test the data source connection.
4. Refresh the dataset fields if the stored procedure changes.
5. Set `FromDate` and `ToDate` report parameter defaults as appropriate.
6. Preview the report and verify the date filters.
7. Deploy to your SSRS report server and verify permissions.

The report calls `dbo.usp_CustomerSummary` in `CustomerReportingDb`. The API endpoint returns the same dataset as JSON; the SSRS report is rendered by the SSRS server, not by the API itself.
