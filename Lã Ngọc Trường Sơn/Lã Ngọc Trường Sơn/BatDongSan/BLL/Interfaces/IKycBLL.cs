using Model;

namespace BLL;

public interface IKycBLL
{
    int Nop(int maTaiKhoan, KycNopModel model, string anhMatTruoc, string anhMatSau, string? anhChanDung);
    List<KycCuaToiModel> CuaToi(int maTaiKhoan);
    PhanTrangModel<KycModel> DanhSach(int maTaiKhoan, KycTimKiemModel model);
    KycChiTietModel LayChiTiet(int maTaiKhoan, int maHoSoKyc);
    KycChiTietModel Duyet(int maTaiKhoan, int maHoSoKyc, bool chapNhan, string? lyDo);
}
