using System.Globalization;
using Model;
using QuestPDF.Fluent;
using QuestPDF.Helpers;
using QuestPDF.Infrastructure;

namespace BLL.Helper;

/// <summary>Dựng tệp PDF hợp đồng, hóa đơn, báo cáo.</summary>
public static class TaoPdf
{
    private static readonly CultureInfo VietNam = CultureInfo.GetCultureInfo("vi-VN");

    // Giấy phép Community của QuestPDF: miễn phí cho cá nhân, học tập và tổ chức doanh thu dưới 1 triệu USD/năm.
    static TaoPdf() => QuestPDF.Settings.License = LicenseType.Community;

    private static string Tien(long so) => so.ToString("N0", VietNam) + " VNĐ";

    private static string Ngay(DateTime? ngay) => ngay?.ToString("dd/MM/yyyy") ?? "—";

    /// <summary>Khung chung: trang A4, tiêu đề, số trang.</summary>
    private static byte[] Trang(string tieuDe, string phuDe, Action<ColumnDescriptor> noiDung) =>
        Document.Create(tai => tai.Page(trang =>
        {
            trang.Size(PageSizes.A4);
            trang.Margin(2, Unit.Centimetre);
            trang.DefaultTextStyle(chu => chu.FontSize(11));

            trang.Header().PaddingBottom(14).Column(cot =>
            {
                cot.Item().AlignCenter().Text(tieuDe).FontSize(16).Bold();
                cot.Item().AlignCenter().Text(phuDe).FontColor(Colors.Grey.Darken1);
            });
            trang.Content().Column(cot =>
            {
                cot.Spacing(8);
                noiDung(cot);
            });
            trang.Footer().AlignCenter().Text(chu =>
            {
                chu.Span("Trang ");
                chu.CurrentPageNumber();
                chu.Span(" / ");
                chu.TotalPages();
            });
        })).GeneratePdf();

    /// <summary>Bảng 2 cột "nhãn - giá trị".</summary>
    private static void BangThongTin(ColumnDescriptor cot, params (string Nhan, string GiaTri)[] dong) =>
        cot.Item().Table(bang =>
        {
            bang.ColumnsDefinition(c =>
            {
                c.ConstantColumn(140);
                c.RelativeColumn();
            });
            foreach (var (nhan, giaTri) in dong)
            {
                bang.Cell().PaddingVertical(2).Text(nhan).FontColor(Colors.Grey.Darken2);
                bang.Cell().PaddingVertical(2).Text(giaTri);
            }
        });

    /// <summary>Bảng số liệu có dòng tiêu đề.</summary>
    private static void BangDuLieu(ColumnDescriptor cot, string[] tieuDe, IEnumerable<string[]> dong) =>
        cot.Item().Table(bang =>
        {
            bang.ColumnsDefinition(c =>
            {
                foreach (var _ in tieuDe) c.RelativeColumn();
            });
            bang.Header(dau =>
            {
                foreach (var ten in tieuDe) dau.Cell().BorderBottom(1).PaddingVertical(3).Text(ten).Bold();
            });
            foreach (var o in dong.SelectMany(d => d))
            {
                bang.Cell().BorderBottom(0.5f).BorderColor(Colors.Grey.Lighten2).PaddingVertical(3).Text(o);
            }
        });

    public static byte[] HopDong(HopDongChiTietModel hd) =>
        Trang(hd.LoaiHopDong == "Mua bán" ? "HỢP ĐỒNG MUA BÁN CĂN HỘ" : "HỢP ĐỒNG CHO THUÊ CĂN HỘ",
            $"Số {hd.SoHopDong} · phiên bản {hd.PhienBanHienTai}",
            cot =>
            {
                BangThongTin(cot,
                    ("Khách hàng", hd.TenKhachHang),
                    ("Môi giới phụ trách", hd.TenMoiGioi),
                    ("Căn hộ", $"{hd.MaSoCan} - {hd.TenDuAn}"),
                    ("Tổng giá trị", Tien(hd.TongGiaTri)),
                    ("Ngày bắt đầu", Ngay(hd.NgayBatDau)),
                    ("Ngày kết thúc", Ngay(hd.NgayKetThuc)));

                cot.Item().PaddingTop(8).Text("Điều khoản").Bold();
                cot.Item().Text(hd.NoiDungBanChup);

                cot.Item().PaddingTop(20).Border(1).BorderColor(Colors.Grey.Lighten1).Padding(8).Column(ky =>
                {
                    ky.Item().Text("Xác nhận ký điện tử (OTP)").Bold();
                    ky.Item().Text($"Bên ký: {hd.TenKhachHang}");
                    ky.Item().Text($"Thời điểm: {hd.NgayKy?.ToString("dd/MM/yyyy HH:mm:ss") ?? "—"}");
                    ky.Item().Text($"SHA-256 nội dung: {MaOtp.Sha256(hd.NoiDungBanChup)}").FontSize(8);
                });
            });

    public static byte[] HoaDon(HoaDonChiTietModel i) =>
        Trang("HÓA ĐƠN THANH TOÁN", $"Số {i.SoHoaDon} · {i.TrangThai}", cot =>
        {
            BangThongTin(cot,
                ("Khách hàng", i.TenKhachHang),
                ("Email", i.Email),
                ("Số điện thoại", i.SoDienThoai),
                ("Địa chỉ", i.DiaChi ?? "—"),
                ("Hợp đồng", $"{i.SoHopDong} ({i.LoaiHopDong}, {Tien(i.TongGiaTri)})"),
                ("Đợt thanh toán", i.DotThanhToan),
                ("Ngày lập", Ngay(i.NgayTao)),
                ("Ngày thanh toán", Ngay(i.NgayThanhToan)));

            BangDuLieu(cot, new[] { "Tiền trước thuế", "Thuế / phí", "Tổng cộng" },
                new[] { new[] { Tien(i.TienTruocThue), Tien(i.TienThue), Tien(i.TongTien) } });

            if (i.LyDoHuy is not null) cot.Item().Text($"Lý do hủy: {i.LyDoHuy}").FontColor(Colors.Red.Medium);
        });

    public static byte[] BaoCao(BaoCaoTongQuanModel bc, DateOnly tuNgay, DateOnly denNgay) =>
        Trang("BÁO CÁO TỔNG QUAN", $"Từ {tuNgay:dd/MM/yyyy} đến {denNgay:dd/MM/yyyy}", cot =>
        {
            BangThongTin(cot,
                ("Số tin đăng", bc.TongHop.SoTinDang.ToString(VietNam)),
                ("Số hợp đồng đã ký", bc.TongHop.SoHopDongDaKy.ToString(VietNam)),
                ("Giá trị hợp đồng", Tien(bc.TongHop.GiaTriHopDong)),
                ("Doanh thu (đã thu)", Tien(bc.TongHop.DoanhThu)),
                ("Tổng hoa hồng", Tien(bc.TongHop.TongHoaHong)));

            cot.Item().PaddingTop(10).Text("Theo tháng").Bold();
            BangDuLieu(cot, new[] { "Tháng", "Hợp đồng", "Giá trị", "Doanh thu", "Hoa hồng" },
                bc.TheoThang.Select(t => new[]
                {
                    t.Thang.ToString("MM/yyyy"), t.SoHopDong.ToString(VietNam), Tien(t.GiaTriHopDong), Tien(t.DoanhThu), Tien(t.HoaHong)
                }));

            cot.Item().PaddingTop(10).Text("Tin đăng theo trạng thái").Bold();
            BangDuLieu(cot, new[] { "Trạng thái", "Số lượng" },
                bc.TinTheoTrangThai.Select(t => new[] { t.TrangThai, t.SoLuong.ToString(VietNam) }));

            cot.Item().PaddingTop(10).Text("Hoa hồng theo môi giới").Bold();
            BangDuLieu(cot, new[] { "Môi giới", "Hợp đồng", "Giá trị", "Hoa hồng" },
                bc.TheoMoiGioi.Select(m => new[]
                {
                    m.HoTen, m.SoHopDong.ToString(VietNam), Tien(m.GiaTriHopDong), Tien(m.HoaHong)
                }));
        });
}
