using DAL.Helper;
using Model;

namespace DAL;

public class HopDongDAL : IHopDongDAL
{
    private sealed class HopDongRow : HopDongModel
    {
        public int TongSoDong { get; set; }
    }

    private readonly IDatabaseHelper _db;

    public HopDongDAL(IDatabaseHelper db) => _db = db;

    public List<MauHopDongModel> DanhSachMau(string? loaiHopDong) =>
        _db.Query<MauHopDongModel>("usp_MauHopDong_DanhSach", new { LoaiHopDong = loaiHopDong });

    public int Tao(int maTaiKhoan, int maTinDang, int maKhachHang, string noiDung, long? tongGiaTri,
        DateOnly? ngayBatDau, DateOnly? ngayKetThuc) =>
        _db.ExecuteScalar<int>("usp_HopDong_Tao", new
        {
            MaTaiKhoan = maTaiKhoan,
            MaTinDang = maTinDang,
            MaKhachHang = maKhachHang,
            NoiDung = noiDung,
            TongGiaTri = tongGiaTri,
            NgayBatDau = ngayBatDau?.ToDateTime(TimeOnly.MinValue),
            NgayKetThuc = ngayKetThuc?.ToDateTime(TimeOnly.MinValue)
        });

    public void SuaDieuKhoan(int maTaiKhoan, int maHopDong, string noiDung, long? tongGiaTri,
        DateOnly? ngayBatDau, DateOnly? ngayKetThuc) =>
        _db.Execute("usp_HopDong_SuaDieuKhoan", new
        {
            MaTaiKhoan = maTaiKhoan,
            MaHopDong = maHopDong,
            NoiDung = noiDung,
            TongGiaTri = tongGiaTri,
            NgayBatDau = ngayBatDau?.ToDateTime(TimeOnly.MinValue),
            NgayKetThuc = ngayKetThuc?.ToDateTime(TimeOnly.MinValue)
        });

    public void GuiKy(int maTaiKhoan, int maHopDong) =>
        _db.Execute("usp_HopDong_GuiKy", new { MaTaiKhoan = maTaiKhoan, MaHopDong = maHopDong });

    public void Ky(int maTaiKhoan, int maHopDong, int soPhienBan, string duLieuChuKy) =>
        _db.Execute("usp_HopDong_Ky",
            new { MaTaiKhoan = maTaiKhoan, MaHopDong = maHopDong, SoPhienBan = soPhienBan, DuLieuChuKy = duLieuChuKy });

    public void Huy(int maTaiKhoan, int maHopDong, string lyDo) =>
        _db.Execute("usp_HopDong_Huy", new { MaTaiKhoan = maTaiKhoan, MaHopDong = maHopDong, LyDo = lyDo });

    public void ThanhLy(int maTaiKhoan, int maHopDong) =>
        _db.Execute("usp_HopDong_ThanhLy", new { MaTaiKhoan = maTaiKhoan, MaHopDong = maHopDong });

    public void GanPdf(int maHopDong, string duongDanPdf) =>
        _db.Execute("usp_HopDong_GanPdf", new { MaHopDong = maHopDong, DuongDanPdf = duongDanPdf });

    public HopDongChiTietModel? LayChiTiet(int maTaiKhoan, int maHopDong) =>
        _db.QueryFirstOrDefault<HopDongChiTietModel>("usp_HopDong_LayChiTiet", new { MaTaiKhoan = maTaiKhoan, MaHopDong = maHopDong });

    public List<HopDongModel> DanhSach(int maTaiKhoan, HopDongTimKiemModel model, out int tongSo)
    {
        var rows = _db.Query<HopDongRow>("usp_HopDong_DanhSach",
            new { MaTaiKhoan = maTaiKhoan, model.TrangThai, model.TuKhoa, model.Trang, model.SoDong });
        tongSo = rows.FirstOrDefault()?.TongSoDong ?? 0;
        return rows.Cast<HopDongModel>().ToList();
    }

    public List<PhienBanHopDongModel> LichSuPhienBan(int maTaiKhoan, int maHopDong) =>
        _db.Query<PhienBanHopDongModel>("usp_HopDong_LichSuPhienBan", new { MaTaiKhoan = maTaiKhoan, MaHopDong = maHopDong });
}
