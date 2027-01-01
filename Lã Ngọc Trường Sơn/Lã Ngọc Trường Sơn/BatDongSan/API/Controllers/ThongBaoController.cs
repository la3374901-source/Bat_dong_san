using API.Helpers;
using BLL;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Model;

namespace API.Controllers;

/// <summary>Thông báo trong ứng dụng (duyệt tin, KYC, hợp đồng, hóa đơn) do thủ tục SQL tạo ra.</summary>
[Authorize]
[ApiController]
[Route("api/[controller]")]
public sealed class ThongBaoController : ControllerBase
{
    private readonly IThongBaoBLL _bll;

    public ThongBaoController(IThongBaoBLL bll) => _bll = bll;

    /// <summary>Thông báo của tôi.</summary>
    [HttpPost("danh-sach")]
    public ActionResult<ThongBaoKetQuaModel> DanhSach([FromBody] ThongBaoTimKiemModel model) =>
        Ok(_bll.DanhSach(User.LayMaTaiKhoan(), model));

    /// <summary>Đánh dấu một thông báo đã đọc.</summary>
    [HttpPut("{maThongBao:int}/da-doc")]
    public IActionResult DaDoc(int maThongBao)
    {
        _bll.DanhDauDaDoc(User.LayMaTaiKhoan(), maThongBao);
        return NoContent();
    }

    /// <summary>Đánh dấu tất cả đã đọc.</summary>
    [HttpPut("da-doc-tat-ca")]
    public IActionResult DaDocTatCa()
    {
        _bll.DanhDauDaDoc(User.LayMaTaiKhoan(), null);
        return NoContent();
    }
}
