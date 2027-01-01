using System.Data;
using DAL.Helper;
using Dapper;
using Model;

namespace DAL;

public class DuAnDAL : IDuAnDAL
{
    private sealed class DuAnRow : DuAnModel
    {
        public int TongSoDong { get; set; }
    }

    private readonly IDatabaseHelper _db;

    public DuAnDAL(IDatabaseHelper db) => _db = db;

    public int Them(int maTaiKhoan, DuAnThemModel model)
    {
        var p = new DynamicParameters(model);
        p.Add("MaTaiKhoan", maTaiKhoan);
        return _db.ExecuteScalar<int>("usp_DuAn_Them", p);
    }

    public void CapNhat(int maTaiKhoan, int maDuAn, DuAnCapNhatModel model)
    {
        var p = new DynamicParameters(model);
        p.Add("MaTaiKhoan", maTaiKhoan);
        p.Add("MaDuAn", maDuAn);
        _db.Execute("usp_DuAn_CapNhat", p);
    }

    public void XoaMem(int maTaiKhoan, int maDuAn) =>
        _db.Execute("usp_DuAn_XoaMem", new { MaTaiKhoan = maTaiKhoan, MaDuAn = maDuAn });

    public DuAnChiTietModel? LayChiTiet(int maDuAn) =>
        _db.QueryFirstOrDefault<DuAnChiTietModel>("usp_DuAn_LayChiTiet", new { MaDuAn = maDuAn });

    public List<DuAnModel> TimKiem(DuAnTimKiemModel model, out int tongSo)
    {
        var rows = _db.Query<DuAnRow>("usp_DuAn_TimKiem", model);
        tongSo = rows.FirstOrDefault()?.TongSoDong ?? 0;
        return rows.Cast<DuAnModel>().ToList();
    }

    public KetQuaNhapModel Nhap(int maTaiKhoan, string json)
    {
        var p = new DynamicParameters(new { MaTaiKhoan = maTaiKhoan, Json = json });
        p.Add("SoDaNhap", dbType: DbType.Int32, direction: ParameterDirection.Output);
        var loi = _db.Query<LoiNhapModel>("usp_DuAn_Nhap", p);
        return new KetQuaNhapModel { SoDaNhap = p.Get<int>("SoDaNhap"), DanhSachLoi = loi };
    }
}
