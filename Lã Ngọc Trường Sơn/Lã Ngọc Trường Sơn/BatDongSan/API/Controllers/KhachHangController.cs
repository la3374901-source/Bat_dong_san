using System.ComponentModel.DataAnnotations;
using API.Helpers;
using BLL;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Model;

namespace API.Controllers;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public sealed class KhachHangController : ControllerBase
{
    private readonly IKhachHangBLL _bll;

    public KhachHangController(IKhachHangBLL bll) => _bll = bll;

    /// <summary>[Môi giới, Admin] Tra khách theo email để xem trạng thái KYC trước khi lập hợp đồng.</summary>
    [Authorize(Roles = VaiTroModel.QuanTriHoacMoiGioi)]
    [HttpGet("tim-theo-email")]
    public ActionResult<KhachHangTraCuuModel> TimTheoEmail([FromQuery, Required] string email) =>
        Ok(_bll.TimTheoEmail(User.LayMaTaiKhoan(), email));
}
