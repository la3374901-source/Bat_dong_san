using API.BackgroundJobs;
using API.Helpers;
using BLL;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Model;

namespace API.Controllers;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public sealed class HopDongController : ControllerBase
{
    private readonly IHopDongBLL _bll;
    private readonly BoNhoDemDanhMuc _cache;
    private readonly HangDoiPdf _hangDoi;
    private readonly XuatPdfHopDong _xuatPdf;

    public HopDongController(IHopDongBLL bll, BoNhoDemDanhMuc cache, HangDoiPdf hangDoi, XuatPdfHopDong xuatPdf)
    {
        _bll = bll;
        _cache = cache;
        _hangDoi = hangDoi;
        _xuatPdf = xuatPdf;
    }

    /// <summary>[Môi giới, Admin] Mẫu hợp đồng. loaiHopDong: Mua bán | Cho thuê; bỏ trống là tất cả.</summary>
    [Authorize(Roles = VaiTroModel.QuanTriHoacMoiGioi)]
    [HttpGet("mau")]
    public ActionResult<List<MauHopDongModel>> Mau([FromQuery] string? loaiHopDong) => Ok(_bll.DanhSachMau(loaiHopDong));

    /// <summary>[Tất cả vai trò] Admin: mọi hợp đồng; môi giới: hợp đồng phụ trách; khách: của mình (trừ Nháp).</summary>
    [HttpPost("danh-sach")]
    public ActionResult<PhanTrangModel<HopDongModel>> DanhSach([FromBody] HopDongTimKiemModel model) =>
        Ok(_bll.DanhSach(User.LayMaTaiKhoan(), model));

    /// <summary>Chi tiết và nội dung phiên bản hiện hành.</summary>
    [HttpGet("chi-tiet/{maHopDong:int}")]
    public ActionResult<HopDongChiTietModel> LayChiTiet(int maHopDong) =>
        Ok(_bll.LayChiTiet(User.LayMaTaiKhoan(), maHopDong));

    /// <summary>[Môi giới phụ trách, Admin] Lịch sử các phiên bản điều khoản.</summary>
    [Authorize(Roles = VaiTroModel.QuanTriHoacMoiGioi)]
    [HttpGet("{maHopDong:int}/phien-ban")]
    public ActionResult<List<PhienBanHopDongModel>> PhienBan(int maHopDong) =>
        Ok(_bll.LichSuPhienBan(User.LayMaTaiKhoan(), maHopDong));

    /// <summary>[Môi giới, Admin] Lập hợp đồng Nháp từ tin Đã duyệt cho khách đã KYC. Căn chuyển Đang giao dịch.</summary>
    [Authorize(Roles = VaiTroModel.QuanTriHoacMoiGioi)]
    [HttpPost("tao")]
    public ActionResult<HopDongChiTietModel> Tao([FromBody] HopDongTaoModel model)
    {
        var hd = _bll.Tao(User.LayMaTaiKhoan(), model);
        _cache.LamMoi();
        return CreatedAtAction(nameof(LayChiTiet), new { maHopDong = hd.MaHopDong }, hd);
    }

    /// <summary>[Môi giới, Admin] Sửa điều khoản khi chưa ký; mỗi lần sửa tăng 1 phiên bản.</summary>
    [Authorize(Roles = VaiTroModel.QuanTriHoacMoiGioi)]
    [HttpPut("sua-dieu-khoan/{maHopDong:int}")]
    public ActionResult<HopDongChiTietModel> SuaDieuKhoan(int maHopDong, [FromBody] HopDongDieuKhoanModel model)
    {
        var hd = _bll.SuaDieuKhoan(User.LayMaTaiKhoan(), maHopDong, model);
        _cache.LamMoi();
        return Ok(hd);
    }

    /// <summary>[Môi giới, Admin] Gửi khách ký: Nháp sang Chờ ký.</summary>
    [Authorize(Roles = VaiTroModel.QuanTriHoacMoiGioi)]
    [HttpPost("{maHopDong:int}/gui-ky")]
    public ActionResult<HopDongChiTietModel> GuiKy(int maHopDong)
    {
        var hd = _bll.GuiKy(User.LayMaTaiKhoan(), maHopDong);
        _cache.LamMoi();
        return Ok(hd);
    }

    /// <summary>[Môi giới, Admin] Hủy hợp đồng chưa ký, mở lại căn hộ.</summary>
    [Authorize(Roles = VaiTroModel.QuanTriHoacMoiGioi)]
    [HttpPost("{maHopDong:int}/huy")]
    public ActionResult<HopDongChiTietModel> Huy(int maHopDong, [FromBody] LyDoModel model)
    {
        var hd = _bll.Huy(User.LayMaTaiKhoan(), maHopDong, model.LyDo);
        _cache.LamMoi();
        return Ok(hd);
    }

    /// <summary>[Admin] Thanh lý hợp đồng thuê đã ký: căn trở lại Còn trống.</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpPost("{maHopDong:int}/thanh-ly")]
    public ActionResult<HopDongChiTietModel> ThanhLy(int maHopDong)
    {
        var hd = _bll.ThanhLy(User.LayMaTaiKhoan(), maHopDong);
        _cache.LamMoi();
        return Ok(hd);
    }

    /// <summary>[Khách hàng] Bước 1 khi ký: tạo mã OTP (hiệu lực 5 phút).</summary>
    [Authorize(Roles = VaiTroModel.KhachHang)]
    [EnableRateLimiting("MaOtp")]
    [HttpPost("{maHopDong:int}/gui-otp")]
    public ActionResult<OtpKetQuaModel> GuiOtp(int maHopDong) => Ok(_bll.GuiOtp(User.LayMaTaiKhoan(), maHopDong));

    /// <summary>[Khách hàng] Bước 2: ký bằng OTP và đúng số phiên bản đang đọc. PDF được tạo ở job nền.</summary>
    [Authorize(Roles = VaiTroModel.KhachHang)]
    [EnableRateLimiting("MaOtp")]
    [HttpPost("{maHopDong:int}/ky")]
    public ActionResult<HopDongChiTietModel> Ky(int maHopDong, [FromBody] HopDongKyModel model)
    {
        var maTaiKhoan = User.LayMaTaiKhoan();
        var thietBi = Request.Headers.UserAgent.ToString();
        var hd = _bll.Ky(maTaiKhoan, maHopDong, model, HttpContext.Connection.RemoteIpAddress?.ToString(),
            thietBi.Length > 200 ? thietBi[..200] : thietBi);
        _cache.LamMoi();
        _hangDoi.Them(new CongViecPdf(maTaiKhoan, maHopDong));
        return Ok(hd);
    }

    /// <summary>Tải PDF hợp đồng đã ký (người được xem hợp đồng).</summary>
    [HttpGet("{maHopDong:int}/tai-pdf")]
    public IActionResult TaiPdf(int maHopDong)
    {
        var (duongDan, soHopDong, _) = _xuatPdf.DamBaoCoPdf(User.LayMaTaiKhoan(), maHopDong);
        return PhysicalFile(duongDan, "application/pdf", $"{soHopDong}.pdf");
    }
}
