using System.ComponentModel.DataAnnotations;

namespace Model;

public class DuAnModel
{
    public int MaDuAn { get; set; }
    public string KyHieuDuAn { get; set; } = "";
    public string TenDuAn { get; set; } = "";
    public string DiaChi { get; set; } = "";
    public string PhuongXa { get; set; } = "";
    public string? QuanHuyen { get; set; }
    public string TinhThanh { get; set; } = "";
    public string ChuDauTu { get; set; } = "";
    public int TongSoCan { get; set; }
    public string TrangThai { get; set; } = "";
    public DateTime NgayTao { get; set; }
}

public class DuAnChiTietModel : DuAnModel
{
    public int SoCanDaNhap { get; set; }
    public int SoCanConTrong { get; set; }
}

/// <summary>Các trường dùng chung khi thêm và sửa dự án.</summary>
public class DuAnCapNhatModel
{
    [Required(ErrorMessage = "Tên dự án không được để trống.")]
    [StringLength(200, ErrorMessage = "Tên dự án tối đa 200 ký tự.")]
    public string TenDuAn { get; set; } = "";

    [Required(ErrorMessage = "Địa chỉ không được để trống.")]
    [StringLength(255, ErrorMessage = "Địa chỉ tối đa 255 ký tự.")]
    public string DiaChi { get; set; } = "";

    [Required(ErrorMessage = "Phường/xã không được để trống.")]
    [StringLength(100)]
    public string PhuongXa { get; set; } = "";

    [StringLength(100)]
    public string? QuanHuyen { get; set; }

    [Required(ErrorMessage = "Tỉnh/thành không được để trống.")]
    [StringLength(100)]
    public string TinhThanh { get; set; } = "";

    [Required(ErrorMessage = "Chủ đầu tư không được để trống.")]
    [StringLength(150)]
    public string ChuDauTu { get; set; } = "";

    [Range(0, int.MaxValue, ErrorMessage = "Tổng số căn phải >= 0.")]
    public int TongSoCan { get; set; }

    [AllowedValues("Đang mở bán", "Sắp mở bán", "Hoàn thành",
        ErrorMessage = "Trạng thái phải là: Đang mở bán / Sắp mở bán / Hoàn thành.")]
    public string TrangThai { get; set; } = "Sắp mở bán";
}

public class DuAnThemModel : DuAnCapNhatModel
{
    [Required(ErrorMessage = "Mã dự án không được để trống.")]
    [RegularExpression(@"^[A-Za-z0-9_\-]{1,30}$", ErrorMessage = "Mã dự án không dấu, không khoảng trắng, tối đa 30 ký tự.")]
    public string KyHieuDuAn { get; set; } = "";
}

/// <summary>Tên thuộc tính trùng tên tham số của usp_DuAn_TimKiem.</summary>
public class DuAnTimKiemModel
{
    public string? TuKhoa { get => _tuKhoa; set => _tuKhoa = string.IsNullOrWhiteSpace(value) ? null : value; }
    private string? _tuKhoa;
    public string? TinhThanh { get => _tinhThanh; set => _tinhThanh = string.IsNullOrWhiteSpace(value) ? null : value; }
    private string? _tinhThanh;
    public string? PhuongXa { get => _phuongXa; set => _phuongXa = string.IsNullOrWhiteSpace(value) ? null : value; }
    private string? _phuongXa;
    public string? TrangThai { get => _trangThai; set => _trangThai = string.IsNullOrWhiteSpace(value) ? null : value; }
    private string? _trangThai;

    /// <summary>moi_nhat | ten</summary>
    public string SapXep { get; set; } = "moi_nhat";

    [Range(1, 1_000_000)]
    public int Trang { get; set; } = 1;

    [Range(1, 100, ErrorMessage = "Số dòng mỗi trang từ 1 đến 100.")]
    public int SoDong { get; set; } = 20;
}
