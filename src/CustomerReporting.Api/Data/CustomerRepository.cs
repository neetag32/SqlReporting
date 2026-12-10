using System.Data;
using CustomerReporting.Api.Models;
using Microsoft.Data.SqlClient;

namespace CustomerReporting.Api.Data;

public sealed class CustomerRepository(IConfiguration configuration)
{
    private SqlConnection CreateConnection()
    {
        var cs = configuration.GetConnectionString("CustomerDb");
        if (string.IsNullOrWhiteSpace(cs))
            throw new InvalidOperationException("ConnectionStrings:CustomerDb is not configured.");
        return new SqlConnection(cs);
    }

    public async Task<IReadOnlyList<CustomerDto>> SearchAsync(string? search, CancellationToken ct)
    {
        await using var connection = CreateConnection();
        await using var command = new SqlCommand("dbo.usp_SearchCustomers", connection)
        {
            CommandType = CommandType.StoredProcedure
        };
        command.Parameters.Add("@Search", SqlDbType.NVarChar, 100).Value =
            string.IsNullOrWhiteSpace(search) ? DBNull.Value : search.Trim();

        await connection.OpenAsync(ct);
        await using var reader = await command.ExecuteReaderAsync(ct);

        var results = new List<CustomerDto>();
        while (await reader.ReadAsync(ct))
        {
            results.Add(new CustomerDto(
                reader.GetInt32(reader.GetOrdinal("CustomerId")),
                reader.GetString(reader.GetOrdinal("CustomerNumber")),
                reader.GetString(reader.GetOrdinal("FullName")),
                reader.GetString(reader.GetOrdinal("Email")),
                reader.GetString(reader.GetOrdinal("Status")),
                reader.GetDateTime(reader.GetOrdinal("CreatedAt"))));
        }
        return results;
    }
}
