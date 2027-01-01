using System.Text;
using System.Threading.RateLimiting;
using API;
using API.BackgroundJobs;
using API.HealthChecks;
using API.Helpers;
using API.OpenApi;
using BLL;
using DAL;
using DAL.Helper;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.HttpOverrides;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;
using Serilog;
using Serilog.Formatting.Compact;
using Swashbuckle.AspNetCore.SwaggerGen;

Console.OutputEncoding = Encoding.UTF8;

var builder = WebApplication.CreateBuilder(args);

builder.Host.UseSerilog((context, services, configuration) => configuration
    .ReadFrom.Configuration(context.Configuration)
    .ReadFrom.Services(services)
    .Enrich.FromLogContext()
    .WriteTo.Console()
    .WriteTo.File(
        new RenderedCompactJsonFormatter(),
        "Logs/app_log_.json",
        rollingInterval: RollingInterval.Day,
        retainedFileCountLimit: 30,
        shared: true));

builder.Services.AddCors(options => options.AddPolicy("AllowAll", policy => policy
    .AllowAnyOrigin()
    .AllowAnyMethod()
    .AllowAnyHeader()));

builder.Services.AddTransient<IDatabaseHelper, DatabaseHelper>();
builder.Services.AddTransient<ITaiKhoanDAL, TaiKhoanDAL>();
builder.Services.AddTransient<ITaiKhoanBLL, TaiKhoanBLL>();
builder.Services.AddTransient<IDuAnDAL, DuAnDAL>();
builder.Services.AddTransient<IDuAnBLL, DuAnBLL>();
builder.Services.AddTransient<ICanHoDAL, CanHoDAL>();
builder.Services.AddTransient<ICanHoBLL, CanHoBLL>();
builder.Services.AddTransient<ITinDangDAL, TinDangDAL>();
builder.Services.AddTransient<ITinDangBLL, TinDangBLL>();
builder.Services.AddTransient<IYeuCauDAL, YeuCauDAL>();
builder.Services.AddTransient<IYeuCauBLL, YeuCauBLL>();
builder.Services.AddTransient<IKhachHangDAL, KhachHangDAL>();
builder.Services.AddTransient<IKhachHangBLL, KhachHangBLL>();
builder.Services.AddTransient<IKycDAL, KycDAL>();
builder.Services.AddTransient<IKycBLL, KycBLL>();
builder.Services.AddTransient<IHopDongDAL, HopDongDAL>();
builder.Services.AddTransient<IHopDongBLL, HopDongBLL>();
builder.Services.AddTransient<IMaXacThucDAL, MaXacThucDAL>();
builder.Services.AddTransient<IHoaDonDAL, HoaDonDAL>();
builder.Services.AddTransient<IHoaDonBLL, HoaDonBLL>();
builder.Services.AddTransient<IHoaHongDAL, HoaHongDAL>();
builder.Services.AddTransient<IHoaHongBLL, HoaHongBLL>();
builder.Services.AddTransient<IBaoCaoDAL, BaoCaoDAL>();
builder.Services.AddTransient<IBaoCaoBLL, BaoCaoBLL>();
builder.Services.AddTransient<IThongBaoDAL, ThongBaoDAL>();
builder.Services.AddTransient<IThongBaoBLL, ThongBaoBLL>();
builder.Services.AddSingleton<BoNhoDemDanhMuc>();
builder.Services.AddSingleton<LuuTruTep>();
builder.Services.AddTransient<XuatPdfHopDong>();
builder.Services.AddSingleton<HangDoiPdf>();
builder.Services.AddHostedService<ChayPdfNen>();

if (builder.Configuration.GetValue<bool>("Redis:Enabled"))
{
    builder.Services.AddStackExchangeRedisCache(options =>
    {
        options.Configuration = builder.Configuration.GetConnectionString("RedisConnection") ?? "localhost:6379";
        options.InstanceName = "BatDongSan_";
    });
}
else
{
    // Máy chưa cài Redis vẫn chạy được; bật Redis:Enabled khi triển khai thật.
    builder.Services.AddDistributedMemoryCache();
}

builder.Services.AddRateLimiter(options =>
{
    options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    options.OnRejected = async (context, _) => await ErrorResponse.GhiAsync(
        context.HttpContext, StatusCodes.Status429TooManyRequests, "Too Many Requests",
        "Bạn đã gọi API quá số lần cho phép. Vui lòng thử lại sau.");

    static string Ip(HttpContext context) => context.Connection.RemoteIpAddress?.ToString() ?? "anonymous";
    static FixedWindowRateLimiterOptions MoiPhut(int soLan) => new() { PermitLimit = soLan, Window = TimeSpan.FromMinutes(1) };

    options.GlobalLimiter = PartitionedRateLimiter.Create<HttpContext, string>(
        context => RateLimitPartition.GetFixedWindowLimiter(Ip(context), _ => MoiPhut(300)));
    // Đăng nhập siết chặt hơn để chống dò mật khẩu.
    options.AddPolicy("DangNhap", context => RateLimitPartition.GetFixedWindowLimiter(Ip(context), _ => MoiPhut(30)));
    // Tạo và nhập OTP: chống spam mã và dò mã.
    options.AddPolicy("MaOtp", context => RateLimitPartition.GetFixedWindowLimiter(Ip(context), _ => MoiPhut(10)));
});

var secret = builder.Configuration["AppSettings:Secret"]
    ?? throw new InvalidOperationException("Chưa cấu hình AppSettings:Secret.");
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme).AddJwtBearer(options =>
{
    options.MapInboundClaims = false;
    options.TokenValidationParameters = new TokenValidationParameters
    {
        ValidateIssuerSigningKey = true,
        IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(secret)),
        ValidateIssuer = false,
        ValidateAudience = false,
        ClockSkew = TimeSpan.Zero,
        NameClaimType = "name",
        RoleClaimType = "role"
    };
    options.Events = new JwtBearerEvents
    {
        OnChallenge = async context =>
        {
            context.HandleResponse();
            await ErrorResponse.GhiAsync(context.HttpContext, 401, "Unauthorized",
                "Chưa đăng nhập, token sai hoặc đã hết hạn.");
        },
        OnForbidden = context => ErrorResponse.GhiAsync(context.HttpContext, 403, "Forbidden",
            "Vai trò của bạn không được thực hiện chức năng này.")
    };
});
builder.Services.AddAuthorization();

// AddControllersAsServices: thiếu đăng ký DI cho controller thì báo lỗi ngay khi khởi động.
builder.Services.AddControllers().AddControllersAsServices().ConfigureApiBehaviorOptions(options =>
    options.InvalidModelStateResponseFactory = context =>
    {
        var loi = context.ModelState
            .SelectMany(x => x.Value!.Errors.Select(e => $"{x.Key}: {e.ErrorMessage}"));
        return new BadRequestObjectResult(ErrorResponse.Tao(
            context.HttpContext, 400, "Bad Request", string.Join(" | ", loi)));
    });
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddTransient<IConfigureOptions<SwaggerGenOptions>, ConfigureSwaggerOptions>();
builder.Services.AddSwaggerGen();

builder.Services.AddHealthChecks().AddCheck<SqlServerHealthCheck>("sql_server");

var app = builder.Build();

// Đứng sau gateway: lấy IP người gọi từ X-Forwarded-For (chỉ tin khi gửi từ chính máy này).
app.UseForwardedHeaders(new ForwardedHeadersOptions { ForwardedHeaders = ForwardedHeaders.XForwardedFor });
// Ghi log bên ngoài middleware xử lý lỗi để log đúng mã HTTP cuối cùng (401/404/409, không phải 500).
app.UseSerilogRequestLogging(options =>
    options.MessageTemplate = "HTTP {RequestMethod} {RequestPath} trả về {StatusCode} trong {Elapsed:0.0000} ms");
// Bắt lỗi phát sinh từ toàn bộ middleware và controller phía sau.
app.UseMiddleware<GlobalExceptionMiddleware>();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI(options =>
    {
        options.SwaggerEndpoint("/swagger/v1/swagger.json", "Bất động sản API v1");
        options.EnablePersistAuthorization();
    });
}

app.UseStaticFiles(new StaticFileOptions
{
    OnPrepareResponse = context => context.Context.Response.Headers["X-Content-Type-Options"] = "nosniff"
});
app.UseRouting();
app.UseCors("AllowAll");
app.UseRateLimiter();
app.UseAuthentication();
app.UseAuthorization();

app.MapHealthChecks("/healthz");
app.MapControllers();

app.Run();

public partial class Program { }
