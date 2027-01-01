using System.ComponentModel.DataAnnotations;

namespace Model;

public class HoaDonCapNhatModel
{
    [Required(ErrorMessage = "Phải nhập đợt thanh toán.")]
    [StringLength(50, ErrorMessage = "Đợt thanh toán tối đa 50 ký tự.")]
    public string DotThanhToan { get; set; } = "Đợt 1";

    [Range(0L, long.MaxValue, ErrorMessage = "Tiền trước thuế không được âm.")]
    public long TienTruocThue { get; set; }

    [Range(0L, long.MaxValue, ErrorMessage = "Tiền thuế không được âm.")]
    public long TienThue { get; set; }
}

public class HoaDonLapModel : HoaDonCapNhatModel
{
    [Range(1, int.MaxValue, ErrorMessage = "Phải chọn hợp đồng.")]
    public int MaHopDong { get; set; }
}

public class HoaDonTimKiemModel : LocPhanTrangModel
{
    private string? _trangThai;
    private string? _tuKhoa;

    /// <summary>Chưa thanh toán | Đã thanh toán | Đã hủy</summary>
    public string? TrangThai { get => _trangThai; set => _trangThai = RongThanhNull(value); }

    public int? MaHopDong { get; set; }

    /// <summary>Số hóa đơn hoặc số hợp đồng.</summary>
    public string? TuKhoa { get => _tuKhoa; set => _tuKhoa = RongThanhNull(value); }
}

public class HoaDonModel
{
    public int MaHoaDon { get; set; }
    public string SoHoaDon { get; set; } = "";
    public int MaHopDong { get; set; }
    public string SoHopDong { get; set; } = "";
    public string DotThanhToan { get; set; } = "";
    public long TienTruocThue { get; set; }
    public long TienThue { get; set; }
    public long TongTien { get; set; }
    public string TrangThai { get; set; } = "";
    public DateTime NgayTao { get; set; }
    public DateTime? NgayThanhToan { get; set; }
}

public class HoaDonChiTietModel : HoaDonModel
{
    public string? LyDoHuy { get; set; }
    public string LoaiHopDong { get; set; } = "";
    public long TongGiaTri { get; set; }
    public string TenKhachHang { get; set; } = "";
    public string Email { get; set; } = "";
    public string SoDienThoai { get; set; } = "";
    public string? DiaChi { get; set; }
}
