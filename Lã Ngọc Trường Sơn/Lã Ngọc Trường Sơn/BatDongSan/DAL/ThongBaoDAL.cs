using System.Data;
using DAL.Helper;
using Dapper;
using Model;

namespace DAL;

public class ThongBaoDAL : IThongBaoDAL
{
    private sealed class ThongBaoRow : ThongBaoModel
    {
        public int TongSoDong { get; set; }
    }

    private readonly IDatabaseHelper _db;

    public ThongBaoDAL(IDatabaseHelper db) => _db = db;

    public List<ThongBaoModel> DanhSach(int maTaiKhoan, ThongBaoTimKiemModel model, out int tongSo, out int soChuaDoc)
    {
        var p = new DynamicParameters(new { MaTaiKhoan = maTaiKhoan, model.ChiChuaDoc, model.Trang, model.SoDong });
        p.Add("SoChuaDoc", dbType: DbType.Int32, direction: ParameterDirection.Output);
        var rows = _db.Query<ThongBaoRow>("usp_ThongBao_DanhSach", p);
        tongSo = rows.FirstOrDefault()?.TongSoDong ?? 0;
        soChuaDoc = p.Get<int>("SoChuaDoc");
        return rows.Cast<ThongBaoModel>().ToList();
    }

    public void DanhDauDaDoc(int maTaiKhoan, int? maThongBao) =>
        _db.Execute("usp_ThongBao_DanhDauDaDoc", new { MaTaiKhoan = maTaiKhoan, MaThongBao = maThongBao });

    public void Gui(int maTaiKhoan, string tieuDe, string noiDung) =>
        _db.Execute("usp_ThongBao_Gui", new { MaTaiKhoan = maTaiKhoan, TieuDe = tieuDe, NoiDung = noiDung });
}
