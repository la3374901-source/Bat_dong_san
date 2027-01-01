using DAL.Helper;
using Model;

namespace DAL;

public class YeuCauDAL : IYeuCauDAL
{
    private sealed class YeuCauRow : YeuCauModel
    {
        public int TongSoDong { get; set; }
    }

    private readonly IDatabaseHelper _db;

    public YeuCauDAL(IDatabaseHelper db) => _db = db;

    public int Gui(int maTaiKhoan, YeuCauGuiModel model) =>
        _db.ExecuteScalar<int>("usp_YeuCau_Gui", new { MaTaiKhoan = maTaiKhoan, model.MaTinDang, model.NoiDung });

    public List<YeuCauModel> DanhSach(int maTaiKhoan, YeuCauTimKiemModel model, out int tongSo)
    {
        var rows = _db.Query<YeuCauRow>("usp_YeuCau_DanhSach",
            new { MaTaiKhoan = maTaiKhoan, model.TrangThai, model.Trang, model.SoDong });
        tongSo = rows.FirstOrDefault()?.TongSoDong ?? 0;
        return rows.Cast<YeuCauModel>().ToList();
    }

    public void CapNhat(int maTaiKhoan, int maYeuCau, string trangThai) =>
        _db.Execute("usp_YeuCau_CapNhat", new { MaTaiKhoan = maTaiKhoan, MaYeuCau = maYeuCau, TrangThai = trangThai });
}
