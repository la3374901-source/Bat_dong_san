using API.Helpers;
using BLL;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Model;

namespace API.Controllers;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public sealed class KycController : ControllerBase
{
    private readonly IKycBLL _bll;
    private readonly LuuTruTep _luuTru;

    public KycController(IKycBLL bll, LuuTruTep luuTru)
    {
        _bll = bll;
        _luuTru = luuTru;
    }

    /// <summary>[Khách hàng] Nộp hồ sơ: ảnh mặt trước, mặt sau, chân dung (tùy chọn). JPG/PNG/WEBP, mỗi ảnh tối đa 5 MB.</summary>
    [Authorize(Roles = VaiTroModel.KhachHang)]
    [HttpPost("nop")]
    [RequestSizeLimit(16 * 1024 * 1024)]
    public async Task<IActionResult> Nop([FromForm] KycNopModel model, IFormFile anhMatTruoc, IFormFile anhMatSau,
        IFormFile? anhChanDung, CancellationToken cancellationToken)
    {
        var maTaiKhoan = User.LayMaTaiKhoan();
        var daLuu = new List<string>();
        try
        {
            daLuu.Add(await _luuTru.LuuAnhKyc(maTaiKhoan, anhMatTruoc, cancellationToken));
            daLuu.Add(await _luuTru.LuuAnhKyc(maTaiKhoan, anhMatSau, cancellationToken));
            string? chanDung = null;
            if (anhChanDung is not null)
            {
                chanDung = await _luuTru.LuuAnhKyc(maTaiKhoan, anhChanDung, cancellationToken);
                daLuu.Add(chanDung);
            }
            return Ok(new { MaHoSoKyc = _bll.Nop(maTaiKhoan, model, daLuu[0], daLuu[1], chanDung) });
        }
        catch
        {
            // Không ghi được hồ sơ (đang chờ duyệt, trùng số giấy tờ...) thì bỏ các ảnh vừa lưu.
            daLuu.ForEach(_luuTru.Xoa);
            throw;
        }
    }

    /// <summary>[Khách hàng] Các hồ sơ mình đã nộp và kết quả.</summary>
    [Authorize(Roles = VaiTroModel.KhachHang)]
    [HttpGet("cua-toi")]
    public ActionResult<List<KycCuaToiModel>> CuaToi() => Ok(_bll.CuaToi(User.LayMaTaiKhoan()));

    /// <summary>[Admin] Danh sách hồ sơ, mặc định là Chờ duyệt.</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpPost("danh-sach")]
    public ActionResult<PhanTrangModel<KycModel>> DanhSach([FromBody] KycTimKiemModel model) =>
        Ok(_bll.DanhSach(User.LayMaTaiKhoan(), model));

    /// <summary>[Admin | Khách hàng: hồ sơ của mình] Chi tiết hồ sơ.</summary>
    [Authorize(Roles = VaiTroModel.QuanTriHoacKhachHang)]
    [HttpGet("chi-tiet/{maHoSoKyc:int}")]
    public ActionResult<KycChiTietModel> LayChiTiet(int maHoSoKyc) =>
        Ok(_bll.LayChiTiet(User.LayMaTaiKhoan(), maHoSoKyc));

    /// <summary>[Admin | Khách hàng: hồ sơ của mình] Xem ảnh. loai: mat-truoc, mat-sau, chan-dung.</summary>
    [Authorize(Roles = VaiTroModel.QuanTriHoacKhachHang)]
    [HttpGet("{maHoSoKyc:int}/anh/{loai}")]
    public IActionResult Anh(int maHoSoKyc, string loai)
    {
        var hoSo = _bll.LayChiTiet(User.LayMaTaiKhoan(), maHoSoKyc);
        var duongDan = loai switch
        {
            "mat-truoc" => hoSo.AnhMatTruoc,
            "mat-sau" => hoSo.AnhMatSau,
            "chan-dung" => hoSo.AnhChanDung,
            _ => throw new ArgumentException("Loại ảnh phải là: mat-truoc, mat-sau hoặc chan-dung.")
        };
        var tep = _luuTru.TimTepRiengTu(duongDan)
            ?? throw new KeyNotFoundException("Hồ sơ không có tệp ảnh này (dữ liệu mẫu không kèm ảnh).");
        var kieu = Path.GetExtension(tep) switch { ".png" => "image/png", ".webp" => "image/webp", _ => "image/jpeg" };
        return PhysicalFile(tep, kieu);
    }

    /// <summary>[Admin] Xác minh hồ sơ: khách được phép ký hợp đồng.</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpPost("{maHoSoKyc:int}/duyet")]
    public ActionResult<KycChiTietModel> Duyet(int maHoSoKyc) =>
        Ok(_bll.Duyet(User.LayMaTaiKhoan(), maHoSoKyc, true, null));

    /// <summary>[Admin] Từ chối hồ sơ kèm lý do; khách được nộp lại.</summary>
    [Authorize(Roles = VaiTroModel.QuanTri)]
    [HttpPost("{maHoSoKyc:int}/tu-choi")]
    public ActionResult<KycChiTietModel> TuChoi(int maHoSoKyc, [FromBody] LyDoModel model) =>
        Ok(_bll.Duyet(User.LayMaTaiKhoan(), maHoSoKyc, false, model.LyDo));
}
