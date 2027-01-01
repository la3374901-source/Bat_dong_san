using API.Helpers;
using BLL;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Model;

namespace API.Controllers;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public sealed class DuAnController : ControllerBase
{
    private readonly IDuAnBLL _bll;
    private readonly BoNhoDemDanhMuc _cache;

    public DuAnController(IDuAnBLL bll, BoNhoDemDanhMuc cache)
    {
        _bll = bll;
        _cache = cache;
    }

    /// <summary>[Tất cả] Tìm kiếm dự án theo vị trí, sắp xếp, phân trang.</summary>
    [HttpPost("tim-kiem")]
    public ActionResult<PhanTrangModel<DuAnModel>> TimKiem([FromBody] DuAnTimKiemModel model) =>
        Ok(_cache.LayHoacTao("duan-tim", model, () => _bll.TimKiem(model)));

    /// <summary>[Tất cả] Chi tiết dự án, kèm số căn đã nhập và còn trống.</summary>
    [HttpGet("chi-tiet/{maDuAn:int}")]
    public ActionResult<DuAnChiTietModel> LayChiTiet(int maDuAn) =>
        Ok(_cache.LayHoacTao("duan-ct", maDuAn, () => _bll.LayChiTiet(maDuAn)));

    /// <summary>[Admin] Khởi tạo dự án.</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpPost("them")]
    public ActionResult<DuAnChiTietModel> Them([FromBody] DuAnThemModel model)
    {
        var duAn = _bll.Them(User.LayMaTaiKhoan(), model);
        _cache.LamMoi();
        return CreatedAtAction(nameof(LayChiTiet), new { maDuAn = duAn.MaDuAn }, duAn);
    }

    /// <summary>[Admin] Sửa dự án (ghi Audit log giá trị cũ/mới).</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpPut("cap-nhat/{maDuAn:int}")]
    public ActionResult<DuAnChiTietModel> CapNhat(int maDuAn, [FromBody] DuAnCapNhatModel model)
    {
        var duAn = _bll.CapNhat(User.LayMaTaiKhoan(), maDuAn, model);
        _cache.LamMoi();
        return Ok(duAn);
    }

    /// <summary>[Admin] Xóa mềm dự án. Bị chặn nếu còn căn đang giao dịch / có tin hiệu lực.</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpDelete("xoa-mem/{maDuAn:int}")]
    public IActionResult XoaMem(int maDuAn)
    {
        _bll.XoaMem(User.LayMaTaiKhoan(), maDuAn);
        _cache.LamMoi();
        return NoContent();
    }

    /// <summary>[Admin] Nhập dự án từ CSV. Cột: KyHieuDuAn, TenDuAn, DiaChi, PhuongXa, TinhThanh, ChuDauTu, TongSoCan.</summary>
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

    /// <summary>[Admin] Xuất danh sách dự án (theo bộ lọc) ra CSV.</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpPost("xuat-csv")]
    public IActionResult XuatCsv([FromBody] DuAnTimKiemModel model) =>
        File(_bll.XuatCsv(model), "text/csv; charset=utf-8", "du-an.csv");
}
