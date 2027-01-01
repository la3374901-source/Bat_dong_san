using DAL;
using Model;

namespace BLL;

public class YeuCauBLL : IYeuCauBLL
{
    private readonly IYeuCauDAL _dal;

    public YeuCauBLL(IYeuCauDAL dal) => _dal = dal;

    public int Gui(int maTaiKhoan, YeuCauGuiModel model) => _dal.Gui(maTaiKhoan, model);

    public PhanTrangModel<YeuCauModel> DanhSach(int maTaiKhoan, YeuCauTimKiemModel model)
    {
        var data = _dal.DanhSach(maTaiKhoan, model, out var tongSo);
        return new PhanTrangModel<YeuCauModel> { TongSoBanGhi = tongSo, Trang = model.Trang, SoDong = model.SoDong, DuLieu = data };
    }

    public void CapNhat(int maTaiKhoan, int maYeuCau, string trangThai) => _dal.CapNhat(maTaiKhoan, maYeuCau, trangThai);
}
