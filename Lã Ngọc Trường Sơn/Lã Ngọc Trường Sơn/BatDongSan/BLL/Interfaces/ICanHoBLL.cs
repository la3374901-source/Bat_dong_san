using Model;

namespace BLL;

public interface ICanHoBLL
{
    CanHoChiTietModel Them(int maTaiKhoan, CanHoThemModel model);
    CanHoChiTietModel CapNhat(int maTaiKhoan, int maCanHo, CanHoCapNhatModel model);
    void XoaMem(int maTaiKhoan, int maCanHo);
    CanHoChiTietModel LayChiTiet(int maCanHo);
    PhanTrangModel<CanHoModel> TimKiem(CanHoTimKiemModel model);
    KetQuaNhapModel NhapCsv(int maTaiKhoan, Stream tep);
    byte[] XuatCsv(CanHoTimKiemModel model);
}
