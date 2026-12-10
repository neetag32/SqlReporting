# Order Detail Report (SSRS)

## Business purpose
This is a sales-order operational report, not an invoice register. It shows one row per order line and includes the order lifecycle state, fulfillment state, customer, product/SKU, quantity, and extended line amount.

## Dataset
- Stored procedure: `dbo.usp_OrderDetailReport`
- SQL script: `database/05_order_report.sql`
- Report: `ssrs/OrderDetail.rdl`

## Filters
- From date / To date (required)
- Order status: All, Draft, Submitted, Approved, Cancelled, Closed

The stored procedure also supports optional fulfillment and payment status filters. The starter RDL leaves those two optional filters unbound so the report opens with all fulfillment/payment states.

## Deploy
1. Run database scripts `01` through `05` in order in SSMS.
2. Open `OrderDetail.rdl` in Report Builder or an SSRS project.
3. Update the embedded data source connection string and authentication for your SQL Server.
4. Verify the dataset uses `dbo.usp_OrderDetailReport` and parameters `FromDate`, `ToDate`, and `OrderStatus`.
5. Preview with a date range that includes the synthetic sample order, then deploy to your SSRS report server.

## Operational notes
- A single order can have multiple detail rows. This is intentional: each SKU/product line is independently visible.
- Header-level values such as order status and customer repeat on each line. If you add header-level totals to the tablix, group by `OrderNumber` to avoid visually summing repeated order totals.
- The SQL script creates sample synthetic sales data and is safe to rerun for the included sample order.
