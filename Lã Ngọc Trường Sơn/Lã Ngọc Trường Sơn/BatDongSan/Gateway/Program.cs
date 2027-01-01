using Ocelot.DependencyInjection;
using Ocelot.Middleware;

// Cổng vào chính (5000): web, Postman và Swagger đều gọi vào đây, gateway chuyển tiếp sang API (5080).
// Đường đi được khai báo trong ocelot.json. Đăng nhập, phân quyền, CORS và giới hạn tần suất do API xử lý.
var builder = WebApplication.CreateBuilder(args);

builder.Configuration.AddJsonFile("ocelot.json", optional: false, reloadOnChange: true);
builder.Services.AddOcelot(builder.Configuration);

var app = builder.Build();

await app.UseOcelot();
app.Run();
