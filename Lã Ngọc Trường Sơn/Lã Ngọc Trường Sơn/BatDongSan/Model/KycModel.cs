using System.ComponentModel.DataAnnotations;

namespace Model;

/// <summary>Phần chữ của biểu mẫu nộp KYC; ảnh đi kèm trong multipart/form-data.</summary>
public class KycNopModel
{
    [Required(ErrorMessage = "Bắt buộc nhập số giấy tờ.")]
    [RegularExpression("^[A-Za-z0-9]{8,20}$", ErrorMessage = "Số giấy tờ gồm 8-20 chữ số / chữ cái, không dấu cách.")]
    public string SoCccd { get; set; } = "";

    [Required(ErrorMessage = "Phải chọn loại giấy tờ.")]
    [AllowedValues("CCCD", "Hộ chiếu", ErrorMessage = "Loại giấy tờ phải là: CCCD hoặc Hộ chiếu.")]
    public string LoaiGiayTo { get; set; } = "CCCD";
}

public class KycTimKiemModel : LocPhanTrangModel
{
    private string? _trangThai = "Chờ duyệt";

    /// <summary>Chờ duyệt | Đã xác minh | Từ chối; để rỗng là tất cả.</summary>
    public string? TrangThai { get => _trangThai; set => _trangThai = RongThanhNull(value); }
}

/// <summary>Lịch sử hồ sơ của chính khách hàng.</summary>
public class KycCuaToiModel
{
    public int MaHoSoKyc { get; set; }
    public string LoaiGiayTo { get; set; } = "";
    public string TrangThai { get; set; } = "";
    public string? LyDoTuChoi { get; set; }
    public DateTime NgayNop { get; set; }
    public DateTime? NgayDuyet { get; set; }
}

public class KycModel
{
    public int MaHoSoKyc { get; set; }
    public int MaKhachHang { get; set; }
    public string HoTen { get; set; } = "";
    public string Email { get; set; } = "";
    public string LoaiGiayTo { get; set; } = "";
    public string TrangThai { get; set; } = "";
    public DateTime NgayNop { get; set; }
    public DateTime? NgayDuyet { get; set; }
}

public class KycChiTietModel : KycModel
{
    public string SoDienThoai { get; set; } = "";
    public string? SoCccd { get; set; }
    public DateTime? NgaySinh { get; set; }
    public string? DiaChi { get; set; }
    public string? LyDoTuChoi { get; set; }

    /// <summary>Đường dẫn nội bộ; xem ảnh qua GET api/Kyc/{ma}/anh/{loai}.</summary>
    public string AnhMatTruoc { get; set; } = "";
    public string AnhMatSau { get; set; } = "";
    public string? AnhChanDung { get; set; }
}
