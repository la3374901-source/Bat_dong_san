using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Diagnostics.HealthChecks;

namespace API.HealthChecks;

public sealed class SqlServerHealthCheck : IHealthCheck
{
    private readonly IConfiguration _configuration;

    public SqlServerHealthCheck(IConfiguration configuration) => _configuration = configuration;

    public async Task<HealthCheckResult> CheckHealthAsync(
        HealthCheckContext context, CancellationToken cancellationToken = default)
    {
        try
        {
            await using var connection = new SqlConnection(_configuration.GetConnectionString("DefaultConnection"));
            await connection.OpenAsync(cancellationToken);
            return HealthCheckResult.Healthy("Kết nối SQL Server bình thường.");
        }
        catch (Exception exception)
        {
            return HealthCheckResult.Unhealthy("Không kết nối được SQL Server.", exception);
        }
    }
}
