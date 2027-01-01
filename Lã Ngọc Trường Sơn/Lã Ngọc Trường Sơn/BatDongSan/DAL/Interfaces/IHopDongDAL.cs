using Model;

namespace DAL;

public interface IHopDongDAL
{
    List<MauHopDongModel> DanhSachMau(string? loaiHopDong);
    int Tao(int maTaiKhoan, int maTinDang, int maKhachHang, string noiDung, long? tongGiaTri, DateOnly? ngayBatDau, DateOnly? ngayKetThuc);
    void SuaDieuKhoan(int maTaiKhoan, int maHopDong, string noiDung, long? tongGiaTri, DateOnly? ngayBatDau, DateOnly? ngayKetThuc);
    void GuiKy(int maTaiKhoan, int maHopDong);
    void Ky(int maTaiKhoan, int maHopDong, int soPhienBan, string duLieuChuKy);
    void Huy(int maTaiKhoan, int maHopDong, string lyDo);
    void ThanhLy(int maTaiKhoan, int maHopDong);
    void GanPdf(int maHopDong, string duongDanPdf);
    HopDongChiTietModel? LayChiTiet(int maTaiKhoan, int maHopDong);
    List<HopDongModel> DanhSach(int maTaiKhoan, HopDongTimKiemModel model, out int tongSo);
    List<PhienBanHopDongModel> LichSuPhienBan(int maTaiKhoan, int maHopDong);
}
