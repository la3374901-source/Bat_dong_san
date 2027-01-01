using System.Threading.Channels;

namespace API.BackgroundJobs;

public sealed record CongViecPdf(int MaTaiKhoan, int MaHopDong);

/// <summary>
/// Hàng đợi trong bộ nhớ. Tắt ứng dụng thì việc đang chờ bị mất, nhưng không sao:
/// API tải PDF sẽ tự tạo lại khi chưa có tệp.
/// </summary>
public sealed class HangDoiPdf
{
    private readonly Channel<CongViecPdf> _kenh = Channel.CreateUnbounded<CongViecPdf>();

    public void Them(CongViecPdf congViec) => _kenh.Writer.TryWrite(congViec);

    public IAsyncEnumerable<CongViecPdf> DocAsync(CancellationToken cancellationToken) =>
        _kenh.Reader.ReadAllAsync(cancellationToken);
}
