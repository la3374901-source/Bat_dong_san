using DAL.Helper;
using Model;

namespace DAL;

public class HoaDonDAL : IHoaDonDAL
{
    private sealed class HoaDonRow : HoaDonModel
    {
        public int TongSoDong { get; set; }
    }

    private readonly IDatabaseHelper _db;

    public HoaDonDAL(IDatabaseHelper db) => _db = db;

    public int Lap(int maTaiKhoan, HoaDonLapModel model) =>
        _db.ExecuteScalar<int>("usp_HoaDon_Lap", new
        {
            MaTaiKhoan = maTaiKhoan, model.MaHopDong, model.DotThanhToan, model.TienTruocThue, model.TienThue
        });

    public void CapNhat(int maTaiKhoan, int maHoaDon, HoaDonCapNhatModel model) =>
        _db.Execute("usp_HoaDon_CapNhat", new
        {
            MaTaiKhoan = maTaiKhoan, MaHoaDon = maHoaDon, model.DotThanhToan, model.TienTruocThue, model.TienThue
        });

    public void XacNhanThanhToan(int maTaiKhoan, int maHoaDon) =>
        _db.Execute("usp_HoaDon_XacNhanThanhToan", new { MaTaiKhoan = maTaiKhoan, MaHoaDon = maHoaDon });

    public void Huy(int maTaiKhoan, int maHoaDon, string lyDo) =>
        _db.Execute("usp_HoaDon_Huy", new { MaTaiKhoan = maTaiKhoan, MaHoaDon = maHoaDon, LyDo = lyDo });

    public List<HoaDonModel> DanhSach(int maTaiKhoan, HoaDonTimKiemModel model, out int tongSo)
    {
        var rows = _db.Query<HoaDonRow>("usp_HoaDon_DanhSach",
            new { MaTaiKhoan = maTaiKhoan, model.TrangThai, model.MaHopDong, model.TuKhoa, model.Trang, model.SoDong });
        tongSo = rows.FirstOrDefault()?.TongSoDong ?? 0;
        return rows.Cast<HoaDonModel>().ToList();
    }

    public HoaDonChiTietModel? LayChiTiet(int maTaiKhoan, int maHoaDon) =>
        _db.QueryFirstOrDefault<HoaDonChiTietModel>("usp_HoaDon_LayChiTiet", new { MaTaiKhoan = maTaiKhoan, MaHoaDon = maHoaDon });
}
