using Model;

namespace BLL;

public interface IHoaHongBLL
{
    HoaHongKetQuaModel DanhSach(int maTaiKhoan, HoaHongTimKiemModel model);
    void XacNhanChiTra(int maTaiKhoan, int maHoaHong);
    DoanhThuCaNhanModel DoanhThuCaNhan(int maTaiKhoan, KhoangNgayModel model);
}
