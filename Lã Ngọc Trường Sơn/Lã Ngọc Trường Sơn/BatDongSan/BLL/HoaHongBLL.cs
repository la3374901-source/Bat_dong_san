using DAL;
using Model;

namespace BLL;

public class HoaHongBLL : IHoaHongBLL
{
    private readonly IHoaHongDAL _dal;

    public HoaHongBLL(IHoaHongDAL dal) => _dal = dal;

    public HoaHongKetQuaModel DanhSach(int maTaiKhoan, HoaHongTimKiemModel model)
    {
        var data = _dal.DanhSach(maTaiKhoan, model, out var tongSo, out var tongHoaHong);
        return new HoaHongKetQuaModel
        {
            TongSoBanGhi = tongSo, Trang = model.Trang, SoDong = model.SoDong, DuLieu = data, TongHoaHong = tongHoaHong
        };
    }

    public void XacNhanChiTra(int maTaiKhoan, int maHoaHong) => _dal.XacNhanChiTra(maTaiKhoan, maHoaHong);

    public DoanhThuCaNhanModel DoanhThuCaNhan(int maTaiKhoan, KhoangNgayModel model) => _dal.DoanhThuCaNhan(maTaiKhoan, model);
}
