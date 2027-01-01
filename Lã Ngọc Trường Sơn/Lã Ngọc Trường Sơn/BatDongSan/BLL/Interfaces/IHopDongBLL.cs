using Model;

namespace BLL;

public interface IHopDongBLL
{
    List<MauHopDongModel> DanhSachMau(string? loaiHopDong);
    HopDongChiTietModel LayChiTiet(int maTaiKhoan, int maHopDong);
    PhanTrangModel<HopDongModel> DanhSach(int maTaiKhoan, HopDongTimKiemModel model);
    List<PhienBanHopDongModel> LichSuPhienBan(int maTaiKhoan, int maHopDong);

    HopDongChiTietModel Tao(int maTaiKhoan, HopDongTaoModel model);
    HopDongChiTietModel SuaDieuKhoan(int maTaiKhoan, int maHopDong, HopDongDieuKhoanModel model);
    HopDongChiTietModel GuiKy(int maTaiKhoan, int maHopDong);
    HopDongChiTietModel Huy(int maTaiKhoan, int maHopDong, string lyDo);
    HopDongChiTietModel ThanhLy(int maTaiKhoan, int maHopDong);

    OtpKetQuaModel GuiOtp(int maTaiKhoan, int maHopDong);
    HopDongChiTietModel Ky(int maTaiKhoan, int maHopDong, HopDongKyModel model, string? diaChiIp, string? thietBi);

    /// <summary>Lấy hợp đồng và chặn nếu chưa ký.</summary>
    HopDongChiTietModel LayDeXuatPdf(int maTaiKhoan, int maHopDong);
    byte[] TaoTepPdf(HopDongChiTietModel hopDong);
    void GanPdf(int maHopDong, string duongDanPdf);
    void BaoPdfSanSang(int maTaiKhoan, string soHopDong);
}
