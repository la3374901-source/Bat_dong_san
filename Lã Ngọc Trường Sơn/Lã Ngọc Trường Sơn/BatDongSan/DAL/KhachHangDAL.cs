using DAL.Helper;
using Model;

namespace DAL;

public class KhachHangDAL : IKhachHangDAL
{
    private readonly IDatabaseHelper _db;

    public KhachHangDAL(IDatabaseHelper db) => _db = db;

    public KhachHangTraCuuModel? TimTheoEmail(int maTaiKhoan, string email) =>
        _db.QueryFirstOrDefault<KhachHangTraCuuModel>("usp_KhachHang_TimTheoEmail", new { MaTaiKhoan = maTaiKhoan, Email = email });
}
