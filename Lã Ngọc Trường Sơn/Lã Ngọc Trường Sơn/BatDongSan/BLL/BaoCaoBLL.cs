using BLL.Helper;
using DAL;
using Model;

namespace BLL;

public class BaoCaoBLL : IBaoCaoBLL
{
    private readonly IBaoCaoDAL _dal;

    public BaoCaoBLL(IBaoCaoDAL dal) => _dal = dal;

    public BaoCaoTongQuanModel TongQuan(int maTaiKhoan, BaoCaoLocModel model)
    {
        // [Required] trên model đã bảo đảm hai ngày có giá trị.
        if (model.TuNgay > model.DenNgay) throw new ArgumentException("Từ ngày phải trước hoặc bằng đến ngày.");
        return _dal.TongQuan(maTaiKhoan, model.TuNgay!.Value, model.DenNgay!.Value);
    }

    public byte[] XuatPdf(BaoCaoTongQuanModel baoCao, BaoCaoLocModel model) =>
        TaoPdf.BaoCao(baoCao, model.TuNgay!.Value, model.DenNgay!.Value);
}
