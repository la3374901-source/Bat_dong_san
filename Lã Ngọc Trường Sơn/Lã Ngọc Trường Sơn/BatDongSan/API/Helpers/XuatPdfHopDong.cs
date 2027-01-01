using BLL;

namespace API.Helpers;

/// <summary>Tạo tệp PDF hợp đồng nếu chưa có. Dùng chung cho job nền và API tải về.</summary>
public sealed class XuatPdfHopDong
{
    // Job nền và API tải về có thể cùng tạo một tệp ngay sau khi ký: chỉ cho một luồng tạo tại một thời điểm.
    private static readonly object KhoaTaoTep = new();

    private readonly IHopDongBLL _bll;
    private readonly LuuTruTep _luuTru;

    public XuatPdfHopDong(IHopDongBLL bll, LuuTruTep luuTru)
    {
        _bll = bll;
        _luuTru = luuTru;
    }

    public (string DuongDanDayDu, string SoHopDong, bool VuaTao) DamBaoCoPdf(int maTaiKhoan, int maHopDong)
    {
        // Ném lỗi nếu không có quyền xem hoặc hợp đồng chưa ký.
        var hd = _bll.LayDeXuatPdf(maTaiKhoan, maHopDong);
        var duongDan = $"hopdong/{hd.SoHopDong}-v{hd.PhienBanHienTai}-{hd.NgayKy:yyyyMMddHHmmss}.pdf";

        string dayDu;
        bool vuaTao;
        lock (KhoaTaoTep)
        {
            var coSan = _luuTru.TimTepRiengTu(duongDan);
            vuaTao = coSan is null;
            if (vuaTao) _luuTru.LuuTepRiengTu(duongDan, _bll.TaoTepPdf(hd));
            dayDu = coSan ?? _luuTru.TimTepRiengTu(duongDan)!;
        }

        if (hd.DuongDanPdf is null) _bll.GanPdf(maHopDong, duongDan);
        return (dayDu, hd.SoHopDong, vuaTao);
    }
}
