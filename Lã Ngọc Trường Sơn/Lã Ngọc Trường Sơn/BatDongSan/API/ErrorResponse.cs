using System.Text.Encodings.Web;
using System.Text.Json;

namespace API;

/// <summary>Phản hồi lỗi thống nhất cho toàn bộ API.</summary>
public sealed class ErrorResponse
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web)
    {
        Encoder = JavaScriptEncoder.UnsafeRelaxedJsonEscaping
    };

    public int StatusCode { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Detail { get; set; } = string.Empty;
    public string? Instance { get; set; }
    public DateTime Timestamp { get; set; } = DateTime.UtcNow;
    public string? TraceId { get; set; }

    public static ErrorResponse Tao(HttpContext context, int statusCode, string title, string detail) => new()
    {
        StatusCode = statusCode,
        Title = title,
        Detail = detail,
        Instance = context.Request.Path.Value,
        TraceId = context.TraceIdentifier
    };

    public static Task GhiAsync(HttpContext context, int statusCode, string title, string detail)
    {
        context.Response.StatusCode = statusCode;
        return context.Response.WriteAsJsonAsync(
            Tao(context, statusCode, title, detail), JsonOptions, "application/problem+json; charset=utf-8");
    }
}
