using API.Helpers;
using BLL;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Model;

namespace API.Controllers;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public sealed class HoaHongController : ControllerBase
{
    private readonly IHoaHongBLL _bll;
    private readonly BoNhoDemDanhMuc _cache;

    public HoaHongController(IHoaHongBLL bll, BoNhoDemDanhMuc cache)
    {
        _bll = bll;
        _cache = cache;
    }

    /// <summary>[Admin: tất cả | Môi giới: của mình] Hoa hồng (sinh tự động khi hợp đồng được ký).</summary>
    [Authorize(Roles = VaiTroModel.QuanTriHoacMoiGioi)]
    [HttpPost("danh-sach")]
    public ActionResult<HoaHongKetQuaModel> DanhSach([FromBody] HoaHongTimKiemModel model) =>
        Ok(_bll.DanhSach(User.LayMaTaiKhoan(), model));

    /// <summary>[Môi giới] Tổng doanh thu và hoa hồng cá nhân theo ngày ký hợp đồng.</summary>
    [Authorize(Roles = VaiTroModel.MoiGioi)]
    [HttpPost("doanh-thu-ca-nhan")]
    public ActionResult<DoanhThuCaNhanModel> DoanhThuCaNhan([FromBody] KhoangNgayModel model) =>
        Ok(_bll.DoanhThuCaNhan(User.LayMaTaiKhoan(), model));

    /// <summary>[Admin] Xác nhận đã chi trả hoa hồng.</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpPost("{maHoaHong:int}/chi-tra")]
    public IActionResult ChiTra(int maHoaHong)
    {
        _bll.XacNhanChiTra(User.LayMaTaiKhoan(), maHoaHong);
        _cache.LamMoi();
        return NoContent();
    }
}
