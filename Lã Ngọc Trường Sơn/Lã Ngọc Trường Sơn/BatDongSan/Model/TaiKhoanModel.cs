using System.ComponentModel.DataAnnotations;

namespace Model;

public class TaiKhoanModel
{
    public int MaTaiKhoan { get; set; }
    public string Email { get; set; } = "";
    public string MatKhauBam { get; set; } = "";
    public string HoTen { get; set; } = "";
    public string SoDienThoai { get; set; } = "";
    public string KyHieuVaiTro { get; set; } = "";
    public bool TrangThaiHoatDong { get; set; }
    public int? MaMoiGioi { get; set; }
    public int? MaKhachHang { get; set; }
}

public class DangNhapModel
{
    [Required(ErrorMessage = "Email không được để trống.")]
    public string Email { get; set; } = "";

    [Required(ErrorMessage = "Mật khẩu không được để trống.")]
    public string MatKhau { get; set; } = "";
}

public class DangNhapKetQuaModel
{
    public string Token { get; set; } = "";
    public DateTime HetHanLuc { get; set; }
    public int MaTaiKhoan { get; set; }
    public string HoTen { get; set; } = "";
    public string VaiTro { get; set; } = "";
    public int? MaMoiGioi { get; set; }
    public int? MaKhachHang { get; set; }
}
