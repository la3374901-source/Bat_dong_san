using Microsoft.OpenApi.Any;
using Microsoft.OpenApi.Models;
using Model;
using Swashbuckle.AspNetCore.SwaggerGen;

namespace API.OpenApi;

/// <summary>
/// JSON mẫu trong Swagger. Mẫu mặc định ("string", 0) sẽ lọc ra danh sách rỗng hoặc bị từ chối,
/// nên để sẵn mẫu hợp lệ: chuỗi rỗng và null nghĩa là không lọc. Mã (maTinDang...) cần sửa theo dữ liệu thật.
/// </summary>
public sealed class ViDuJsonFilter : ISchemaFilter
{
    // Khóa là tên thuộc tính JSON, giá trị là giá trị mẫu (null, chuỗi, số, bool).
    private static readonly Dictionary<Type, (string Ten, object? GiaTri)[]> Mau = new()
    {
        [typeof(DuAnTimKiemModel)] = new (string, object?)[]
        {
            ("tuKhoa", ""), ("tinhThanh", ""), ("phuongXa", ""), ("trangThai", ""), ("sapXep", "moi_nhat"), ("trang", 1), ("soDong", 10)
        },
        [typeof(CanHoTimKiemModel)] = new (string, object?)[]
        {
            ("tuKhoa", ""), ("maDuAn", null), ("tinhThanh", ""), ("phuongXa", ""), ("loaiGiaoDich", "Bán"), ("giaTu", null),
            ("giaDen", null), ("dienTichTu", null), ("dienTichDen", null), ("soPhongNgu", null), ("trangThai", ""),
            ("sapXep", "moi_nhat"), ("trang", 1), ("soDong", 10)
        },
        [typeof(TinDangTimKiemModel)] = new (string, object?)[]
        {
            ("trangThai", "Chờ duyệt"), ("tuKhoa", ""), ("trang", 1), ("soDong", 10)
        },
        [typeof(TinCongKhaiTimKiemModel)] = new (string, object?)[]
        {
            ("tuKhoa", ""), ("tinhThanh", ""), ("phuongXa", ""), ("maDuAn", null), ("loaiGiaoDich", ""), ("giaTu", null),
            ("giaDen", null), ("dienTichTu", null), ("dienTichDen", null), ("soPhongNgu", null), ("sapXep", "moi_nhat"),
            ("trang", 1), ("soDong", 10)
        },
        [typeof(TinDangDuyetModel)] = new (string, object?)[] { ("tyLeHoaHong", null) },
        [typeof(LyDoModel)] = new (string, object?)[] { ("lyDo", "Thông tin chưa chính xác") },
        [typeof(YeuCauGuiModel)] = new (string, object?)[] { ("maTinDang", 101), ("noiDung", "Tôi muốn xem căn hộ") },
        [typeof(YeuCauTrangThaiModel)] = new (string, object?)[] { ("trangThai", "Đã liên hệ") },
        [typeof(YeuCauTimKiemModel)] = new (string, object?)[] { ("trangThai", ""), ("trang", 1), ("soDong", 10) },
        [typeof(KycTimKiemModel)] = new (string, object?)[] { ("trangThai", "Chờ duyệt"), ("trang", 1), ("soDong", 10) },
        [typeof(HopDongTaoModel)] = new (string, object?)[]
        {
            ("maTinDang", 101), ("emailKhachHang", "khach001@bds.vn"), ("maMau", null), ("noiDung", ""), ("tongGiaTri", null),
            ("ngayBatDau", "2027-01-01"), ("ngayKetThuc", "2027-12-31")
        },
        [typeof(HopDongDieuKhoanModel)] = new (string, object?)[]
        {
            ("noiDung", "Bên nhận: {{TenKhachHang}}. Căn {{MaSoCan}} - {{TenDuAn}}. Giá trị {{TongGiaTri}} VNĐ."),
            ("tongGiaTri", null), ("ngayBatDau", null), ("ngayKetThuc", null)
        },
        [typeof(HopDongKyModel)] = new (string, object?)[] { ("soPhienBan", 1), ("maOtp", "123456"), ("dongY", true) },
        [typeof(HopDongTimKiemModel)] = new (string, object?)[] { ("trangThai", ""), ("tuKhoa", ""), ("trang", 1), ("soDong", 10) },
        [typeof(HoaDonLapModel)] = new (string, object?)[]
        {
            ("maHopDong", 1), ("dotThanhToan", "Đợt 1"), ("tienTruocThue", 1000000), ("tienThue", 100000)
        },
        [typeof(HoaDonCapNhatModel)] = new (string, object?)[] { ("dotThanhToan", "Đợt 1"), ("tienTruocThue", 1000000), ("tienThue", 100000) },
        [typeof(HoaDonTimKiemModel)] = new (string, object?)[]
        {
            ("trangThai", ""), ("maHopDong", null), ("tuKhoa", ""), ("trang", 1), ("soDong", 10)
        },
        [typeof(HoaHongTimKiemModel)] = new (string, object?)[]
        {
            ("maMoiGioi", null), ("trangThai", ""), ("tuNgay", null), ("denNgay", null), ("trang", 1), ("soDong", 10)
        },
        [typeof(KhoangNgayModel)] = new (string, object?)[] { ("tuNgay", null), ("denNgay", null) },
        [typeof(BaoCaoLocModel)] = new (string, object?)[] { ("tuNgay", "2026-01-01"), ("denNgay", "2026-12-31") },
        [typeof(ThongBaoTimKiemModel)] = new (string, object?)[] { ("chiChuaDoc", false), ("trang", 1), ("soDong", 10) }
    };

    public void Apply(OpenApiSchema schema, SchemaFilterContext context)
    {
        if (!Mau.TryGetValue(context.Type, out var dong)) return;

        var viDu = new OpenApiObject();
        foreach (var (ten, giaTri) in dong)
        {
            viDu[ten] = giaTri switch
            {
                null => new OpenApiNull(),
                bool b => new OpenApiBoolean(b),
                int so => new OpenApiInteger(so),
                _ => new OpenApiString(giaTri.ToString())
            };
        }
        schema.Example = viDu;
    }
}
