using DAL;
using Model;

namespace BLL;

public class TinDangBLL : ITinDangBLL
{
    private const int SoAnhToiDa = 20;
    private readonly ITinDangDAL _dal;

    public TinDangBLL(ITinDangDAL dal) => _dal = dal;

    public TinDangChiTietModel Them(int maTaiKhoan, TinDangThemModel model)
    {
        model.TieuDe = model.TieuDe.Trim();
        return LayChiTiet(maTaiKhoan, _dal.Them(maTaiKhoan, model));
    }

    public TinDangChiTietModel CapNhat(int maTaiKhoan, int maTinDang, TinDangCapNhatModel model)
    {
        model.TieuDe = model.TieuDe.Trim();
        _dal.CapNhat(maTaiKhoan, maTinDang, model);
        return LayChiTiet(maTaiKhoan, maTinDang);
    }

    public void XoaMem(int maTaiKhoan, int maTinDang) => _dal.XoaMem(maTaiKhoan, maTinDang);

    public TinDangChiTietModel GuiDuyet(int maTaiKhoan, int maTinDang)
    {
        _dal.GuiDuyet(maTaiKhoan, maTinDang);
        return LayChiTiet(maTaiKhoan, maTinDang);
    }

    public TinDangChiTietModel Duyet(int maTaiKhoan, int maTinDang, decimal? tyLeHoaHong)
    {
        _dal.Duyet(maTaiKhoan, maTinDang, tyLeHoaHong);
        return LayChiTiet(maTaiKhoan, maTinDang);
    }

    public TinDangChiTietModel TraLai(int maTaiKhoan, int maTinDang, string lyDo)
    {
        _dal.TraLai(maTaiKhoan, maTinDang, lyDo.Trim());
        return LayChiTiet(maTaiKhoan, maTinDang);
    }

    public PhanTrangModel<TinCongKhaiModel> TimCongKhai(TinCongKhaiTimKiemModel model)
    {
        var data = _dal.TimCongKhai(model, out var tongSo);
        return new PhanTrangModel<TinCongKhaiModel> { TongSoBanGhi = tongSo, Trang = model.Trang, SoDong = model.SoDong, DuLieu = data };
    }

    public TinDangChiTietModel LayChiTiet(int? maTaiKhoan, int maTinDang) =>
        _dal.LayChiTiet(maTaiKhoan, maTinDang)
        ?? throw new KeyNotFoundException($"Không tìm thấy tin đăng có mã {maTinDang}.");

    public PhanTrangModel<TinDangModel> DanhSach(int maTaiKhoan, TinDangTimKiemModel model)
    {
        var data = _dal.DanhSach(maTaiKhoan, model, out var tongSo);
        return new PhanTrangModel<TinDangModel> { TongSoBanGhi = tongSo, Trang = model.Trang, SoDong = model.SoDong, DuLieu = data };
    }

    public HinhAnhTinDangModel ThemAnh(int maTaiKhoan, int maTinDang, string duongDanAnh, bool laAnhDaiDien)
    {
        var tin = LayChiTiet(maTaiKhoan, maTinDang);
        if (tin.HinhAnh.Count >= SoAnhToiDa)
        {
            throw new ArgumentException($"Mỗi tin tối đa {SoAnhToiDa} ảnh.");
        }

        // Tin chưa có ảnh bìa thì ảnh này là ảnh bìa.
        var daiDien = laAnhDaiDien || !tin.HinhAnh.Any(a => a.LaAnhDaiDien);
        var thuTu = tin.HinhAnh.Count == 0 ? 1 : tin.HinhAnh.Max(a => a.ThuTuHienThi) + 1;
        var maAnh = _dal.ThemAnh(maTaiKhoan, maTinDang, duongDanAnh, daiDien, thuTu);

        return new HinhAnhTinDangModel { MaAnh = maAnh, DuongDanAnh = duongDanAnh, LaAnhDaiDien = daiDien, ThuTuHienThi = thuTu };
    }

    public string XoaAnh(int maTaiKhoan, int maTinDang, int maAnh)
    {
        var anh = LayChiTiet(maTaiKhoan, maTinDang).HinhAnh.FirstOrDefault(a => a.MaAnh == maAnh)
            ?? throw new KeyNotFoundException($"Tin {maTinDang} không có ảnh mã {maAnh}.");
        _dal.XoaAnh(maTaiKhoan, maAnh);
        return anh.DuongDanAnh;
    }

    public List<LichSuTinDangModel> LichSu(int maTaiKhoan, int maTinDang) => _dal.LichSu(maTaiKhoan, maTinDang);
}
