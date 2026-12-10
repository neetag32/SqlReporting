# SSIS package: LoadCustomers.dtsx

This is the build guide for the SSIS package used by the demo. Create the package in Visual Studio 2022 with the **SQL Server Integration Services Projects** extension.

## Package configuration

- SSIS project: `CustomerDataIntegration`
- Package: `LoadCustomers.dtsx`
- Connection managers:
  - `CM_CustomerCsv` - Flat File Connection Manager, points to `samples/customers.csv`
  - `CM_CustomerDb` - OLE DB Connection Manager, points to `CustomerReportingDb`

## Control Flow

1. **Execute SQL Task - Clear Stage**
   - Connection: `CM_CustomerDb`
   - SQL: `TRUNCATE TABLE stg.CustomerImport;`
   - For a repeated demo load, do not truncate the error table unless you intentionally want to clear audit history.

2. **Data Flow Task - Import and Validate**
   - Flat File Source: `CM_CustomerCsv`; first row contains column names.
   - Data Conversion: convert incoming strings to the target Unicode string lengths.
   - Conditional Split:
     - `ValidRow`: `!ISNULL(CustomerNumber) && LEN(TRIM(CustomerNumber)) > 0 && !ISNULL(FullName) && LEN(TRIM(FullName)) > 0 && !ISNULL(Email) && LEN(TRIM(Email)) > 0 && FINDSTRING(Email, "@", 1) > 1`
     - `InvalidRow`: default output.
   - OLE DB Destination for valid rows: `stg.CustomerImport`.
   - OLE DB Destination for invalid rows: `stg.CustomerImportError`. Add a Derived Column named `ErrorReason` with a clear validation message; map source fields, error reason, and source file.
   - Set error output disposition to Redirect Row for conversion and destination errors where appropriate.

3. **Execute SQL Task - Promote Customers**
   - SQL: `EXEC dbo.usp_UpsertCustomersFromStage;`
   - Connect after the Data Flow Task succeeds.

4. **Logging and failure paths**
   - Enable SSIS logging for OnError, OnWarning, OnTaskFailed, and package start/end.
   - Add a failure path to capture package failure details in an operational log table or SSISDB reports.

## Column mapping

| CSV column | SQL destination |
|---|---|
| CustomerNumber | CustomerNumber |
| FullName | FullName |
| Email | Email |
| Status | Status |
| (Derived) source file name | SourceFile |

For rejected rows, populate `ErrorReason` with the validation or conversion reason.

## Deploy

1. Build the SSIS project to produce an `.ispac`.
2. In SSMS, connect to Integration Services Catalogs.
3. Create `SSISDB` if it does not exist.
4. Deploy the `.ispac` to a folder named `CustomerDataIntegration`.
5. Configure the package's connection manager/environment reference for the target database.
6. Execute the package from SSMS and review execution messages in SSISDB reports.
7. Configure API settings:
   - `SSIS:DtexecPath`: full path to `dtexec.exe` on the API host.
   - `SSIS:PackagePath`: SSIS server package path accepted by your installed SSIS runtime, for example `\SSISDB\CustomerDataIntegration\CustomerDataIntegration\LoadCustomers.dtsx`.

The exact `dtexec` syntax and package path options vary by SSIS version and deployment model. Verify the command for your installed version. For a production service, a secured SQL Agent job or controlled SSISDB execution service is generally preferable to exposing package execution directly from an HTTP endpoint.
