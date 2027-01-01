using DAL;
using Model;

namespace BLL;

public class ThongBaoBLL : IThongBaoBLL
{
    private readonly IThongBaoDAL _dal;

    public ThongBaoBLL(IThongBaoDAL dal) => _dal = dal;

    public ThongBaoKetQuaModel DanhSach(int maTaiKhoan, ThongBaoTimKiemModel model)
    {
        var data = _dal.DanhSach(maTaiKhoan, model, out var tongSo, out var soChuaDoc);
        return new ThongBaoKetQuaModel
        {
            TongSoBanGhi = tongSo, Trang = model.Trang, SoDong = model.SoDong, DuLieu = data, SoChuaDoc = soChuaDoc
        };
    }

    public void DanhDauDaDoc(int maTaiKhoan, int? maThongBao) => _dal.DanhDauDaDoc(maTaiKhoan, maThongBao);
}
