using DAL.Helper;
using Dapper;
using Model;

namespace DAL;

public class TinDangDAL : ITinDangDAL
{
    private sealed class TinDangRow : TinDangModel
    {
        public int TongSoDong { get; set; }
    }

    private sealed class TinCongKhaiRow : TinCongKhaiModel
    {
        public int TongSoDong { get; set; }
    }

    private readonly IDatabaseHelper _db;

    public TinDangDAL(IDatabaseHelper db) => _db = db;

    public int Them(int maTaiKhoan, TinDangThemModel model)
    {
        var p = new DynamicParameters(model);
        p.Add("MaTaiKhoan", maTaiKhoan);
        return _db.ExecuteScalar<int>("usp_TinDang_Tao", p);
    }

    public void CapNhat(int maTaiKhoan, int maTinDang, TinDangCapNhatModel model)
    {
        var p = new DynamicParameters(model);
        p.Add("MaTaiKhoan", maTaiKhoan);
        p.Add("MaTinDang", maTinDang);
        _db.Execute("usp_TinDang_CapNhat", p);
    }

    public void XoaMem(int maTaiKhoan, int maTinDang) =>
        _db.Execute("usp_TinDang_XoaMem", new { MaTaiKhoan = maTaiKhoan, MaTinDang = maTinDang });

    public void GuiDuyet(int maTaiKhoan, int maTinDang) =>
        _db.Execute("usp_TinDang_GuiDuyet", new { MaTaiKhoan = maTaiKhoan, MaTinDang = maTinDang });

    public void Duyet(int maTaiKhoan, int maTinDang, decimal? tyLeHoaHong) =>
        _db.Execute("usp_TinDang_Duyet", new { MaTaiKhoan = maTaiKhoan, MaTinDang = maTinDang, TyLeHoaHong = tyLeHoaHong });

    public void TraLai(int maTaiKhoan, int maTinDang, string lyDo) =>
        _db.Execute("usp_TinDang_TraLai", new { MaTaiKhoan = maTaiKhoan, MaTinDang = maTinDang, LyDo = lyDo });

    public List<TinCongKhaiModel> TimCongKhai(TinCongKhaiTimKiemModel model, out int tongSo)
    {
        var rows = _db.Query<TinCongKhaiRow>("usp_TinDang_TimCongKhai", new
        {
            model.TuKhoa, model.TinhThanh, model.PhuongXa, model.MaDuAn, model.LoaiGiaoDich, model.GiaTu, model.GiaDen,
            model.DienTichTu, model.DienTichDen, model.SoPhongNgu, model.SapXep, model.Trang, model.SoDong
        });
        tongSo = rows.FirstOrDefault()?.TongSoDong ?? 0;
        return rows.Cast<TinCongKhaiModel>().ToList();
    }

    public TinDangChiTietModel? LayChiTiet(int? maTaiKhoan, int maTinDang)
    {
        var (tin, hinhAnh) = _db.QueryChiTiet<TinDangChiTietModel, HinhAnhTinDangModel>(
            "usp_TinDang_LayChiTiet", new { MaTinDang = maTinDang, MaTaiKhoan = maTaiKhoan });
        if (tin is not null)
        {
            tin.HinhAnh = hinhAnh;
        }
        return tin;
    }

    public List<TinDangModel> DanhSach(int maTaiKhoan, TinDangTimKiemModel model, out int tongSo)
    {
        var p = new DynamicParameters(model);
        p.Add("MaTaiKhoan", maTaiKhoan);
        var rows = _db.Query<TinDangRow>("usp_TinDang_DanhSach", p);
        tongSo = rows.FirstOrDefault()?.TongSoDong ?? 0;
        return rows.Cast<TinDangModel>().ToList();
    }

    public int ThemAnh(int maTaiKhoan, int maTinDang, string duongDanAnh, bool laAnhDaiDien, int thuTuHienThi) =>
        _db.ExecuteScalar<int>("usp_HinhAnhTinDang_Them", new
        {
            MaTaiKhoan = maTaiKhoan,
            MaTinDang = maTinDang,
            DuongDanAnh = duongDanAnh,
            LaAnhDaiDien = laAnhDaiDien,
            ThuTuHienThi = thuTuHienThi
        });

    public void XoaAnh(int maTaiKhoan, int maAnh) =>
        _db.Execute("usp_HinhAnhTinDang_Xoa", new { MaTaiKhoan = maTaiKhoan, MaAnh = maAnh });

    public List<LichSuTinDangModel> LichSu(int maTaiKhoan, int maTinDang) =>
        _db.Query<LichSuTinDangModel>("usp_TinDang_LichSuDuyet", new { MaTaiKhoan = maTaiKhoan, MaTinDang = maTinDang });
}
