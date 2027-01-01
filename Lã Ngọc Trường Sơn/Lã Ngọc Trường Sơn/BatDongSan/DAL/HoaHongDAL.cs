using DAL.Helper;
using Model;

namespace DAL;

public class HoaHongDAL : IHoaHongDAL
{
    private sealed class HoaHongRow : HoaHongModel
    {
        public int TongSoDong { get; set; }
        public long TongHoaHong { get; set; }
    }

    private readonly IDatabaseHelper _db;

    public HoaHongDAL(IDatabaseHelper db) => _db = db;

    public List<HoaHongModel> DanhSach(int maTaiKhoan, HoaHongTimKiemModel model, out int tongSo, out long tongHoaHong)
    {
        var rows = _db.Query<HoaHongRow>("usp_HoaHong_DanhSach", new
        {
            MaTaiKhoan = maTaiKhoan,
            model.MaMoiGioi,
            model.TrangThai,
            TuNgay = model.TuNgay?.ToDateTime(TimeOnly.MinValue),
            DenNgay = model.DenNgay?.ToDateTime(TimeOnly.MinValue),
            model.Trang,
            model.SoDong
        });
        tongSo = rows.FirstOrDefault()?.TongSoDong ?? 0;
        tongHoaHong = rows.FirstOrDefault()?.TongHoaHong ?? 0;
        return rows.Cast<HoaHongModel>().ToList();
    }

    public void XacNhanChiTra(int maTaiKhoan, int maHoaHong) =>
        _db.Execute("usp_HoaHong_XacNhanChiTra", new { MaTaiKhoan = maTaiKhoan, MaHoaHong = maHoaHong });

    public DoanhThuCaNhanModel DoanhThuCaNhan(int maTaiKhoan, KhoangNgayModel model) =>
        _db.QueryFirstOrDefault<DoanhThuCaNhanModel>("usp_MoiGioi_DoanhThuCaNhan", new
        {
            MaTaiKhoan = maTaiKhoan,
            TuNgay = model.TuNgay?.ToDateTime(TimeOnly.MinValue),
            DenNgay = model.DenNgay?.ToDateTime(TimeOnly.MinValue)
        }) ?? new DoanhThuCaNhanModel();
}
