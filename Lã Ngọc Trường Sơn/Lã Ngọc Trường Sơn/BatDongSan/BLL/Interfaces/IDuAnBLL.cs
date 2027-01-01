using Model;

namespace BLL;

public interface IDuAnBLL
{
    DuAnChiTietModel Them(int maTaiKhoan, DuAnThemModel model);
    DuAnChiTietModel CapNhat(int maTaiKhoan, int maDuAn, DuAnCapNhatModel model);
    void XoaMem(int maTaiKhoan, int maDuAn);
    DuAnChiTietModel LayChiTiet(int maDuAn);
    PhanTrangModel<DuAnModel> TimKiem(DuAnTimKiemModel model);
    KetQuaNhapModel NhapCsv(int maTaiKhoan, Stream tep);
    byte[] XuatCsv(DuAnTimKiemModel model);
}
