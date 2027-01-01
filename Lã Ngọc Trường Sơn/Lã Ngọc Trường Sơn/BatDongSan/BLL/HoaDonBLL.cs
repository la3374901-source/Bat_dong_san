using BLL.Helper;
using DAL;
using Model;

namespace BLL;

public class HoaDonBLL : IHoaDonBLL
{
    private readonly IHoaDonDAL _dal;

    public HoaDonBLL(IHoaDonDAL dal) => _dal = dal;

    public HoaDonChiTietModel Lap(int maTaiKhoan, HoaDonLapModel model)
    {
        ChuanHoa(model);
        return LayChiTiet(maTaiKhoan, _dal.Lap(maTaiKhoan, model));
    }

    public HoaDonChiTietModel CapNhat(int maTaiKhoan, int maHoaDon, HoaDonCapNhatModel model)
    {
        ChuanHoa(model);
        _dal.CapNhat(maTaiKhoan, maHoaDon, model);
        return LayChiTiet(maTaiKhoan, maHoaDon);
    }

    public HoaDonChiTietModel XacNhanThanhToan(int maTaiKhoan, int maHoaDon)
    {
        _dal.XacNhanThanhToan(maTaiKhoan, maHoaDon);
        return LayChiTiet(maTaiKhoan, maHoaDon);
    }

    public HoaDonChiTietModel Huy(int maTaiKhoan, int maHoaDon, string lyDo)
    {
        _dal.Huy(maTaiKhoan, maHoaDon, lyDo.Trim());
        return LayChiTiet(maTaiKhoan, maHoaDon);
    }

    public PhanTrangModel<HoaDonModel> DanhSach(int maTaiKhoan, HoaDonTimKiemModel model)
    {
        var data = _dal.DanhSach(maTaiKhoan, model, out var tongSo);
        return new PhanTrangModel<HoaDonModel> { TongSoBanGhi = tongSo, Trang = model.Trang, SoDong = model.SoDong, DuLieu = data };
    }

    public HoaDonChiTietModel LayChiTiet(int maTaiKhoan, int maHoaDon) =>
        _dal.LayChiTiet(maTaiKhoan, maHoaDon)
        ?? throw new KeyNotFoundException($"Không tìm thấy hóa đơn có mã {maHoaDon}.");

    public byte[] XuatPdf(HoaDonChiTietModel hoaDon) => TaoPdf.HoaDon(hoaDon);

    private static void ChuanHoa(HoaDonCapNhatModel model)
    {
        model.DotThanhToan = model.DotThanhToan.Trim();
        if (model.TienTruocThue == 0 && model.TienThue == 0) throw new ArgumentException("Tổng tiền hóa đơn phải lớn hơn 0.");
    }
}
