using Model;

namespace BLL;

public interface IYeuCauBLL
{
    int Gui(int maTaiKhoan, YeuCauGuiModel model);
    PhanTrangModel<YeuCauModel> DanhSach(int maTaiKhoan, YeuCauTimKiemModel model);
    void CapNhat(int maTaiKhoan, int maYeuCau, string trangThai);
}
