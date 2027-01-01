using Model;

namespace DAL;

public interface ICanHoDAL
{
    int Them(int maTaiKhoan, CanHoThemModel model);
    void CapNhat(int maTaiKhoan, int maCanHo, CanHoCapNhatModel model);
    void XoaMem(int maTaiKhoan, int maCanHo);
    CanHoChiTietModel? LayChiTiet(int maCanHo);
    List<CanHoModel> TimKiem(CanHoTimKiemModel model, out int tongSo);
    KetQuaNhapModel Nhap(int maTaiKhoan, string json);
}
