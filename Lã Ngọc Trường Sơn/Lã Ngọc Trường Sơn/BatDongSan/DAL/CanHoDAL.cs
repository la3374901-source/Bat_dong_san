using System.Data;
using DAL.Helper;
using Dapper;
using Model;

namespace DAL;

public class CanHoDAL : ICanHoDAL
{
    private sealed class CanHoRow : CanHoModel
    {
        public int TongSoDong { get; set; }
    }

    private readonly IDatabaseHelper _db;

    public CanHoDAL(IDatabaseHelper db) => _db = db;

    public int Them(int maTaiKhoan, CanHoThemModel model)
    {
        var p = new DynamicParameters(model);
        p.Add("MaTaiKhoan", maTaiKhoan);
        return _db.ExecuteScalar<int>("usp_CanHo_Them", p);
    }

    public void CapNhat(int maTaiKhoan, int maCanHo, CanHoCapNhatModel model)
    {
        var p = new DynamicParameters(model);
        p.Add("MaTaiKhoan", maTaiKhoan);
        p.Add("MaCanHo", maCanHo);
        _db.Execute("usp_CanHo_CapNhat", p);
    }

    public void XoaMem(int maTaiKhoan, int maCanHo) =>
        _db.Execute("usp_CanHo_XoaMem", new { MaTaiKhoan = maTaiKhoan, MaCanHo = maCanHo });

    public CanHoChiTietModel? LayChiTiet(int maCanHo)
    {
        var (canHo, hinhAnh) = _db.QueryChiTiet<CanHoChiTietModel, HinhAnhCanHoModel>(
            "usp_CanHo_LayChiTiet", new { MaCanHo = maCanHo });
        if (canHo is not null)
        {
            canHo.HinhAnh = hinhAnh;
        }
        return canHo;
    }

    public List<CanHoModel> TimKiem(CanHoTimKiemModel model, out int tongSo)
    {
        var rows = _db.Query<CanHoRow>("usp_CanHo_TimKiem", model);
        tongSo = rows.FirstOrDefault()?.TongSoDong ?? 0;
        return rows.Cast<CanHoModel>().ToList();
    }

    public KetQuaNhapModel Nhap(int maTaiKhoan, string json)
    {
        var p = new DynamicParameters(new { MaTaiKhoan = maTaiKhoan, Json = json });
        p.Add("SoDaNhap", dbType: DbType.Int32, direction: ParameterDirection.Output);
        var loi = _db.Query<LoiNhapModel>("usp_CanHo_Nhap", p);
        return new KetQuaNhapModel { SoDaNhap = p.Get<int>("SoDaNhap"), DanhSachLoi = loi };
    }
}
