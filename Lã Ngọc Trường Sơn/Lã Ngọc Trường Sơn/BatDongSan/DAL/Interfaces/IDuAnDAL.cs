using Model;

namespace DAL;

public interface IDuAnDAL
{
    int Them(int maTaiKhoan, DuAnThemModel model);
    void CapNhat(int maTaiKhoan, int maDuAn, DuAnCapNhatModel model);
    void XoaMem(int maTaiKhoan, int maDuAn);
    DuAnChiTietModel? LayChiTiet(int maDuAn);
    List<DuAnModel> TimKiem(DuAnTimKiemModel model, out int tongSo);
    KetQuaNhapModel Nhap(int maTaiKhoan, string json);
}
