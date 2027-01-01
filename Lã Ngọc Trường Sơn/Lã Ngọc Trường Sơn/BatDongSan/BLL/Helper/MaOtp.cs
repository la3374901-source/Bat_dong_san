using System.Security.Cryptography;
using System.Text;

namespace BLL.Helper;

public static class MaOtp
{
    public static string TaoMa() => RandomNumberGenerator.GetInt32(0, 1_000_000).ToString("D6");

    /// <summary>HMAC bằng khóa máy chủ: lộ CSDL cũng không dò ngược được mã 6 số.</summary>
    public static string Bam(string khoaBiMat, int maTaiKhoan, int maThamChieu, string ma) =>
        Convert.ToHexString(HMACSHA256.HashData(
            Encoding.UTF8.GetBytes(khoaBiMat), Encoding.UTF8.GetBytes($"{maTaiKhoan}:{maThamChieu}:{ma}")));

    public static string Sha256(string noiDung) => Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(noiDung)));
}
