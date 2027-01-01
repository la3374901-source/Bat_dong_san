using Model;

namespace BLL;

public interface IHoaDonBLL
{
    HoaDonChiTietModel Lap(int maTaiKhoan, HoaDonLapModel model);
    HoaDonChiTietModel CapNhat(int maTaiKhoan, int maHoaDon, HoaDonCapNhatModel model);
    HoaDonChiTietModel XacNhanThanhToan(int maTaiKhoan, int maHoaDon);
    HoaDonChiTietModel Huy(int maTaiKhoan, int maHoaDon, string lyDo);
    PhanTrangModel<HoaDonModel> DanhSach(int maTaiKhoan, HoaDonTimKiemModel model);
    HoaDonChiTietModel LayChiTiet(int maTaiKhoan, int maHoaDon);
    byte[] XuatPdf(HoaDonChiTietModel hoaDon);
}
