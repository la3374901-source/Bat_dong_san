using System.ComponentModel.DataAnnotations;

namespace Model;

/// <summary>Phần điều khoản dùng chung khi lập và khi sửa hợp đồng.</summary>
public class HopDongDieuKhoanModel
{
    /// <summary>
    /// Nội dung điều khoản. Dùng được các chỗ trống {{TenKhachHang}}, {{MaSoCan}}, {{TenDuAn}},
    /// {{TongGiaTri}}, {{NgayBatDau}}, {{NgayKetThuc}}: hệ thống tự điền.
    /// </summary>
    public string? NoiDung { get; set; }

    /// <summary>Để null: hợp đồng mới lấy theo giá tin (thuê = giá tháng x số tháng), hợp đồng cũ giữ nguyên.</summary>
    [Range(1L, long.MaxValue, ErrorMessage = "Tổng giá trị phải lớn hơn 0.")]
    public long? TongGiaTri { get; set; }

    public DateOnly? NgayBatDau { get; set; }

    /// <summary>Chỉ dùng cho hợp đồng cho thuê.</summary>
    public DateOnly? NgayKetThuc { get; set; }
}

public class HopDongTaoModel : HopDongDieuKhoanModel
{
    [Range(1, int.MaxValue, ErrorMessage = "Phải chọn tin đăng.")]
    public int MaTinDang { get; set; }

    [Required(ErrorMessage = "Phải nhập email khách hàng.")]
    public string EmailKhachHang { get; set; } = "";

    /// <summary>Mẫu hợp đồng; chỉ dùng khi noiDung để trống. Null: lấy mẫu đúng loại giao dịch.</summary>
    public int? MaMau { get; set; }
}

public class HopDongKyModel
{
    /// <summary>Phiên bản khách đang đọc (phienBanHienTai).</summary>
    [Range(1, int.MaxValue, ErrorMessage = "Thiếu số phiên bản.")]
    public int SoPhienBan { get; set; }

    [Required(ErrorMessage = "Thiếu mã OTP.")]
    [RegularExpression(@"^\d{6}$", ErrorMessage = "Mã OTP gồm 6 chữ số.")]
    public string MaOtp { get; set; } = "";

    [AllowedValues(true, ErrorMessage = "Phải đồng ý với điều khoản hợp đồng (dongY = true).")]
    public bool DongY { get; set; }
}

public class OtpKetQuaModel
{
    public string ThongBao { get; set; } = "";
    public int HieuLucPhut { get; set; }

    /// <summary>Chỉ có khi bật Otp:TraVeTrongPhanHoi (môi trường phát triển, chưa có email/SMS).</summary>
    public string? MaOtp { get; set; }
}

public class HopDongTimKiemModel : LocPhanTrangModel
{
    private string? _trangThai;
    private string? _tuKhoa;

    /// <summary>Nháp | Chờ ký | Đã ký | Đã hủy | Đã thanh lý</summary>
    public string? TrangThai { get => _trangThai; set => _trangThai = RongThanhNull(value); }

    /// <summary>Số hợp đồng, tên khách hoặc mã căn.</summary>
    public string? TuKhoa { get => _tuKhoa; set => _tuKhoa = RongThanhNull(value); }
}

public class MauHopDongModel
{
    public int MaMau { get; set; }
    public string TenMau { get; set; } = "";
    public string LoaiHopDong { get; set; } = "";
    public string NoiDung { get; set; } = "";
}

public class HopDongModel
{
    public int MaHopDong { get; set; }
    public string SoHopDong { get; set; } = "";
    public string LoaiHopDong { get; set; } = "";
    public long TongGiaTri { get; set; }
    public string TrangThai { get; set; } = "";
    public int PhienBanHienTai { get; set; }
    public DateTime NgayTao { get; set; }
    public DateTime? NgayKy { get; set; }
    public DateTime? NgayBatDau { get; set; }
    public DateTime? NgayKetThuc { get; set; }
    public string? DuongDanPdf { get; set; }
    public string MaSoCan { get; set; } = "";
    public string TenDuAn { get; set; } = "";
    public string TenKhachHang { get; set; } = "";
}

public class HopDongChiTietModel : HopDongModel
{
    public int MaTinDang { get; set; }
    public int MaCanHo { get; set; }
    public int MaKhachHang { get; set; }
    public int MaMoiGioi { get; set; }
    public string TenMoiGioi { get; set; } = "";
    public string? LyDoHuy { get; set; }

    /// <summary>Nội dung của phiên bản hiện hành.</summary>
    public string NoiDungBanChup { get; set; } = "";
}

public class PhienBanHopDongModel
{
    public int SoPhienBan { get; set; }
    public string NoiDungBanChup { get; set; } = "";
    public string? DuongDanPdf { get; set; }
    public DateTime NgayTao { get; set; }
    public string NguoiTao { get; set; } = "";
}
