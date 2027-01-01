using Model;

namespace DAL;

public interface IYeuCauDAL
{
    int Gui(int maTaiKhoan, YeuCauGuiModel model);
    List<YeuCauModel> DanhSach(int maTaiKhoan, YeuCauTimKiemModel model, out int tongSo);
    void CapNhat(int maTaiKhoan, int maYeuCau, string trangThai);
}
