using Model;

namespace DAL;

public interface IHoaDonDAL
{
    int Lap(int maTaiKhoan, HoaDonLapModel model);
    void CapNhat(int maTaiKhoan, int maHoaDon, HoaDonCapNhatModel model);
    void XacNhanThanhToan(int maTaiKhoan, int maHoaDon);
    void Huy(int maTaiKhoan, int maHoaDon, string lyDo);
    List<HoaDonModel> DanhSach(int maTaiKhoan, HoaDonTimKiemModel model, out int tongSo);
    HoaDonChiTietModel? LayChiTiet(int maTaiKhoan, int maHoaDon);
}
