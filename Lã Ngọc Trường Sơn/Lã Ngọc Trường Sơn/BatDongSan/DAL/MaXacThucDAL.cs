using DAL.Helper;

namespace DAL;

/// <summary>Mã dùng một lần (OTP). CSDL chỉ lưu bản băm.</summary>
public class MaXacThucDAL : IMaXacThucDAL
{
    private readonly IDatabaseHelper _db;

    public MaXacThucDAL(IDatabaseHelper db) => _db = db;

    public void Tao(int maTaiKhoan, string mucDich, string maBam, int maThamChieu, int hieuLucPhut) =>
        _db.Execute("usp_MaXacThuc_Tao", new
        {
            MaTaiKhoan = maTaiKhoan, MucDich = mucDich, MaBam = maBam, MaThamChieu = maThamChieu, HieuLucPhut = hieuLucPhut
        });

    public void KiemTra(int maTaiKhoan, string mucDich, string maBam, int maThamChieu) =>
        _db.Execute("usp_MaXacThuc_KiemTra",
            new { MaTaiKhoan = maTaiKhoan, MucDich = mucDich, MaBam = maBam, MaThamChieu = maThamChieu });
}
