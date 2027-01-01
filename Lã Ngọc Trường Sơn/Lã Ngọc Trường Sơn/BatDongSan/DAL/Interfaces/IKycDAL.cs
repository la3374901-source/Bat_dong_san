using Model;

namespace DAL;

public interface IKycDAL
{
    int Nop(int maTaiKhoan, KycNopModel model, string anhMatTruoc, string anhMatSau, string? anhChanDung);
    List<KycCuaToiModel> CuaToi(int maTaiKhoan);
    List<KycModel> DanhSach(int maTaiKhoan, KycTimKiemModel model, out int tongSo);
    KycChiTietModel? LayChiTiet(int maTaiKhoan, int maHoSoKyc);
    void Duyet(int maTaiKhoan, int maHoSoKyc, bool chapNhan, string? lyDo);
}
