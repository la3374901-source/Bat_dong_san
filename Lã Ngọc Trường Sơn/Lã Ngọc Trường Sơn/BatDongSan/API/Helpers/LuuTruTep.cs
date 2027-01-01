namespace API.Helpers;

/// <summary>
/// Lưu tệp trên máy chủ; CSDL chỉ lưu đường dẫn.
/// - wwwroot/uploads/tin: ảnh tin đăng, ai cũng xem được.
/// - App_Data/kyc, App_Data/hopdong: giấy tờ tùy thân và PDF hợp đồng, KHÔNG phục vụ qua web,
///   chỉ trả về qua API có kiểm tra quyền.
/// </summary>
public sealed class LuuTruTep
{
    private const long KichThuocToiDa = 5 * 1024 * 1024;
    private readonly string _congKhai;
    private readonly string _riengTu;

    public LuuTruTep(IWebHostEnvironment env)
    {
        _congKhai = Path.Combine(env.ContentRootPath, "wwwroot");
        _riengTu = Path.Combine(env.ContentRootPath, "App_Data");
    }

    public async Task<string> LuuAnhTinDang(int maTinDang, IFormFile? tep, CancellationToken cancellationToken)
    {
        var duoi = await KiemTraAnh(tep, cancellationToken);
        var duongDan = $"/uploads/tin/{maTinDang}/{Guid.NewGuid():N}{duoi}";
        await Ghi(DuongDanVatLy(_congKhai, duongDan), tep!, cancellationToken);
        return duongDan;
    }

    public async Task<string> LuuAnhKyc(int maTaiKhoan, IFormFile? tep, CancellationToken cancellationToken)
    {
        var duoi = await KiemTraAnh(tep, cancellationToken);
        var duongDan = $"kyc/{maTaiKhoan}/{Guid.NewGuid():N}{duoi}";
        await Ghi(DuongDanVatLy(_riengTu, duongDan), tep!, cancellationToken);
        return duongDan;
    }

    public void LuuTepRiengTu(string duongDan, byte[] duLieu)
    {
        var dich = DuongDanVatLy(_riengTu, duongDan);
        Directory.CreateDirectory(Path.GetDirectoryName(dich)!);
        // Ghi ra tệp tạm rồi đổi tên để không ai đọc phải tệp đang ghi dở.
        var tam = $"{dich}.{Guid.NewGuid():N}.tmp";
        File.WriteAllBytes(tam, duLieu);
        File.Move(tam, dich, overwrite: true);
    }

    /// <summary>Đường dẫn đầy đủ của tệp riêng tư, hoặc null nếu không có.</summary>
    public string? TimTepRiengTu(string? duongDan)
    {
        if (!LaRiengTu(duongDan)) return null;
        var dayDu = DuongDanVatLy(_riengTu, duongDan!);
        return File.Exists(dayDu) ? dayDu : null;
    }

    public void Xoa(string duongDan)
    {
        string dayDu;
        if (LaRiengTu(duongDan)) dayDu = DuongDanVatLy(_riengTu, duongDan);
        else if (duongDan.StartsWith("/uploads/tin/", StringComparison.Ordinal) && !duongDan.Contains(".."))
            dayDu = DuongDanVatLy(_congKhai, duongDan);
        else return;

        if (File.Exists(dayDu)) File.Delete(dayDu);
    }

    private static bool LaRiengTu(string? duongDan) =>
        duongDan is not null && !duongDan.Contains("..") &&
        (duongDan.StartsWith("kyc/", StringComparison.Ordinal) || duongDan.StartsWith("hopdong/", StringComparison.Ordinal));

    private static string DuongDanVatLy(string goc, string duongDan) =>
        Path.Combine(goc, duongDan.TrimStart('/').Replace('/', Path.DirectorySeparatorChar));

    /// <summary>Kiểm tra ảnh và trả về đuôi tệp theo nội dung thật.</summary>
    private static async Task<string> KiemTraAnh(IFormFile? tep, CancellationToken cancellationToken)
    {
        if (tep is null || tep.Length == 0) throw new ArgumentException("Chưa chọn tệp ảnh.");
        if (tep.Length > KichThuocToiDa) throw new ArgumentException("Ảnh tối đa 5 MB.");

        // Xác định loại ảnh theo nội dung, không tin tên tệp client gửi lên.
        var dau = new byte[12];
        await using (var doc = tep.OpenReadStream())
        {
            await doc.ReadAtLeastAsync(dau, dau.Length, throwOnEndOfStream: false, cancellationToken);
        }
        return DoanDuoiTep(dau) ?? throw new ArgumentException("Chỉ nhận ảnh JPG, PNG hoặc WEBP.");
    }

    private static async Task Ghi(string dich, IFormFile tep, CancellationToken cancellationToken)
    {
        Directory.CreateDirectory(Path.GetDirectoryName(dich)!);
        await using var ghi = new FileStream(dich, FileMode.CreateNew);
        await tep.CopyToAsync(ghi, cancellationToken);
    }

    private static string? DoanDuoiTep(byte[] b)
    {
        if (b.AsSpan().StartsWith(new byte[] { 0xFF, 0xD8, 0xFF })) return ".jpg";
        if (b.AsSpan().StartsWith(new byte[] { 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A })) return ".png";
        if (b.AsSpan().StartsWith("RIFF"u8) && b.AsSpan(8).StartsWith("WEBP"u8)) return ".webp";
        return null;
    }
}
