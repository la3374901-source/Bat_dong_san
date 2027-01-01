using Model;

namespace DAL;

public interface IThongBaoDAL
{
    List<ThongBaoModel> DanhSach(int maTaiKhoan, ThongBaoTimKiemModel model, out int tongSo, out int soChuaDoc);

    /// <summary>maThongBao = null: đánh dấu đã đọc tất cả.</summary>
    void DanhDauDaDoc(int maTaiKhoan, int? maThongBao);
    void Gui(int maTaiKhoan, string tieuDe, string noiDung);
}
