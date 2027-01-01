using System.Security.Claims;
using BLL.Helper;

namespace API.Helpers;

public static class NguoiDungExtensions
{
    /// <summary>Mã tài khoản đang đăng nhập, luôn lấy từ JWT chứ không nhận từ client.</summary>
    public static int LayMaTaiKhoan(this ClaimsPrincipal user) =>
        int.TryParse(user.FindFirstValue("sub"), out var ma)
            ? ma
            : throw new NghiepVuException(401, "Token không hợp lệ.");
}
