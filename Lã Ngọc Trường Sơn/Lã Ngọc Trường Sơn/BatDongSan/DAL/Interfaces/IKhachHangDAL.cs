using Model;

namespace DAL;

public interface IKhachHangDAL
{
    KhachHangTraCuuModel? TimTheoEmail(int maTaiKhoan, string email);
}
