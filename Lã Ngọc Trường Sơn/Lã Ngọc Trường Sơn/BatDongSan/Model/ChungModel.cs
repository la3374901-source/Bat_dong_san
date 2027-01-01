using System.ComponentModel.DataAnnotations;

namespace Model;

/// <summary>Lớp cha cho các bộ lọc có phân trang.</summary>
public class LocPhanTrangModel
{
    [Range(1, 1_000_000)]
    public int Trang { get; set; } = 1;

    [Range(1, 100, ErrorMessage = "Số dòng mỗi trang từ 1 đến 100.")]
    public int SoDong { get; set; } = 20;

    /// <summary>Chuỗi rỗng nghĩa là không lọc, thủ tục SQL chỉ hiểu NULL.</summary>
    protected static string? RongThanhNull(string? giaTri) => string.IsNullOrWhiteSpace(giaTri) ? null : giaTri.Trim();
}

/// <summary>Dùng cho các thao tác bắt buộc ghi lý do: trả lại tin, từ chối KYC, hủy hợp đồng / hóa đơn.</summary>
public class LyDoModel
{
    [Required(ErrorMessage = "Bắt buộc nhập lý do.")]
    [StringLength(500, ErrorMessage = "Lý do tối đa 500 ký tự.")]
    public string LyDo { get; set; } = "";
}

/// <summary>Khoảng thời gian (yyyy-MM-dd); để null là không giới hạn.</summary>
public class KhoangNgayModel
{
    public DateOnly? TuNgay { get; set; }
    public DateOnly? DenNgay { get; set; }
}
