using System.Text.Json;
using BLL.Helper;
using DAL;
using Microsoft.Extensions.Configuration;
using Model;

namespace BLL;

public class HopDongBLL : IHopDongBLL
{
    private const string MucDichOtp = "KY_HOP_DONG";
    private const int HieuLucOtpPhut = 5;
    private const string MuaBan = "Mua bán";
    private const string ChoThue = "Cho thuê";

    private readonly IHopDongDAL _dal;
    private readonly ITinDangDAL _tinDang;
    private readonly IKhachHangDAL _khachHang;
    private readonly IMaXacThucDAL _maXacThuc;
    private readonly IThongBaoDAL _thongBao;
    private readonly IConfiguration _configuration;

    public HopDongBLL(IHopDongDAL dal, ITinDangDAL tinDang, IKhachHangDAL khachHang, IMaXacThucDAL maXacThuc,
        IThongBaoDAL thongBao, IConfiguration configuration)
    {
        _dal = dal;
        _tinDang = tinDang;
        _khachHang = khachHang;
        _maXacThuc = maXacThuc;
        _thongBao = thongBao;
        _configuration = configuration;
    }

    public List<MauHopDongModel> DanhSachMau(string? loaiHopDong) =>
        _dal.DanhSachMau(string.IsNullOrWhiteSpace(loaiHopDong) ? null : loaiHopDong);

    public HopDongChiTietModel LayChiTiet(int maTaiKhoan, int maHopDong) =>
        _dal.LayChiTiet(maTaiKhoan, maHopDong)
        ?? throw new KeyNotFoundException($"Không tìm thấy hợp đồng có mã {maHopDong}.");

    public PhanTrangModel<HopDongModel> DanhSach(int maTaiKhoan, HopDongTimKiemModel model)
    {
        var data = _dal.DanhSach(maTaiKhoan, model, out var tongSo);
        return new PhanTrangModel<HopDongModel> { TongSoBanGhi = tongSo, Trang = model.Trang, SoDong = model.SoDong, DuLieu = data };
    }

    public List<PhienBanHopDongModel> LichSuPhienBan(int maTaiKhoan, int maHopDong) => _dal.LichSuPhienBan(maTaiKhoan, maHopDong);

    // ----- Lập và sửa hợp đồng -----

    public HopDongChiTietModel Tao(int maTaiKhoan, HopDongTaoModel model)
    {
        var tin = _tinDang.LayChiTiet(maTaiKhoan, model.MaTinDang)
            ?? throw new KeyNotFoundException($"Không tìm thấy tin đăng có mã {model.MaTinDang}.");
        var khach = _khachHang.TimTheoEmail(maTaiKhoan, model.EmailKhachHang.Trim())
            ?? throw new KeyNotFoundException($"Không có khách hàng đang hoạt động với email {model.EmailKhachHang}.");

        var loai = tin.LoaiGiaoDich == "Bán" ? MuaBan : ChoThue;
        var ngayKetThuc = loai == MuaBan ? null : model.NgayKetThuc;
        KiemTraThoiHan(loai, model.NgayBatDau, ngayKetThuc);
        var tongGiaTri = model.TongGiaTri ?? TinhTongGiaTri(loai, tin.GiaNiemYet, model.NgayBatDau, ngayKetThuc);

        var noiDung = string.IsNullOrWhiteSpace(model.NoiDung) ? LayNoiDungMau(model.MaMau, loai) : model.NoiDung;
        noiDung = NoiDungHopDong.DienThongTin(noiDung, khach.HoTen, tin.MaSoCan, tin.TenDuAn, tongGiaTri,
            model.NgayBatDau, ngayKetThuc);

        // Các điều kiện còn lại (tin đã duyệt, đúng môi giới, căn còn trống, khách đã KYC) do thủ tục kiểm tra trong transaction.
        var maHopDong = _dal.Tao(maTaiKhoan, model.MaTinDang, khach.MaKhachHang, noiDung, tongGiaTri, model.NgayBatDau, ngayKetThuc);
        return LayChiTiet(maTaiKhoan, maHopDong);
    }

    public HopDongChiTietModel SuaDieuKhoan(int maTaiKhoan, int maHopDong, HopDongDieuKhoanModel model)
    {
        if (string.IsNullOrWhiteSpace(model.NoiDung)) throw new ArgumentException("Phải nhập nội dung điều khoản.");
        var hd = LayChiTiet(maTaiKhoan, maHopDong);
        if (hd.LoaiHopDong == MuaBan && model.NgayKetThuc is not null)
        {
            throw new ArgumentException("Hợp đồng mua bán không có ngày kết thúc.");
        }

        var cuBatDau = ThanhNgay(hd.NgayBatDau);
        var cuKetThuc = ThanhNgay(hd.NgayKetThuc);
        var ngayBatDau = model.NgayBatDau ?? cuBatDau;
        var ngayKetThuc = model.NgayKetThuc ?? cuKetThuc;
        KiemTraThoiHan(hd.LoaiHopDong, ngayBatDau, ngayKetThuc);

        // Thủ tục không tự tính lại tiền: đổi thời hạn thuê thì bắt buộc nhập tổng giá trị mới.
        if (hd.LoaiHopDong == ChoThue && (ngayBatDau != cuBatDau || ngayKetThuc != cuKetThuc) && model.TongGiaTri is null)
        {
            throw new ArgumentException("Đổi thời hạn thuê thì phải nhập lại tổng giá trị.");
        }

        var noiDung = NoiDungHopDong.DienThongTin(model.NoiDung, hd.TenKhachHang, hd.MaSoCan, hd.TenDuAn,
            model.TongGiaTri ?? hd.TongGiaTri, ngayBatDau, ngayKetThuc);
        _dal.SuaDieuKhoan(maTaiKhoan, maHopDong, noiDung, model.TongGiaTri, model.NgayBatDau, model.NgayKetThuc);
        return LayChiTiet(maTaiKhoan, maHopDong);
    }

    public HopDongChiTietModel GuiKy(int maTaiKhoan, int maHopDong)
    {
        _dal.GuiKy(maTaiKhoan, maHopDong);
        return LayChiTiet(maTaiKhoan, maHopDong);
    }

    public HopDongChiTietModel Huy(int maTaiKhoan, int maHopDong, string lyDo)
    {
        _dal.Huy(maTaiKhoan, maHopDong, lyDo.Trim());
        return LayChiTiet(maTaiKhoan, maHopDong);
    }

    public HopDongChiTietModel ThanhLy(int maTaiKhoan, int maHopDong)
    {
        _dal.ThanhLy(maTaiKhoan, maHopDong);
        return LayChiTiet(maTaiKhoan, maHopDong);
    }

    // ----- Ký trực tuyến -----

    public OtpKetQuaModel GuiOtp(int maTaiKhoan, int maHopDong)
    {
        // Chưa có dịch vụ email/SMS: chỉ trả mã trong phản hồi khi cấu hình cho phép (môi trường phát triển).
        if (!_configuration.GetValue<bool>("Otp:TraVeTrongPhanHoi"))
        {
            throw new NghiepVuException(503, "Chưa cấu hình kênh gửi OTP (email/SMS).");
        }

        var hd = LayChiTiet(maTaiKhoan, maHopDong);
        if (hd.TrangThai != "Chờ ký") throw NghiepVuException.XungDot("Hợp đồng không ở trạng thái Chờ ký.");

        var ma = MaOtp.TaoMa();
        _maXacThuc.Tao(maTaiKhoan, MucDichOtp, BamOtp(maTaiKhoan, maHopDong, ma), maHopDong, HieuLucOtpPhut);
        return new OtpKetQuaModel
        {
            ThongBao = "Đã tạo mã OTP. Chế độ phát triển: mã nằm trong phản hồi này.",
            HieuLucPhut = HieuLucOtpPhut,
            MaOtp = ma
        };
    }

    public HopDongChiTietModel Ky(int maTaiKhoan, int maHopDong, HopDongKyModel model, string? diaChiIp, string? thietBi)
    {
        // Kiểm tra trước khi dùng OTP để mã không bị mất oan.
        var hd = LayChiTiet(maTaiKhoan, maHopDong);
        if (hd.TrangThai != "Chờ ký") throw NghiepVuException.XungDot("Hợp đồng không ở trạng thái Chờ ký.");
        if (hd.PhienBanHienTai != model.SoPhienBan)
        {
            throw NghiepVuException.XungDot("Hợp đồng đã được sửa sau khi bạn mở. Hãy đọc lại phiên bản mới.");
        }

        _maXacThuc.KiemTra(maTaiKhoan, MucDichOtp, BamOtp(maTaiKhoan, maHopDong, model.MaOtp), maHopDong);

        var chuKy = JsonSerializer.Serialize(new
        {
            PhuongThuc = "OTP",
            MaTaiKhoan = maTaiKhoan,
            hd.TenKhachHang,
            hd.SoHopDong,
            model.SoPhienBan,
            Sha256NoiDung = MaOtp.Sha256(hd.NoiDungBanChup),
            DiaChiIp = diaChiIp,
            ThietBi = thietBi,
            ThoiDiemUtc = DateTime.UtcNow
        });
        _dal.Ky(maTaiKhoan, maHopDong, model.SoPhienBan, chuKy);
        return LayChiTiet(maTaiKhoan, maHopDong);
    }

    // ----- PDF -----

    public HopDongChiTietModel LayDeXuatPdf(int maTaiKhoan, int maHopDong)
    {
        var hd = LayChiTiet(maTaiKhoan, maHopDong);
        if (hd.TrangThai is not ("Đã ký" or "Đã thanh lý"))
        {
            throw NghiepVuException.XungDot("Chỉ xuất PDF cho hợp đồng đã ký.");
        }
        return hd;
    }

    public byte[] TaoTepPdf(HopDongChiTietModel hd) => TaoPdf.HopDong(hd);

    public void GanPdf(int maHopDong, string duongDanPdf) => _dal.GanPdf(maHopDong, duongDanPdf);

    public void BaoPdfSanSang(int maTaiKhoan, string soHopDong) =>
        _thongBao.Gui(maTaiKhoan, "Hợp đồng PDF đã sẵn sàng", soHopDong);

    // ----- Hàm phụ -----

    private string BamOtp(int maTaiKhoan, int maHopDong, string ma) => MaOtp.Bam(
        _configuration["AppSettings:Secret"] ?? throw new InvalidOperationException("Chưa cấu hình AppSettings:Secret."),
        maTaiKhoan, maHopDong, ma);

    private string LayNoiDungMau(int? maMau, string loaiHopDong)
    {
        var mau = _dal.DanhSachMau(loaiHopDong).FirstOrDefault(m => maMau is null || m.MaMau == maMau)
            ?? throw new ArgumentException($"Không có mẫu hợp đồng {loaiHopDong.ToLower()} phù hợp.");
        return mau.NoiDung;
    }

    private static DateOnly? ThanhNgay(DateTime? ngay) => ngay is null ? null : DateOnly.FromDateTime(ngay.Value);

    private static void KiemTraThoiHan(string loaiHopDong, DateOnly? batDau, DateOnly? ketThuc)
    {
        if (loaiHopDong != ChoThue) return;
        if (batDau is null || ketThuc is null || ketThuc <= batDau)
        {
            throw new ArgumentException("Hợp đồng thuê cần ngày bắt đầu và ngày kết thúc hợp lệ.");
        }
    }

    /// <summary>Mua bán: bằng giá tin. Thuê: giá tháng x số tháng tròn (cùng cách tính với usp_HopDong_Tao).</summary>
    private static long TinhTongGiaTri(string loaiHopDong, long giaNiemYet, DateOnly? batDau, DateOnly? ketThuc)
    {
        if (loaiHopDong == MuaBan) return giaNiemYet;
        var sauNgayCuoi = ketThuc!.Value.AddDays(1);
        var soThang = (sauNgayCuoi.Year - batDau!.Value.Year) * 12 + sauNgayCuoi.Month - batDau.Value.Month;
        if (soThang <= 0) throw new ArgumentException("Thời hạn thuê dưới 1 tháng: hãy tự nhập tổng giá trị.");
        return giaNiemYet * soThang;
    }
}
