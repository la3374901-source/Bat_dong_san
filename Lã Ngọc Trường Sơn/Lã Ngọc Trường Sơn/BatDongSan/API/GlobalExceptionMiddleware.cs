using BLL.Helper;
using Microsoft.Data.SqlClient;

namespace API;

public sealed class GlobalExceptionMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<GlobalExceptionMiddleware> _logger;
    private readonly IHostEnvironment _environment;

    public GlobalExceptionMiddleware(
        RequestDelegate next,
        ILogger<GlobalExceptionMiddleware> logger,
        IHostEnvironment environment)
    {
        _next = next;
        _logger = logger;
        _environment = environment;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        try
        {
            await _next(context);
        }
        catch (Exception exception)
        {
            if (context.Response.HasStarted)
            {
                throw;
            }

            var (statusCode, title, detail) = PhanLoai(exception);
            if (statusCode >= 500)
            {
                _logger.LogError(exception, "Lỗi chưa xử lý tại {Method} {Path}",
                    context.Request.Method, context.Request.Path);
            }
            else
            {
                _logger.LogWarning("Từ chối {Method} {Path}: {StatusCode} - {Message}",
                    context.Request.Method, context.Request.Path, statusCode, exception.Message);
            }

            context.Response.Clear();
            await ErrorResponse.GhiAsync(context, statusCode, title, detail);
        }
    }

    private (int StatusCode, string Title, string Detail) PhanLoai(Exception exception) => exception switch
    {
        // Lỗi nghiệp vụ do stored procedure ném: 50400/50403/50404/50409
        SqlException { Number: >= 50400 and < 50500 } sql =>
            (sql.Number - 50000, TieuDe(sql.Number - 50000), sql.Message),
        SqlException { Number: 547 } => (400, TieuDe(400), "Dữ liệu vi phạm ràng buộc của cơ sở dữ liệu."),
        SqlException { Number: 2601 or 2627 } => (409, TieuDe(409), "Dữ liệu bị trùng với bản ghi đã có."),
        NghiepVuException loi => (loi.MaTrangThai, TieuDe(loi.MaTrangThai), loi.Message),
        KeyNotFoundException => (404, TieuDe(404), exception.Message),
        ArgumentException => (400, TieuDe(400), exception.Message),
        BadHttpRequestException bad => (bad.StatusCode, TieuDe(bad.StatusCode), bad.Message),
        _ => (500, TieuDe(500), _environment.IsDevelopment()
            ? exception.ToString()
            : "Đã có lỗi xảy ra phía máy chủ. Vui lòng thử lại sau.")
    };

    private static string TieuDe(int statusCode) => statusCode switch
    {
        400 => "Bad Request",
        401 => "Unauthorized",
        403 => "Forbidden",
        404 => "Not Found",
        409 => "Conflict",
        503 => "Service Unavailable",
        _ => statusCode >= 500 ? "Internal Server Error" : "Error"
    };
}
