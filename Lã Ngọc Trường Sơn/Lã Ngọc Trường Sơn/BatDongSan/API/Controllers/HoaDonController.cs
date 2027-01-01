using API.Helpers;
using BLL;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Model;

namespace API.Controllers;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public sealed class HoaDonController : ControllerBase
{
    private readonly IHoaDonBLL _bll;
    private readonly BoNhoDemDanhMuc _cache;

    public HoaDonController(IHoaDonBLL bll, BoNhoDemDanhMuc cache)
    {
        _bll = bll;
        _cache = cache;
    }

    /// <summary>[Admin: tất cả | Khách hàng: của mình] Danh sách hóa đơn.</summary>
    [Authorize(Roles = VaiTroModel.QuanTriHoacKhachHang)]
    [HttpPost("danh-sach")]
    public ActionResult<PhanTrangModel<HoaDonModel>> DanhSach([FromBody] HoaDonTimKiemModel model) =>
        Ok(_bll.DanhSach(User.LayMaTaiKhoan(), model));

    /// <summary>[Admin | Khách hàng: của mình] Chi tiết hóa đơn.</summary>
    [Authorize(Roles = VaiTroModel.QuanTriHoacKhachHang)]
    [HttpGet("chi-tiet/{maHoaDon:int}")]
    public ActionResult<HoaDonChiTietModel> LayChiTiet(int maHoaDon) =>
        Ok(_bll.LayChiTiet(User.LayMaTaiKhoan(), maHoaDon));

    /// <summary>[Admin] Lập hóa đơn cho hợp đồng Đã ký (nhiều đợt, tổng không vượt giá trị hợp đồng).</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpPost("lap")]
    public ActionResult<HoaDonChiTietModel> Lap([FromBody] HoaDonLapModel model)
    {
        var hoaDon = _bll.Lap(User.LayMaTaiKhoan(), model);
        _cache.LamMoi();
        return CreatedAtAction(nameof(LayChiTiet), new { maHoaDon = hoaDon.MaHoaDon }, hoaDon);
    }

    /// <summary>[Admin] Sửa hóa đơn Chưa thanh toán.</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpPut("cap-nhat/{maHoaDon:int}")]
    public ActionResult<HoaDonChiTietModel> CapNhat(int maHoaDon, [FromBody] HoaDonCapNhatModel model)
    {
        var hoaDon = _bll.CapNhat(User.LayMaTaiKhoan(), maHoaDon, model);
        _cache.LamMoi();
        return Ok(hoaDon);
    }

    /// <summary>[Admin] Xác nhận đã thu tiền; sau đó hóa đơn bị khóa.</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpPost("{maHoaDon:int}/xac-nhan-thanh-toan")]
    public ActionResult<HoaDonChiTietModel> XacNhanThanhToan(int maHoaDon)
    {
        var hoaDon = _bll.XacNhanThanhToan(User.LayMaTaiKhoan(), maHoaDon);
        _cache.LamMoi();
        return Ok(hoaDon);
    }

    /// <summary>[Admin] Hủy hóa đơn Chưa thanh toán, bắt buộc nhập lý do.</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpPost("{maHoaDon:int}/huy")]
    public ActionResult<HoaDonChiTietModel> Huy(int maHoaDon, [FromBody] LyDoModel model)
    {
        var hoaDon = _bll.Huy(User.LayMaTaiKhoan(), maHoaDon, model.LyDo);
        _cache.LamMoi();
        return Ok(hoaDon);
    }

    /// <summary>[Admin | Khách hàng: của mình] Tải hóa đơn PDF.</summary>
    [Authorize(Roles = VaiTroModel.QuanTriHoacKhachHang)]
    [HttpGet("{maHoaDon:int}/pdf")]
    public IActionResult Pdf(int maHoaDon)
    {
        var hoaDon = _bll.LayChiTiet(User.LayMaTaiKhoan(), maHoaDon);
        return File(_bll.XuatPdf(hoaDon), "application/pdf", $"{hoaDon.SoHoaDon}.pdf");
    }
}
