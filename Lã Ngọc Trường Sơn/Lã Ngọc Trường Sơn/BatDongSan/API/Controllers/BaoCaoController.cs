using API.Helpers;
using BLL;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Model;

namespace API.Controllers;

[Authorize(Roles = VaiTroModel.QuanTri)]
[ApiController]
[Route("api/[controller]")]
public sealed class BaoCaoController : ControllerBase
{
    private readonly IBaoCaoBLL _bll;
    private readonly BoNhoDemDanhMuc _cache;

    public BaoCaoController(IBaoCaoBLL bll, BoNhoDemDanhMuc cache)
    {
        _bll = bll;
        _cache = cache;
    }

    /// <summary>[Admin] Dashboard: số tin, số hợp đồng, doanh thu, hoa hồng theo kỳ.</summary>
    [HttpPost("tong-quan")]
    public ActionResult<BaoCaoTongQuanModel> TongQuan([FromBody] BaoCaoLocModel model) => Ok(Lay(model));

    /// <summary>[Admin] Xuất báo cáo tổng quan ra PDF.</summary>
    [HttpPost("tong-quan/pdf")]
    public IActionResult TongQuanPdf([FromBody] BaoCaoLocModel model) =>
        File(_bll.XuatPdf(Lay(model), model), "application/pdf", $"bao-cao-{model.TuNgay:yyyyMMdd}-{model.DenNgay:yyyyMMdd}.pdf");

    private BaoCaoTongQuanModel Lay(BaoCaoLocModel model) =>
        _cache.LayHoacTao("baocao", model, () => _bll.TongQuan(User.LayMaTaiKhoan(), model));
}
