# Enterprise Customer Data & Reporting System

A portfolio/demo starter showing how ASP.NET Core 8, SQL Server, SSIS, and SSRS work together.

## Architecture

1. A source CSV contains customer records.
2. An SSIS package imports the CSV, validates required fields, redirects invalid rows, and loads valid rows into SQL Server staging tables.
3. SQL stored procedures promote staged data and provide report datasets.
4. ASP.NET Core Web API exposes customer data and can trigger a deployed SSIS package through `dtexec`.
5. SSRS uses SQL Server datasets/stored procedures to render parameterized reports.

> **Important:** SSIS and SSRS are Microsoft SQL Server components that require their own installation/deployment. The API, SQL scripts, report definition, sample CSV, pipeline example, and SSIS build instructions are included. Build the `.dtsx` package in Visual Studio with the SQL Server Integration Services Projects extension, then deploy it to your SSIS Catalog. Do not represent the package as deployed until you have completed that step.

## Repository layout

- `src/CustomerReporting.Api/` - .NET 8 Web API
- `database/` - schema, sample data, stored procedures, report queries
- `ssis/` - package design, mappings, deployment and execution guide
- `ssrs/` - report definition and deployment instructions
- `samples/` - sample customer CSV
- `azure-pipelines.yml` - sample .NET build pipeline

## Prerequisites

- .NET 8 SDK
- SQL Server 2019 or later (Developer edition is suitable for local learning)
- SQL Server Management Studio (SSMS)
- Visual Studio 2022 with **SQL Server Integration Services Projects** extension for SSIS authoring
- SQL Server Integration Services runtime / SSIS Catalog (`SSISDB`) for package deployment
- Power BI Report Server or SQL Server Reporting Services (SSRS) for report hosting

SSIS/SSRS installation and licensing depend on the SQL Server edition and environment. Check Microsoft's current product documentation for your version.

## 1. Create the database

Run `database/01_create_database.sql`, then `database/02_schema_and_procedures.sql` in SSMS.
Run `database/03_sample_data.sql` if you want sample rows without running SSIS first.

The API expects SQL Server authentication or Windows authentication through the connection string. Set `ConnectionStrings:CustomerDb` using user secrets or environment variables; do not commit passwords.

Example environment variable:

```bash
# Windows PowerShell
$env:ConnectionStrings__CustomerDb="Server=localhost;Database=CustomerReportingDb;Trusted_Connection=True;TrustServerCertificate=True"

# macOS/Linux (adjust server/authentication for your SQL Server)
export ConnectionStrings__CustomerDb="Server=localhost;Database=CustomerReportingDb;User Id=appuser;Password=YOUR_PASSWORD;TrustServerCertificate=True"
```

## 2. Run the API

```bash
cd src/CustomerReporting.Api
dotnet restore
dotnet run
```

Swagger is enabled in Development. Endpoints:

- `GET /api/customers?search=alex` - search customers
- `GET /api/reports/customer-summary?from=2026-01-01&to=2026-12-31` - summary dataset from SQL
- `POST /api/etl/run` - triggers a deployed SSIS package using `SSIS:DtexecPath` and `SSIS:PackagePath`

Configure the SSIS settings before calling `/api/etl/run`. The endpoint returns a clear error if the package path/runtime is not configured.

## 3. Build the SSIS package

Follow `ssis/BUILD_AND_DEPLOY.md`. Create a project named `CustomerDataIntegration` and a package named `LoadCustomers.dtsx`.

Recommended Control Flow:
1. `Execute SQL Task - Prepare Stage`: truncate/reinitialize the staging table for the demo load.
2. `Data Flow Task - Import Customers`: Flat File Source -> Derived Column / Data Conversion -> Conditional Split -> OLE DB Destinations.
3. Valid rows go to `stg.CustomerImport`; invalid rows go to `stg.CustomerImportError`.
4. `Execute SQL Task - Promote Customers`: execute `dbo.usp_UpsertCustomersFromStage`.
5. Add logging and failure precedence constraints.

The column mapping and validation rules are documented in `ssis/BUILD_AND_DEPLOY.md`. Deploy to SSISDB and configure the API package path to the deployed package.

## 4. Deploy SSRS report

Open `ssrs/CustomerSummary.rdl` in Report Builder or an SSRS project. Configure the embedded data source to point to `CustomerReportingDb`, verify the dataset query, and deploy to your report server. The report uses `@FromDate` and `@ToDate` parameters.

## 5. Demo sequence

1. Run the SQL scripts.
2. Import `samples/customers.csv` with the SSIS package.
3. Verify valid and rejected rows in `stg.CustomerImport` and `stg.CustomerImportError`.
4. Call `POST /api/etl/run` after configuring the deployed SSIS package.
5. Call `GET /api/customers`.
6. Run the SSRS Customer Summary report with a date range.

## Security and portfolio notes

- Use synthetic data only. Never upload employer, customer, healthcare, financial, or other confidential data.
- Use secrets/environment variables for connection strings.
- The sample API is a learning scaffold, not a production-hardened service. Add authentication/authorization, input validation, structured logging, monitoring, retry/idempotency controls, and environment-specific deployment approvals before production use.
- Describe only the parts you personally build, test, and understand in interviews.
