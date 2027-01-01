using Model;

namespace DAL;

public interface ITinDangDAL
{
    int Them(int maTaiKhoan, TinDangThemModel model);
    void CapNhat(int maTaiKhoan, int maTinDang, TinDangCapNhatModel model);
    void XoaMem(int maTaiKhoan, int maTinDang);
    void GuiDuyet(int maTaiKhoan, int maTinDang);
    void Duyet(int maTaiKhoan, int maTinDang, decimal? tyLeHoaHong);
    void TraLai(int maTaiKhoan, int maTinDang, string lyDo);
    List<TinCongKhaiModel> TimCongKhai(TinCongKhaiTimKiemModel model, out int tongSo);

    /// <summary>maTaiKhoan = null: khách vãng lai, chỉ xem được tin Đã duyệt.</summary>
    TinDangChiTietModel? LayChiTiet(int? maTaiKhoan, int maTinDang);
    List<TinDangModel> DanhSach(int maTaiKhoan, TinDangTimKiemModel model, out int tongSo);
    int ThemAnh(int maTaiKhoan, int maTinDang, string duongDanAnh, bool laAnhDaiDien, int thuTuHienThi);
    void XoaAnh(int maTaiKhoan, int maAnh);
    List<LichSuTinDangModel> LichSu(int maTaiKhoan, int maTinDang);
}
