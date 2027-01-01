using Model;

namespace DAL;

public interface IHoaHongDAL
{
    List<HoaHongModel> DanhSach(int maTaiKhoan, HoaHongTimKiemModel model, out int tongSo, out long tongHoaHong);
    void XacNhanChiTra(int maTaiKhoan, int maHoaHong);
    DoanhThuCaNhanModel DoanhThuCaNhan(int maTaiKhoan, KhoangNgayModel model);
}
