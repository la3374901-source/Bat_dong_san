using API.Helpers;
using BLL;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Model;

namespace API.Controllers;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public sealed class CanHoController : ControllerBase
{
    private readonly ICanHoBLL _bll;
    private readonly BoNhoDemDanhMuc _cache;

    public CanHoController(ICanHoBLL bll, BoNhoDemDanhMuc cache)
    {
        _bll = bll;
        _cache = cache;
    }

    /// <summary>[Tất cả] Tìm căn hộ theo vị trí, lọc giá/diện tích/trạng thái, sắp xếp, phân trang.</summary>
    [HttpPost("tim-kiem")]
    public ActionResult<PhanTrangModel<CanHoModel>> TimKiem([FromBody] CanHoTimKiemModel model) =>
        Ok(_cache.LayHoacTao("canho-tim", model, () => _bll.TimKiem(model)));

    /// <summary>[Tất cả] Chi tiết căn hộ.</summary>
    [HttpGet("chi-tiet/{maCanHo:int}")]
    public ActionResult<CanHoChiTietModel> LayChiTiet(int maCanHo) =>
        Ok(_cache.LayHoacTao("canho-ct", maCanHo, () => _bll.LayChiTiet(maCanHo)));

    /// <summary>[Admin] Thêm căn hộ vào dự án. Mã căn không trùng trong dự án.</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpPost("them")]
    public ActionResult<CanHoChiTietModel> Them([FromBody] CanHoThemModel model)
    {
        var canHo = _bll.Them(User.LayMaTaiKhoan(), model);
        _cache.LamMoi();
        return CreatedAtAction(nameof(LayChiTiet), new { maCanHo = canHo.MaCanHo }, canHo);
    }

    /// <summary>[Admin] Sửa căn hộ (ghi Audit log giá trị cũ/mới).</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpPut("cap-nhat/{maCanHo:int}")]
    public ActionResult<CanHoChiTietModel> CapNhat(int maCanHo, [FromBody] CanHoCapNhatModel model)
    {
        var canHo = _bll.CapNhat(User.LayMaTaiKhoan(), maCanHo, model);
        _cache.LamMoi();
        return Ok(canHo);
    }

    /// <summary>[Admin] Xóa mềm căn hộ. Bị chặn nếu đang giao dịch / có tin hiệu lực.</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpDelete("xoa-mem/{maCanHo:int}")]
    public IActionResult XoaMem(int maCanHo)
    {
        _bll.XoaMem(User.LayMaTaiKhoan(), maCanHo);
        _cache.LamMoi();
        return NoContent();
    }

    /// <summary>[Admin] Nhập căn hộ từ CSV. Cột: KyHieuDuAn, MaSoCan, Tang, DienTich, GiaBan, GiaChoThue, SoPhongNgu, SoPhongTam.</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpPost("nhap-csv")]
    [RequestSizeLimit(2 * 1024 * 1024)]
    public ActionResult<KetQuaNhapModel> NhapCsv(IFormFile tep)
    {
        using var stream = tep.OpenReadStream();
        var ketQua = _bll.NhapCsv(User.LayMaTaiKhoan(), stream);
        if (ketQua.DanhSachLoi.Count > 0) return BadRequest(ketQua);
        _cache.LamMoi();
        return Ok(ketQua);
    }

    /// <summary>[Admin] Xuất danh sách căn hộ (theo bộ lọc) ra CSV.</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpPost("xuat-csv")]
    public IActionResult XuatCsv([FromBody] CanHoTimKiemModel model) =>
        File(_bll.XuatCsv(model), "text/csv; charset=utf-8", "can-ho.csv");
}
