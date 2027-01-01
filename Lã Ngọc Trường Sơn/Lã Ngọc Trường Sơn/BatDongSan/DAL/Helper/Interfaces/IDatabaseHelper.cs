using Dapper;

namespace DAL.Helper;

/// <summary>Mọi lệnh đều gọi stored procedure.</summary>
public interface IDatabaseHelper
{
    void Execute(string procedure, object? parameters = null);
    T? ExecuteScalar<T>(string procedure, object? parameters = null);
    List<T> Query<T>(string procedure, object? parameters = null);
    T? QueryFirstOrDefault<T>(string procedure, object? parameters = null);

    /// <summary>Thủ tục trả 2 bảng: 1 dòng thông tin chính và danh sách đi kèm.</summary>
    (TChinh? Chinh, List<TPhu> Phu) QueryChiTiet<TChinh, TPhu>(string procedure, object? parameters = null);

    /// <summary>Thủ tục trả nhiều bảng: đọc lần lượt trong hàm <paramref name="doc"/>.</summary>
    T QueryNhieu<T>(string procedure, object? parameters, Func<SqlMapper.GridReader, T> doc);
}
