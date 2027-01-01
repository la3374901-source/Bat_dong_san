using API.Helpers;
using BLL;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Model;

namespace API.Controllers;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public sealed class TinDangController : ControllerBase
{
    private readonly ITinDangBLL _bll;
    private readonly LuuTruTep _luuTru;
    private readonly BoNhoDemDanhMuc _cache;

    public TinDangController(ITinDangBLL bll, LuuTruTep luuTru, BoNhoDemDanhMuc cache)
    {
        _bll = bll;
        _luuTru = luuTru;
        _cache = cache;
    }

    /// <summary>[Không cần đăng nhập] Khách tìm căn hộ: tin Đã duyệt, căn còn trống; lọc vị trí, giá, diện tích.</summary>
    [AllowAnonymous]
    [HttpPost("tim-cong-khai")]
    public ActionResult<PhanTrangModel<TinCongKhaiModel>> TimCongKhai([FromBody] TinCongKhaiTimKiemModel model) =>
        Ok(_bll.TimCongKhai(model));

    /// <summary>[Môi giới: tin của mình | Admin: mọi tin trừ Nháp] Danh sách tin đăng.</summary>
    [Authorize(Roles = VaiTroModel.QuanTriHoacMoiGioi)]
    [HttpPost("danh-sach")]
    public ActionResult<PhanTrangModel<TinDangModel>> DanhSach([FromBody] TinDangTimKiemModel model) =>
        Ok(_bll.DanhSach(User.LayMaTaiKhoan(), model));

    /// <summary>Chi tiết tin. Khách vãng lai và khách hàng chỉ xem được tin Đã duyệt.</summary>
    [AllowAnonymous]
    [HttpGet("chi-tiet/{maTinDang:int}")]
    public ActionResult<TinDangChiTietModel> LayChiTiet(int maTinDang)
    {
        int? maTaiKhoan = User.Identity?.IsAuthenticated == true ? User.LayMaTaiKhoan() : null;
        return Ok(_bll.LayChiTiet(maTaiKhoan, maTinDang));
    }

    /// <summary>[Môi giới] Tạo tin cho căn hộ còn trống. guiDuyet=false: Nháp; true: Chờ duyệt.</summary>
    [Authorize(Roles = VaiTroModel.MoiGioi)]
    [HttpPost("them")]
    public ActionResult<TinDangChiTietModel> Them([FromBody] TinDangThemModel model)
    {
        var tin = _bll.Them(User.LayMaTaiKhoan(), model);
        _cache.LamMoi();
        return CreatedAtAction(nameof(LayChiTiet), new { maTinDang = tin.MaTinDang }, tin);
    }

    /// <summary>[Môi giới] Sửa tin của mình. Tin Đã duyệt mà đổi giá/loại giao dịch sẽ về Chờ duyệt.</summary>
    [Authorize(Roles = VaiTroModel.MoiGioi)]
    [HttpPut("cap-nhat/{maTinDang:int}")]
    public ActionResult<TinDangChiTietModel> CapNhat(int maTinDang, [FromBody] TinDangCapNhatModel model)
    {
        var tin = _bll.CapNhat(User.LayMaTaiKhoan(), maTinDang, model);
        _cache.LamMoi();
        return Ok(tin);
    }

    /// <summary>[Môi giới] Gửi duyệt tin Nháp hoặc tin bị Trả lại (đã sửa xong).</summary>
    [Authorize(Roles = VaiTroModel.MoiGioi)]
    [HttpPost("{maTinDang:int}/gui-duyet")]
    public ActionResult<TinDangChiTietModel> GuiDuyet(int maTinDang)
    {
        var tin = _bll.GuiDuyet(User.LayMaTaiKhoan(), maTinDang);
        _cache.LamMoi();
        return Ok(tin);
    }

    /// <summary>[Admin] Phê duyệt tin Chờ duyệt. Có thể đổi tỷ lệ hoa hồng.</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpPost("{maTinDang:int}/duyet")]
    public ActionResult<TinDangChiTietModel> Duyet(int maTinDang, [FromBody] TinDangDuyetModel model)
    {
        var tin = _bll.Duyet(User.LayMaTaiKhoan(), maTinDang, model.TyLeHoaHong);
        _cache.LamMoi();
        return Ok(tin);
    }

    /// <summary>[Admin] Trả lại tin Chờ duyệt, bắt buộc nhập lý do.</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpPost("{maTinDang:int}/tra-lai")]
    public ActionResult<TinDangChiTietModel> TraLai(int maTinDang, [FromBody] LyDoModel model)
    {
        var tin = _bll.TraLai(User.LayMaTaiKhoan(), maTinDang, model.LyDo);
        _cache.LamMoi();
        return Ok(tin);
    }

    /// <summary>[Môi giới: tin của mình | Admin] Xóa mềm tin đăng.</summary>
    [Authorize(Roles = VaiTroModel.QuanTriHoacMoiGioi)]
    [HttpDelete("xoa-mem/{maTinDang:int}")]
    public IActionResult XoaMem(int maTinDang)
    {
        _bll.XoaMem(User.LayMaTaiKhoan(), maTinDang);
        _cache.LamMoi();
        return NoContent();
    }

    /// <summary>[Môi giới] Tải ảnh (JPG/PNG/WEBP, tối đa 5 MB) cho tin của mình.</summary>
    [Authorize(Roles = VaiTroModel.MoiGioi)]
    [HttpPost("{maTinDang:int}/them-anh")]
    [RequestSizeLimit(6 * 1024 * 1024)]
    public async Task<ActionResult<HinhAnhTinDangModel>> ThemAnh(
        int maTinDang, IFormFile tep, [FromForm] bool laAnhDaiDien, CancellationToken cancellationToken)
    {
        var maTaiKhoan = User.LayMaTaiKhoan();
        var duongDan = await _luuTru.LuuAnhTinDang(maTinDang, tep, cancellationToken);
        try
        {
            return Ok(_bll.ThemAnh(maTaiKhoan, maTinDang, duongDan, laAnhDaiDien));
        }
        catch
        {
            // Không ghi được vào CSDL (không phải tin của mình...) thì bỏ tệp vừa lưu.
            _luuTru.Xoa(duongDan);
            throw;
        }
    }

    /// <summary>[Môi giới] Gỡ ảnh khỏi tin của mình.</summary>
    [Authorize(Roles = VaiTroModel.MoiGioi)]
    [HttpDelete("{maTinDang:int}/xoa-anh/{maAnh:int}")]
    public IActionResult XoaAnh(int maTinDang, int maAnh)
    {
        _luuTru.Xoa(_bll.XoaAnh(User.LayMaTaiKhoan(), maTinDang, maAnh));
        return NoContent();
    }

    /// <summary>[Môi giới: tin của mình | Admin] Lịch sử tạo/sửa/duyệt tin (Audit log).</summary>
    [Authorize(Roles = VaiTroModel.QuanTriHoacMoiGioi)]
    [HttpGet("lich-su/{maTinDang:int}")]
    public ActionResult<List<LichSuTinDangModel>> LichSu(int maTinDang) =>
        Ok(_bll.LichSu(User.LayMaTaiKhoan(), maTinDang));
}
