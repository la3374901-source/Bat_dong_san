using System.ComponentModel.DataAnnotations;

namespace Model;

/// <summary>Khách hàng quan tâm một tin đã duyệt.</summary>
public class YeuCauGuiModel
{
    [Range(1, int.MaxValue, ErrorMessage = "Phải chọn tin đăng.")]
    public int MaTinDang { get; set; }

    [StringLength(1000, ErrorMessage = "Nội dung tối đa 1000 ký tự.")]
    public string? NoiDung { get; set; }
}

public class YeuCauTrangThaiModel
{
    [Required(ErrorMessage = "Phải chọn trạng thái.")]
    [AllowedValues("Đã liên hệ", "Đã đóng", ErrorMessage = "Trạng thái phải là: Đã liên hệ hoặc Đã đóng.")]
    public string TrangThai { get; set; } = "";
}

public class YeuCauTimKiemModel : LocPhanTrangModel
{
    private string? _trangThai;

    /// <summary>Mới | Đã liên hệ | Đã đóng</summary>
    public string? TrangThai { get => _trangThai; set => _trangThai = RongThanhNull(value); }
}

public class YeuCauModel
{
    public int MaYeuCau { get; set; }
    public int MaTinDang { get; set; }
    public string TieuDe { get; set; } = "";
    public int MaKhachHang { get; set; }
    public string TenKhachHang { get; set; } = "";
    public string SoDienThoai { get; set; } = "";
    public string TrangThaiKyc { get; set; } = "";
    public string? NoiDung { get; set; }
    public string TrangThai { get; set; } = "";
    public DateTime NgayTao { get; set; }
}
