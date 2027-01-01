using Model;

namespace BLL;

public interface IBaoCaoBLL
{
    BaoCaoTongQuanModel TongQuan(int maTaiKhoan, BaoCaoLocModel model);
    byte[] XuatPdf(BaoCaoTongQuanModel baoCao, BaoCaoLocModel model);
}
