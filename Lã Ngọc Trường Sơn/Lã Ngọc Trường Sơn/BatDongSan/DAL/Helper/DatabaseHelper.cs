using System.Data;
using Dapper;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;

namespace DAL.Helper;

public sealed class DatabaseHelper : IDatabaseHelper
{
    private readonly string _connectionString;

    public DatabaseHelper(IConfiguration configuration)
    {
        _connectionString = configuration.GetConnectionString("DefaultConnection")
            ?? throw new InvalidOperationException("Chưa cấu hình chuỗi kết nối.");
    }

    private SqlConnection CreateConnection() => new(_connectionString);

    public void Execute(string procedure, object? parameters = null)
    {
        using var connection = CreateConnection();
        connection.Execute(procedure, parameters, commandType: CommandType.StoredProcedure);
    }

    public T? ExecuteScalar<T>(string procedure, object? parameters = null)
    {
        using var connection = CreateConnection();
        return connection.ExecuteScalar<T>(procedure, parameters, commandType: CommandType.StoredProcedure);
    }

    public List<T> Query<T>(string procedure, object? parameters = null)
    {
        using var connection = CreateConnection();
        return connection.Query<T>(procedure, parameters, commandType: CommandType.StoredProcedure).AsList();
    }

    public T? QueryFirstOrDefault<T>(string procedure, object? parameters = null)
    {
        using var connection = CreateConnection();
        return connection.QueryFirstOrDefault<T>(procedure, parameters, commandType: CommandType.StoredProcedure);
    }

    public (TChinh? Chinh, List<TPhu> Phu) QueryChiTiet<TChinh, TPhu>(string procedure, object? parameters = null)
    {
        using var connection = CreateConnection();
        using var grid = connection.QueryMultiple(procedure, parameters, commandType: CommandType.StoredProcedure);
        var chinh = grid.ReadFirstOrDefault<TChinh>();
        var phu = grid.Read<TPhu>().AsList();
        return (chinh, phu);
    }

    public T QueryNhieu<T>(string procedure, object? parameters, Func<SqlMapper.GridReader, T> doc)
    {
        using var connection = CreateConnection();
        using var grid = connection.QueryMultiple(procedure, parameters, commandType: CommandType.StoredProcedure);
        return doc(grid);
    }
}
