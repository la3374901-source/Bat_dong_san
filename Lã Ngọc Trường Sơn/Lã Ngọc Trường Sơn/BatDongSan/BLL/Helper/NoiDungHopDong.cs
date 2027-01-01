using System.Globalization;
using System.Text.RegularExpressions;

namespace BLL.Helper;

/// <summary>Điền các chỗ trống {{...}} trong mẫu hợp đồng.</summary>
public static class NoiDungHopDong
{
    private static readonly CultureInfo VietNam = CultureInfo.GetCultureInfo("vi-VN");

    public static string DienThongTin(string noiDung, string tenKhachHang, string maSoCan, string tenDuAn,
        long tongGiaTri, DateOnly? ngayBatDau, DateOnly? ngayKetThuc)
    {
        var ketQua = noiDung
            .Replace("{{TenKhachHang}}", tenKhachHang)
            .Replace("{{MaSoCan}}", maSoCan)
            .Replace("{{TenDuAn}}", tenDuAn)
            .Replace("{{TongGiaTri}}", tongGiaTri.ToString("N0", VietNam))
            .Replace("{{NgayBatDau}}", ngayBatDau?.ToString("dd/MM/yyyy") ?? "……")
            .Replace("{{NgayKetThuc}}", ngayKetThuc?.ToString("dd/MM/yyyy") ?? "……");

        var conThieu = Regex.Match(ketQua, @"\{\{\w*\}\}");
        if (conThieu.Success)
        {
            throw new ArgumentException($"Nội dung có chỗ trống không nhận diện được: {conThieu.Value}");
        }
        return ketQua;
    }
}
