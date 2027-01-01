using System.ComponentModel.DataAnnotations;

namespace Model;

public class CanHoModel
{
    public int MaCanHo { get; set; }
    public int MaDuAn { get; set; }
    public string MaSoCan { get; set; } = "";
    public int Tang { get; set; }
    public decimal DienTich { get; set; }
    public int SoPhongNgu { get; set; }
    public int SoPhongTam { get; set; }
    public long? GiaBan { get; set; }
    public long? GiaChoThue { get; set; }
    public string TrangThai { get; set; } = "";
    public DateTime NgayTao { get; set; }

    // Thông tin dự án kèm theo
    public string KyHieuDuAn { get; set; } = "";
    public string TenDuAn { get; set; } = "";
    public string PhuongXa { get; set; } = "";
    public string TinhThanh { get; set; } = "";
}

public class CanHoChiTietModel : CanHoModel
{
    public string DiaChi { get; set; } = "";
    public string ChuDauTu { get; set; } = "";
    public List<HinhAnhCanHoModel> HinhAnh { get; set; } = new();
}

public class HinhAnhCanHoModel
{
    public int MaAnh { get; set; }
    public string DuongDanAnh { get; set; } = "";
    public int ThuTuHienThi { get; set; }
}

public class CanHoCapNhatModel
{
    [Range(1, 500, ErrorMessage = "Tầng phải từ 1 đến 500.")]
    public int Tang { get; set; }

    [Range(typeof(decimal), "0.01", "99999999", ParseLimitsInInvariantCulture = true,
        ErrorMessage = "Diện tích phải lớn hơn 0.")]
    public decimal DienTich { get; set; }

    [Range(0, 50)]
    public int SoPhongNgu { get; set; } = 1;

    [Range(0, 50)]
    public int SoPhongTam { get; set; } = 1;

    /// <summary>Để trống nếu căn chỉ cho thuê.</summary>
    [Range(1L, long.MaxValue, ErrorMessage = "Giá bán phải lớn hơn 0.")]
    public long? GiaBan { get; set; }

    /// <summary>Giá thuê theo tháng.</summary>
    [Range(1L, long.MaxValue, ErrorMessage = "Giá cho thuê phải lớn hơn 0.")]
    public long? GiaChoThue { get; set; }
}

public class CanHoThemModel : CanHoCapNhatModel
{
    [Range(1, int.MaxValue, ErrorMessage = "Phải chọn dự án.")]
    public int MaDuAn { get; set; }

    [Required(ErrorMessage = "Mã căn không được để trống.")]
    [RegularExpression(@"^[A-Za-z0-9_\-\.]{1,30}$", ErrorMessage = "Mã căn không dấu, không khoảng trắng, tối đa 30 ký tự.")]
    public string MaSoCan { get; set; } = "";
}

/// <summary>Tên thuộc tính trùng tên tham số của usp_CanHo_TimKiem.</summary>
public class CanHoTimKiemModel
{
    public string? TuKhoa { get => _tuKhoa; set => _tuKhoa = string.IsNullOrWhiteSpace(value) ? null : value; }
    private string? _tuKhoa;
    public int? MaDuAn { get; set; }
    public string? TinhThanh { get => _tinhThanh; set => _tinhThanh = string.IsNullOrWhiteSpace(value) ? null : value; }
    private string? _tinhThanh;
    public string? PhuongXa { get => _phuongXa; set => _phuongXa = string.IsNullOrWhiteSpace(value) ? null : value; }
    private string? _phuongXa;

    /// <summary>Bán: lọc theo giá bán. Cho thuê: lọc theo giá thuê.</summary>
    public string LoaiGiaoDich { get; set; } = "Bán";

    public long? GiaTu { get; set; }
    public long? GiaDen { get; set; }
    public decimal? DienTichTu { get; set; }
    public decimal? DienTichDen { get; set; }
    public int? SoPhongNgu { get; set; }

    /// <summary>Còn trống | Đang giao dịch | Đã bán | Đã thuê</summary>
    public string? TrangThai { get => _trangThai; set => _trangThai = string.IsNullOrWhiteSpace(value) ? null : value; }
    private string? _trangThai;

    /// <summary>moi_nhat | gia_tang | gia_giam | dien_tich_tang | dien_tich_giam</summary>
    public string SapXep { get; set; } = "moi_nhat";

    [Range(1, 1_000_000)]
    public int Trang { get; set; } = 1;

    [Range(1, 100, ErrorMessage = "Số dòng mỗi trang từ 1 đến 100.")]
    public int SoDong { get; set; } = 20;
}
