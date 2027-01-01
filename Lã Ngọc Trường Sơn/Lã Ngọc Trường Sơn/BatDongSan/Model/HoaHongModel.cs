namespace Model;

public class HoaHongTimKiemModel : LocPhanTrangModel
{
    private string? _trangThai;

    /// <summary>Chỉ Admin dùng được; môi giới luôn chỉ thấy của mình.</summary>
    public int? MaMoiGioi { get; set; }

    /// <summary>Chờ chi trả | Đã chi trả | Đã hủy</summary>
    public string? TrangThai { get => _trangThai; set => _trangThai = RongThanhNull(value); }

    public DateOnly? TuNgay { get; set; }
    public DateOnly? DenNgay { get; set; }
}

public class HoaHongModel
{
    public int MaHoaHong { get; set; }
    public int MaHopDong { get; set; }
    public string SoHopDong { get; set; } = "";
    public long TongGiaTri { get; set; }
    public int MaMoiGioi { get; set; }
    public string TenMoiGioi { get; set; } = "";
    public decimal TyLeHoaHong { get; set; }
    public long SoTienHoaHong { get; set; }
    public string TrangThai { get; set; } = "";
    public DateTime NgayTao { get; set; }
    public DateTime? NgayChiTra { get; set; }
}

public class HoaHongKetQuaModel : PhanTrangModel<HoaHongModel>
{
    /// <summary>Tổng hoa hồng của toàn bộ kết quả lọc, không chỉ trang hiện tại.</summary>
    public long TongHoaHong { get; set; }
}

public class DoanhThuCaNhanModel
{
    public int SoHopDongDaKy { get; set; }
    public long TongGiaTriHopDong { get; set; }
    public long TongHoaHong { get; set; }
    public long DaChiTra { get; set; }
    public long ChoChiTra { get; set; }
}
