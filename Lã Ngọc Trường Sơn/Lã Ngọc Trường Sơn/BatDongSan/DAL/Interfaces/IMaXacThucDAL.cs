namespace DAL;

public interface IMaXacThucDAL
{
    void Tao(int maTaiKhoan, string mucDich, string maBam, int maThamChieu, int hieuLucPhut);

    /// <summary>Đúng thì chạy êm; sai hoặc hết hạn thì thủ tục ném lỗi 50400.</summary>
    void KiemTra(int maTaiKhoan, string mucDich, string maBam, int maThamChieu);
}
