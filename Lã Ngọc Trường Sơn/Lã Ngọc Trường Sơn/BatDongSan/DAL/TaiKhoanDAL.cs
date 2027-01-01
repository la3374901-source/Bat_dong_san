using DAL.Helper;
using Model;

namespace DAL;

public class TaiKhoanDAL : ITaiKhoanDAL
{
    private readonly IDatabaseHelper _db;

    public TaiKhoanDAL(IDatabaseHelper db) => _db = db;

    public TaiKhoanModel? LayTheoEmail(string email) =>
        _db.QueryFirstOrDefault<TaiKhoanModel>("usp_TaiKhoan_LayTheoEmail", new { Email = email });
}
