using BLL;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Model;

namespace API.Controllers;

[ApiController]
[Route("api/[controller]")]
public sealed class TaiKhoanController : ControllerBase
{
    private readonly ITaiKhoanBLL _bll;

    public TaiKhoanController(ITaiKhoanBLL bll) => _bll = bll;

    /// <summary>Đăng nhập, nhận JWT.</summary>
    [AllowAnonymous]
    [EnableRateLimiting("DangNhap")]
    [HttpPost("dang-nhap")]
    public ActionResult<DangNhapKetQuaModel> DangNhap([FromBody] DangNhapModel model) => Ok(_bll.DangNhap(model));
}
