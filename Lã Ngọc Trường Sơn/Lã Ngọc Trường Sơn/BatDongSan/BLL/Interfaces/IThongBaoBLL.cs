using Model;

namespace BLL;

public interface IThongBaoBLL
{
    ThongBaoKetQuaModel DanhSach(int maTaiKhoan, ThongBaoTimKiemModel model);
    void DanhDauDaDoc(int maTaiKhoan, int? maThongBao);
}
