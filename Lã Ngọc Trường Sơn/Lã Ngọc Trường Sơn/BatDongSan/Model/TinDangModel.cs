using System.ComponentModel.DataAnnotations;

namespace Model;

/// <summary>Một dòng trong danh sách tin đăng.</summary>
public class TinDangModel
{
    public int MaTinDang { get; set; }
    public int MaCanHo { get; set; }
    public string TieuDe { get; set; } = "";
    public string LoaiGiaoDich { get; set; } = "";
    public long GiaNiemYet { get; set; }
    public decimal? TyLeHoaHong { get; set; }
    public string TrangThai { get; set; } = "";
    public string? LyDoTraLai { get; set; }
    public DateTime NgayTao { get; set; }
    public DateTime? NgayDuyet { get; set; }
    public string MaSoCan { get; set; } = "";
    public string TenDuAn { get; set; } = "";
    public string TenMoiGioi { get; set; } = "";
}

public class TinDangChiTietModel : TinDangModel
{
    public int MaMoiGioi { get; set; }
    public string? MoTa { get; set; }
    public int Tang { get; set; }
    public decimal DienTich { get; set; }
    public int SoPhongNgu { get; set; }
    public int SoPhongTam { get; set; }
    public string TrangThaiCanHo { get; set; } = "";
    public string DiaChi { get; set; } = "";
    public string PhuongXa { get; set; } = "";
    public string TinhThanh { get; set; } = "";
    public string SdtMoiGioi { get; set; } = "";
    public List<HinhAnhTinDangModel> HinhAnh { get; set; } = new();
}

public class HinhAnhTinDangModel
{
    public int MaAnh { get; set; }
    public string DuongDanAnh { get; set; } = "";
    public bool LaAnhDaiDien { get; set; }
    public int ThuTuHienThi { get; set; }
}

/// <summary>Tỷ lệ hoa hồng không nhận từ môi giới: hệ thống lấy theo hồ sơ môi giới.</summary>
public class TinDangCapNhatModel
{
    [Required(ErrorMessage = "Tiêu đề không được để trống.")]
    [StringLength(255, ErrorMessage = "Tiêu đề tối đa 255 ký tự.")]
    public string TieuDe { get; set; } = "";

    [Required(ErrorMessage = "Phải chọn loại giao dịch.")]
    [AllowedValues("Bán", "Cho thuê", ErrorMessage = "Loại giao dịch phải là: Bán hoặc Cho thuê.")]
    public string LoaiGiaoDich { get; set; } = "";

    [Range(1L, long.MaxValue, ErrorMessage = "Giá niêm yết phải lớn hơn 0.")]
    public long GiaNiemYet { get; set; }

    public string? MoTa { get; set; }
}

public class TinDangThemModel : TinDangCapNhatModel
{
    [Range(1, int.MaxValue, ErrorMessage = "Phải chọn căn hộ.")]
    public int MaCanHo { get; set; }

    /// <summary>false: lưu Nháp. true: lưu và gửi Admin duyệt ngay (Chờ duyệt).</summary>
    public bool GuiDuyet { get; set; }
}

/// <summary>Tên thuộc tính trùng tên tham số của usp_TinDang_DanhSach.</summary>
public class TinDangTimKiemModel
{
    /// <summary>Nháp | Chờ duyệt | Đã duyệt | Trả lại | Đã giao dịch</summary>
    public string? TrangThai { get => _trangThai; set => _trangThai = string.IsNullOrWhiteSpace(value) ? null : value; }
    private string? _trangThai;

    public string? TuKhoa { get => _tuKhoa; set => _tuKhoa = string.IsNullOrWhiteSpace(value) ? null : value; }
    private string? _tuKhoa;

    [Range(1, 1_000_000)]
    public int Trang { get; set; } = 1;

    [Range(1, 100, ErrorMessage = "Số dòng mỗi trang từ 1 đến 100.")]
    public int SoDong { get; set; } = 20;
}

/// <summary>Admin duyệt tin; để tyLeHoaHong = null thì giữ tỷ lệ mặc định của môi giới.</summary>
public class TinDangDuyetModel
{
    [Range(0, 100, ErrorMessage = "Tỷ lệ hoa hồng từ 0 đến 100.")]
    public decimal? TyLeHoaHong { get; set; }
}

/// <summary>Bộ lọc màn hình tìm căn hộ của khách (chỉ tin Đã duyệt, căn còn trống).</summary>
public class TinCongKhaiTimKiemModel : LocPhanTrangModel
{
    private string? _tuKhoa;
    private string? _tinhThanh;
    private string? _phuongXa;
    private string? _loaiGiaoDich;

    public string? TuKhoa { get => _tuKhoa; set => _tuKhoa = RongThanhNull(value); }
    public string? TinhThanh { get => _tinhThanh; set => _tinhThanh = RongThanhNull(value); }
    public string? PhuongXa { get => _phuongXa; set => _phuongXa = RongThanhNull(value); }
    public int? MaDuAn { get; set; }

    /// <summary>Bán | Cho thuê</summary>
    public string? LoaiGiaoDich { get => _loaiGiaoDich; set => _loaiGiaoDich = RongThanhNull(value); }

    public long? GiaTu { get; set; }
    public long? GiaDen { get; set; }
    public decimal? DienTichTu { get; set; }
    public decimal? DienTichDen { get; set; }
    public int? SoPhongNgu { get; set; }

    /// <summary>moi_nhat | gia_tang | gia_giam | dien_tich_tang | dien_tich_giam</summary>
    public string SapXep { get; set; } = "moi_nhat";
}

public class TinCongKhaiModel
{
    public int MaTinDang { get; set; }
    public int MaCanHo { get; set; }
    public string TieuDe { get; set; } = "";
    public string LoaiGiaoDich { get; set; } = "";
    public long GiaNiemYet { get; set; }
    public string MaSoCan { get; set; } = "";
    public int Tang { get; set; }
    public decimal DienTich { get; set; }
    public int SoPhongNgu { get; set; }
    public int SoPhongTam { get; set; }
    public string TenDuAn { get; set; } = "";
    public string PhuongXa { get; set; } = "";
    public string TinhThanh { get; set; } = "";
    public string? AnhDaiDien { get; set; }
    public DateTime? NgayDuyet { get; set; }
}

public class LichSuTinDangModel
{
    public string HanhDong { get; set; } = "";
    public string? GiaTriCu { get; set; }
    public string? GiaTriMoi { get; set; }
    public DateTime NgayTao { get; set; }
    public string? NguoiThucHien { get; set; }
}
