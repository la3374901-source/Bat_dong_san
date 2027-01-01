using Model;

namespace BLL;

public interface ITinDangBLL
{
    TinDangChiTietModel Them(int maTaiKhoan, TinDangThemModel model);
    TinDangChiTietModel CapNhat(int maTaiKhoan, int maTinDang, TinDangCapNhatModel model);
    void XoaMem(int maTaiKhoan, int maTinDang);
    TinDangChiTietModel GuiDuyet(int maTaiKhoan, int maTinDang);
    TinDangChiTietModel Duyet(int maTaiKhoan, int maTinDang, decimal? tyLeHoaHong);
    TinDangChiTietModel TraLai(int maTaiKhoan, int maTinDang, string lyDo);
    PhanTrangModel<TinCongKhaiModel> TimCongKhai(TinCongKhaiTimKiemModel model);
    TinDangChiTietModel LayChiTiet(int? maTaiKhoan, int maTinDang);
    PhanTrangModel<TinDangModel> DanhSach(int maTaiKhoan, TinDangTimKiemModel model);
    HinhAnhTinDangModel ThemAnh(int maTaiKhoan, int maTinDang, string duongDanAnh, bool laAnhDaiDien);

    /// <summary>Trả về đường dẫn ảnh đã gỡ để tầng API xóa tệp.</summary>
    string XoaAnh(int maTaiKhoan, int maTinDang, int maAnh);

    List<LichSuTinDangModel> LichSu(int maTaiKhoan, int maTinDang);
}
