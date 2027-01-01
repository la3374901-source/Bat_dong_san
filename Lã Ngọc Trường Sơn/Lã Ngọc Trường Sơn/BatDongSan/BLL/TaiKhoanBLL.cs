using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using BLL.Helper;
using DAL;
using Microsoft.AspNetCore.Identity;
using Microsoft.Extensions.Configuration;
using Microsoft.IdentityModel.Tokens;
using Model;

namespace BLL;

public class TaiKhoanBLL : ITaiKhoanBLL
{
    private readonly ITaiKhoanDAL _dal;
    private readonly IConfiguration _configuration;
    private readonly PasswordHasher<TaiKhoanModel> _hasher = new();

    public TaiKhoanBLL(ITaiKhoanDAL dal, IConfiguration configuration)
    {
        _dal = dal;
        _configuration = configuration;
    }

    public DangNhapKetQuaModel DangNhap(DangNhapModel model)
    {
        var taiKhoan = _dal.LayTheoEmail(model.Email.Trim());

        // Cùng một thông báo cho email sai và mật khẩu sai để không lộ email nào đã đăng ký.
        if (taiKhoan is null ||
            _hasher.VerifyHashedPassword(taiKhoan, taiKhoan.MatKhauBam, model.MatKhau) == PasswordVerificationResult.Failed)
        {
            throw new NghiepVuException(401, "Email hoặc mật khẩu không đúng.");
        }

        if (!taiKhoan.TrangThaiHoatDong)
        {
            throw new NghiepVuException(401, "Tài khoản đã bị khóa.");
        }

        var secret = _configuration["AppSettings:Secret"]
            ?? throw new InvalidOperationException("Chưa cấu hình AppSettings:Secret.");
        var soPhut = _configuration.GetValue("AppSettings:TokenHetHanPhut", 480);
        var hetHan = DateTime.UtcNow.AddMinutes(soPhut);

        var token = new JwtSecurityToken(
            claims: new[]
            {
                new Claim("sub", taiKhoan.MaTaiKhoan.ToString()),
                new Claim("name", taiKhoan.HoTen),
                new Claim("role", taiKhoan.KyHieuVaiTro)
            },
            expires: hetHan,
            signingCredentials: new SigningCredentials(
                new SymmetricSecurityKey(Encoding.UTF8.GetBytes(secret)),
                SecurityAlgorithms.HmacSha256));

        return new DangNhapKetQuaModel
        {
            Token = new JwtSecurityTokenHandler().WriteToken(token),
            HetHanLuc = hetHan,
            MaTaiKhoan = taiKhoan.MaTaiKhoan,
            HoTen = taiKhoan.HoTen,
            VaiTro = taiKhoan.KyHieuVaiTro,
            MaMoiGioi = taiKhoan.MaMoiGioi,
            MaKhachHang = taiKhoan.MaKhachHang
        };
    }
}
