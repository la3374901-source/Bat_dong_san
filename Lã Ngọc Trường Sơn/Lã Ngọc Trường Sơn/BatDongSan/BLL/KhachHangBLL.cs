using DAL;
using Model;

namespace BLL;

public class KhachHangBLL : IKhachHangBLL
{
    private readonly IKhachHangDAL _dal;

    public KhachHangBLL(IKhachHangDAL dal) => _dal = dal;

    public KhachHangTraCuuModel TimTheoEmail(int maTaiKhoan, string email) =>
        _dal.TimTheoEmail(maTaiKhoan, email.Trim())
        ?? throw new KeyNotFoundException($"Không có khách hàng đang hoạt động với email {email}.");
}
