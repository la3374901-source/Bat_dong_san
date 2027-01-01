using DAL.Helper;
using Model;

namespace DAL;

public class BaoCaoDAL : IBaoCaoDAL
{
    private readonly IDatabaseHelper _db;

    public BaoCaoDAL(IDatabaseHelper db) => _db = db;

    public BaoCaoTongQuanModel TongQuan(int maTaiKhoan, DateOnly tuNgay, DateOnly denNgay) =>
        _db.QueryNhieu("usp_BaoCao_TongQuan",
            new
            {
                MaTaiKhoan = maTaiKhoan,
                TuNgay = tuNgay.ToDateTime(TimeOnly.MinValue),
                DenNgay = denNgay.ToDateTime(TimeOnly.MinValue)
            },
            // Đọc đúng thứ tự 4 bảng mà thủ tục trả về.
            grid => new BaoCaoTongQuanModel
            {
                TongHop = grid.ReadFirst<BaoCaoTongHopModel>(),
                TheoThang = grid.Read<BaoCaoThangModel>().ToList(),
                TinTheoTrangThai = grid.Read<BaoCaoTrangThaiTinModel>().ToList(),
                TheoMoiGioi = grid.Read<BaoCaoMoiGioiModel>().ToList()
            });
}
