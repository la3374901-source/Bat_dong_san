using Model;

namespace DAL;

public interface IBaoCaoDAL
{
    BaoCaoTongQuanModel TongQuan(int maTaiKhoan, DateOnly tuNgay, DateOnly denNgay);
}
