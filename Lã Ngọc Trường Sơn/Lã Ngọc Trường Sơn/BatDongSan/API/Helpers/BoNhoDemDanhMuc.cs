using System.Text.Json;
using Microsoft.Extensions.Caching.Distributed;

namespace API.Helpers;

/// <summary>
/// Lưu đệm danh mục dự án/căn hộ và báo cáo (Redis, hoặc bộ nhớ khi tắt Redis).
/// Mọi thay đổi chỉ cần đổi số phiên bản là toàn bộ khóa cũ hết hiệu lực.
/// </summary>
public sealed class BoNhoDemDanhMuc
{
    private const string KhoaPhienBan = "danhmuc:phienban";
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);
    private static readonly DistributedCacheEntryOptions ThoiHan = new()
    {
        AbsoluteExpirationRelativeToNow = TimeSpan.FromMinutes(5)
    };

    private readonly IDistributedCache _cache;
    private readonly ILogger<BoNhoDemDanhMuc> _logger;

    public BoNhoDemDanhMuc(IDistributedCache cache, ILogger<BoNhoDemDanhMuc> logger)
    {
        _cache = cache;
        _logger = logger;
    }

    public T LayHoacTao<T>(string loai, object thamSo, Func<T> tao)
    {
        string? khoa = null;
        try
        {
            var phienBan = _cache.GetString(KhoaPhienBan) ?? "0";
            khoa = $"danhmuc:{phienBan}:{loai}:{JsonSerializer.Serialize(thamSo, JsonOptions)}";
            var duLieu = _cache.GetString(khoa);
            if (duLieu is not null)
            {
                _logger.LogInformation("Cache hit {Loai}", loai);
                return JsonSerializer.Deserialize<T>(duLieu, JsonOptions)!;
            }
        }
        catch (Exception exception)
        {
            // Redis lỗi thì vẫn phục vụ từ cơ sở dữ liệu.
            _logger.LogWarning(exception, "Không đọc được cache");
        }

        var ketQua = tao();
        try
        {
            if (khoa is not null) _cache.SetString(khoa, JsonSerializer.Serialize(ketQua, JsonOptions), ThoiHan);
        }
        catch (Exception exception)
        {
            _logger.LogWarning(exception, "Không ghi được cache");
        }
        return ketQua;
    }

    public void LamMoi()
    {
        try
        {
            _cache.SetString(KhoaPhienBan, Guid.NewGuid().ToString("N"));
        }
        catch (Exception exception)
        {
            _logger.LogWarning(exception, "Không làm mới được cache");
        }
    }
}
