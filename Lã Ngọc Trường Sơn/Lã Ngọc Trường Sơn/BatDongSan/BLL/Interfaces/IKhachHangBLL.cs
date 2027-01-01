using Model;

namespace BLL;

public interface IKhachHangBLL
{
    KhachHangTraCuuModel TimTheoEmail(int maTaiKhoan, string email);
}
