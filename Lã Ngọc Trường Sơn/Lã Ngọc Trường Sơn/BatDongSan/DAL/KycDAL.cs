using DAL.Helper;
using Model;

namespace DAL;

public class KycDAL : IKycDAL
{
    private sealed class KycRow : KycModel
    {
        public int TongSoDong { get; set; }
    }

    private readonly IDatabaseHelper _db;

    public KycDAL(IDatabaseHelper db) => _db = db;

    public int Nop(int maTaiKhoan, KycNopModel model, string anhMatTruoc, string anhMatSau, string? anhChanDung) =>
        _db.ExecuteScalar<int>("usp_KYC_Nop", new
        {
            MaTaiKhoan = maTaiKhoan,
            model.SoCccd,
            model.LoaiGiayTo,
            AnhMatTruoc = anhMatTruoc,
            AnhMatSau = anhMatSau,
            AnhChanDung = anhChanDung
        });

    public List<KycCuaToiModel> CuaToi(int maTaiKhoan) =>
        _db.Query<KycCuaToiModel>("usp_KYC_CuaToi", new { MaTaiKhoan = maTaiKhoan });

    public List<KycModel> DanhSach(int maTaiKhoan, KycTimKiemModel model, out int tongSo)
    {
        var rows = _db.Query<KycRow>("usp_KYC_DanhSach",
            new { MaTaiKhoan = maTaiKhoan, model.TrangThai, model.Trang, model.SoDong });
        tongSo = rows.FirstOrDefault()?.TongSoDong ?? 0;
        return rows.Cast<KycModel>().ToList();
    }

    public KycChiTietModel? LayChiTiet(int maTaiKhoan, int maHoSoKyc) =>
        _db.QueryFirstOrDefault<KycChiTietModel>("usp_KYC_LayChiTiet", new { MaTaiKhoan = maTaiKhoan, MaHoSoKyc = maHoSoKyc });

    public void Duyet(int maTaiKhoan, int maHoSoKyc, bool chapNhan, string? lyDo) =>
        _db.Execute("usp_KYC_Duyet", new { MaTaiKhoan = maTaiKhoan, MaHoSoKyc = maHoSoKyc, ChapNhan = chapNhan, LyDo = lyDo });
}
