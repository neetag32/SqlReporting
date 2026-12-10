using Microsoft.Data.SqlClient;

namespace CustomerReporting.Api.Data;

public sealed class SqlConnectionFactory(IConfiguration configuration)
{
    public SqlConnection Create()
    {
        var connectionString = configuration.GetConnectionString("CustomerDb");
        if (string.IsNullOrWhiteSpace(connectionString))
            throw new InvalidOperationException("ConnectionStrings:CustomerDb is not configured.");

        return new SqlConnection(connectionString);
    }
}
