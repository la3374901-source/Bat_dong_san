using System.Reflection;
using Microsoft.Extensions.Options;
using Microsoft.OpenApi.Models;
using Swashbuckle.AspNetCore.SwaggerGen;

namespace API.OpenApi;

public sealed class ConfigureSwaggerOptions : IConfigureOptions<SwaggerGenOptions>
{
    public void Configure(SwaggerGenOptions options)
    {
        options.SwaggerDoc("v1", new OpenApiInfo
        {
            Title = "API Quản lý bất động sản",
            Version = "v1",
            Description = "Đăng nhập tại /api/TaiKhoan/dang-nhap, bấm Authorize và dán token (không gõ chữ Bearer).<br/>" +
                          "Tài khoản mẫu (mật khẩu Abc@123456): admin@bds.vn, moigioi01@bds.vn, khach001@bds.vn (đã KYC), khach181@bds.vn (chưa nộp)."
        });

        var bearer = new OpenApiSecurityScheme
        {
            Type = SecuritySchemeType.Http,
            Scheme = "bearer",
            BearerFormat = "JWT",
            Description = "Dán token lấy từ API đăng nhập.",
            Reference = new OpenApiReference { Type = ReferenceType.SecurityScheme, Id = "Bearer" }
        };
        options.SchemaFilter<ViDuJsonFilter>();
        options.AddSecurityDefinition("Bearer", bearer);
        options.AddSecurityRequirement(new OpenApiSecurityRequirement { [bearer] = Array.Empty<string>() });

        var xml = Path.Combine(AppContext.BaseDirectory, $"{Assembly.GetExecutingAssembly().GetName().Name}.xml");
        options.IncludeXmlComments(xml, includeControllerXmlComments: true);
    }
}
