using System.Data;
using CustomerReporting.Api.Models;
using Microsoft.Data.SqlClient;

namespace CustomerReporting.Api.Data;

public sealed class ReportRepository(IConfiguration configuration)
{
    public async Task<IReadOnlyList<CustomerSummaryDto>> GetCustomerSummaryAsync(
        DateTime from, DateTime to, CancellationToken ct)
    {
        var cs = configuration.GetConnectionString("CustomerDb");
        if (string.IsNullOrWhiteSpace(cs))
            throw new InvalidOperationException("ConnectionStrings:CustomerDb is not configured.");

        await using var connection = new SqlConnection(cs);
        await using var command = new SqlCommand("dbo.usp_CustomerSummary", connection)
        {
            CommandType = CommandType.StoredProcedure
        };
        command.Parameters.Add("@FromDate", SqlDbType.Date).Value = from.Date;
        command.Parameters.Add("@ToDate", SqlDbType.Date).Value = to.Date;

        await connection.OpenAsync(ct);
        await using var reader = await command.ExecuteReaderAsync(ct);

        var rows = new List<CustomerSummaryDto>();
        while (await reader.ReadAsync(ct))
        {
            rows.Add(new CustomerSummaryDto(
                reader.GetString(reader.GetOrdinal("Status")),
                reader.GetInt32(reader.GetOrdinal("CustomerCount")),
                reader.GetDateTime(reader.GetOrdinal("FirstCreatedAt")),
                reader.GetDateTime(reader.GetOrdinal("LastCreatedAt"))));
        }
        return rows;
    }
}
