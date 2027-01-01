using System.ComponentModel.DataAnnotations;

namespace Model;

public class BaoCaoLocModel
{
    [Required(ErrorMessage = "Phải nhập từ ngày (yyyy-MM-dd).")]
    public DateOnly? TuNgay { get; set; }

    [Required(ErrorMessage = "Phải nhập đến ngày (yyyy-MM-dd).")]
    public DateOnly? DenNgay { get; set; }
}

/// <summary>4 bảng kết quả của usp_BaoCao_TongQuan.</summary>
public class BaoCaoTongQuanModel
{
    public BaoCaoTongHopModel TongHop { get; set; } = new();
    public List<BaoCaoThangModel> TheoThang { get; set; } = new();
    public List<BaoCaoTrangThaiTinModel> TinTheoTrangThai { get; set; } = new();
    public List<BaoCaoMoiGioiModel> TheoMoiGioi { get; set; } = new();
}

public class BaoCaoTongHopModel
{
    public int SoTinDang { get; set; }
    public int SoHopDongDaKy { get; set; }
    public long GiaTriHopDong { get; set; }

    /// <summary>Tiền trước thuế của hóa đơn đã thanh toán.</summary>
    public long DoanhThu { get; set; }
    public long TongHoaHong { get; set; }
}

public class BaoCaoThangModel
{
    public DateTime Thang { get; set; }
    public int SoHopDong { get; set; }
    public long GiaTriHopDong { get; set; }
    public long DoanhThu { get; set; }
    public long HoaHong { get; set; }
}

public class BaoCaoTrangThaiTinModel
{
    public string TrangThai { get; set; } = "";
    public int SoLuong { get; set; }
}

public class BaoCaoMoiGioiModel
{
    public int MaMoiGioi { get; set; }
    public string HoTen { get; set; } = "";
    public int SoHopDong { get; set; }
    public long GiaTriHopDong { get; set; }
    public long HoaHong { get; set; }
}
