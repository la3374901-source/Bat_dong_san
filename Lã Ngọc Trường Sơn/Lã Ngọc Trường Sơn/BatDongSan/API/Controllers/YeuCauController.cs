using API.Helpers;
using BLL;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Model;

namespace API.Controllers;

/// <summary>Khách "chọn căn": gửi yêu cầu mua/thuê tới môi giới đăng tin.</summary>
[Authorize]
[ApiController]
[Route("api/[controller]")]
public sealed class YeuCauController : ControllerBase
{
    private readonly IYeuCauBLL _bll;

    public YeuCauController(IYeuCauBLL bll) => _bll = bll;

    /// <summary>[Khách hàng] Gửi yêu cầu cho một tin Đã duyệt.</summary>
    [Authorize(Roles = VaiTroModel.KhachHang)]
    [HttpPost("gui")]
    public IActionResult Gui([FromBody] YeuCauGuiModel model) =>
        Ok(new { MaYeuCau = _bll.Gui(User.LayMaTaiKhoan(), model) });

    /// <summary>[Khách hàng: của mình | Môi giới: cho tin của mình] Danh sách yêu cầu.</summary>
    [Authorize(Roles = VaiTroModel.MoiGioiHoacKhachHang)]
    [HttpPost("danh-sach")]
    public ActionResult<PhanTrangModel<YeuCauModel>> DanhSach([FromBody] YeuCauTimKiemModel model) =>
        Ok(_bll.DanhSach(User.LayMaTaiKhoan(), model));

    /// <summary>[Môi giới] Đánh dấu yêu cầu Đã liên hệ / Đã đóng.</summary>
    [Authorize(Roles = VaiTroModel.MoiGioi)]
    [HttpPut("{maYeuCau:int}/trang-thai")]
    public IActionResult CapNhat(int maYeuCau, [FromBody] YeuCauTrangThaiModel model)
    {
        _bll.CapNhat(User.LayMaTaiKhoan(), maYeuCau, model.TrangThai);
        return NoContent();
    }
}
