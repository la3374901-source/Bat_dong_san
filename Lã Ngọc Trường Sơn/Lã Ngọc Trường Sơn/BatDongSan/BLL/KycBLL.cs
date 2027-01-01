using DAL;
using Model;

namespace BLL;

public class KycBLL : IKycBLL
{
    private readonly IKycDAL _dal;

    public KycBLL(IKycDAL dal) => _dal = dal;

    public int Nop(int maTaiKhoan, KycNopModel model, string anhMatTruoc, string anhMatSau, string? anhChanDung) =>
        _dal.Nop(maTaiKhoan, model, anhMatTruoc, anhMatSau, anhChanDung);

    public List<KycCuaToiModel> CuaToi(int maTaiKhoan) => _dal.CuaToi(maTaiKhoan);

    public PhanTrangModel<KycModel> DanhSach(int maTaiKhoan, KycTimKiemModel model)
    {
        var data = _dal.DanhSach(maTaiKhoan, model, out var tongSo);
        return new PhanTrangModel<KycModel> { TongSoBanGhi = tongSo, Trang = model.Trang, SoDong = model.SoDong, DuLieu = data };
    }

    public KycChiTietModel LayChiTiet(int maTaiKhoan, int maHoSoKyc) =>
        _dal.LayChiTiet(maTaiKhoan, maHoSoKyc)
        ?? throw new KeyNotFoundException($"Không tìm thấy hồ sơ KYC có mã {maHoSoKyc}.");

    public KycChiTietModel Duyet(int maTaiKhoan, int maHoSoKyc, bool chapNhan, string? lyDo)
    {
        _dal.Duyet(maTaiKhoan, maHoSoKyc, chapNhan, lyDo?.Trim());
        return LayChiTiet(maTaiKhoan, maHoSoKyc);
    }
}
