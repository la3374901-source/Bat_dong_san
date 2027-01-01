using API.Helpers;
using BLL;

namespace API.BackgroundJobs;

/// <summary>Job nền: tạo PDF hợp đồng vừa ký rồi báo cho khách.</summary>
public sealed class ChayPdfNen : BackgroundService
{
    private readonly HangDoiPdf _hangDoi;
    private readonly IServiceScopeFactory _scopeFactory;
    private readonly ILogger<ChayPdfNen> _logger;

    public ChayPdfNen(HangDoiPdf hangDoi, IServiceScopeFactory scopeFactory, ILogger<ChayPdfNen> logger)
    {
        _hangDoi = hangDoi;
        _scopeFactory = scopeFactory;
        _logger = logger;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        await foreach (var viec in _hangDoi.DocAsync(stoppingToken))
        {
            try
            {
                using var scope = _scopeFactory.CreateScope();
                var xuatPdf = scope.ServiceProvider.GetRequiredService<XuatPdfHopDong>();
                var (duongDan, soHopDong, vuaTao) = xuatPdf.DamBaoCoPdf(viec.MaTaiKhoan, viec.MaHopDong);
                if (vuaTao) scope.ServiceProvider.GetRequiredService<IHopDongBLL>().BaoPdfSanSang(viec.MaTaiKhoan, soHopDong);
                _logger.LogInformation("Đã xuất PDF hợp đồng {SoHopDong}: {DuongDan}", soHopDong, duongDan);
            }
            catch (Exception exception)
            {
                // Lỗi một việc không được làm dừng job.
                _logger.LogError(exception, "Xuất PDF hợp đồng {MaHopDong} thất bại", viec.MaHopDong);
            }
        }
    }
}
