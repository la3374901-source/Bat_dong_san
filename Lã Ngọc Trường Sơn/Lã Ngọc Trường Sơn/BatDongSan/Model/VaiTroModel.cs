namespace Model;

/// <summary>Ký hiệu vai trò, trùng với cột VaiTro.KyHieuVaiTro.</summary>
public static class VaiTroModel
{
    public const string QuanTri = "QUAN_TRI";
    public const string MoiGioi = "MOI_GIOI";
    public const string KhachHang = "KHACH_HANG";

    // Dùng trong [Authorize(Roles = ...)] khi cho phép nhiều vai trò.
    public const string QuanTriHoacMoiGioi = QuanTri + "," + MoiGioi;
    public const string QuanTriHoacKhachHang = QuanTri + "," + KhachHang;
    public const string MoiGioiHoacKhachHang = MoiGioi + "," + KhachHang;
}
