# API Quản lý bất động sản

Hệ thống gồm API xây dựng trên ASP.NET Core, Gateway, giao diện web AngularJS và cơ sở dữ liệu SQL Server. Ứng dụng hỗ trợ quản lý dự án, căn hộ và tin đăng; tìm kiếm, gửi yêu cầu mua/thuê; xử lý KYC, ký hợp đồng điện tử bằng OTP, hóa đơn, hoa hồng và báo cáo.

## Cấu trúc

| Thư mục | Nội dung |
|---|---|
| `Model` | `*Model.cs`: dữ liệu vào / ra và kiểm tra đầu vào |
| `DAL` | `*DAL.cs`: mỗi hàm gọi đúng một stored procedure bằng Dapper |
| `BLL` | `*BLL.cs`: nghiệp vụ; `Helper/` có CSV, OTP, mẫu hợp đồng, PDF |
| `API` | Controller, phân quyền, xử lý lỗi, cache, lưu tệp, job PDF, Swagger |
| `Gateway` | Cổng vào chính (Ocelot); đường đi khai báo trong `ocelot.json` |
| `Postman` | Collection và tệp mẫu (`du-an.csv`, `can-ho.csv`, `anh-mau.png`) |

Mỗi chức năng đi theo một đường: `XxxController` → `XxxBLL` → `XxxDAL` → thủ tục `usp_Xxx_...` trong `../database/02_thu_tuc.sql`.

## Dò lỗi

| Mã trả về | Xem ở đâu |
|---|---|
| 400 có tên trường | Ràng buộc trên lớp trong `Model` |
| 400 / 409 / 503 có câu tiếng Việt | `BLL` hoặc lệnh `THROW` trong thủ tục SQL |
| 401 / 403 | `[Authorize]` trên controller; 403 kèm câu cụ thể là do thủ tục kiểm tra chủ sở hữu |
| 404 | Không có bản ghi, hoặc bạn không được xem nó |
| 500 | Khi chạy Development, trường `detail` chứa đầy đủ stack trace; log ở `API/Logs/` |

Lỗi nghiệp vụ từ SQL có số 504xx, mã HTTP = số đó trừ 50000 (`API/GlobalExceptionMiddleware.cs`).

## Cách chạy

1. Tạo CSDL bằng 3 file trong `../database` (bỏ qua nếu đã có `QuanLyBatDongSan`).
2. Nếu SQL Server không phải `.\SQLEXPRESS`, sửa `ConnectionStrings` trong `API/appsettings.json`.
3. Chạy **cả hai** project `API` và `Gateway`:
   - Visual Studio 2026: mở `BatDongSan.sln`, chuột phải Solution → **Configure Startup Projects** → **Multiple startup projects**, đặt `API` và `Gateway` là **Start** (hoặc chọn hồ sơ **Gateway + API** trên thanh chạy nếu có), nhấn F5.
   - Hoặc mở hai terminal: `dotnet run --project API` và `dotnet run --project Gateway`.

| Cổng | Vai trò |
|---|---|
| **5000** | Gateway: web, Postman, Swagger đều gọi vào đây |
| 5080 | API, chỉ gateway cần gọi |

- Swagger: http://localhost:5000/swagger
- Health check: http://localhost:5000/healthz

Gateway chỉ chuyển tiếp `/api`, `/uploads`, `/swagger`, `/healthz`. Đăng nhập, phân quyền, CORS và giới hạn tần suất nằm ở API; gateway gửi IP người gọi qua `X-Forwarded-For`. Thêm đường dẫn mới ngoài bốn nhóm này thì phải khai báo trong `Gateway/ocelot.json`.

Tài khoản mẫu, mật khẩu `Abc@123456`: `admin@bds.vn`, `moigioi01@bds.vn`, `khach001@bds.vn` (đã KYC), `khach181@bds.vn` (chưa nộp KYC).

## Thử trên Swagger

1. Gọi `POST /api/TaiKhoan/dang-nhap`, sao chép `token`.
2. Bấm **Authorize**, dán token (không gõ chữ `Bearer`).
3. Muốn đổi vai trò thì đăng nhập tài khoản khác rồi Authorize lại.

## Thử trên Postman

Import `Postman/BatDongSan.postman_collection.json` rồi chạy lần lượt từ thư mục 0 đến 10; token và các mã được lưu tự động.
Các thư mục sau dùng dữ liệu do thư mục trước tạo ra, nên đừng chạy lẻ khi chưa chạy phần trước.
Request có tải tệp: nếu Postman báo không thấy tệp, vào Body > form-data chọn lại tệp trong thư mục `Postman`.

Collection ghi dữ liệu thử vào CSDL (dự án `PM-...`, tin, hợp đồng, hóa đơn...). Hợp đồng đã ký không xóa được.
Muốn làm lại phần KYC từ đầu, đổi biến `emailKhach` sang `khach182@bds.vn` và đổi `soCccd` trong form-data.

## Kịch bản thử trên Swagger

| Bước | Tài khoản | Gọi |
|---|---|---|
| Đăng tin | Môi giới | `CanHo/tim-kiem` lấy `maCanHo` còn trống → `TinDang/them` với `guiDuyet: true` |
| Kiểm duyệt | Admin | `TinDang/{ma}/duyet` hoặc `tra-lai`; bị trả lại thì môi giới sửa rồi `gui-duyet` |
| Tìm và chọn căn | Khách | `TinDang/tim-cong-khai` → `YeuCau/gui` |
| Nộp KYC | Khách `khach181` | `Kyc/nop` |
| Duyệt KYC | Admin | `Kyc/danh-sach` → `Kyc/{ma}/duyet` hoặc `tu-choi` |
| Lập hợp đồng | Đúng môi giới đăng tin | `HopDong/tao` → `HopDong/{ma}/gui-ky` |
| Ký | Khách trong hợp đồng | `HopDong/chi-tiet/{ma}` → `{ma}/gui-otp` → `{ma}/ky` |
| PDF | Khách, môi giới, Admin | `HopDong/{ma}/tai-pdf` |
| Hóa đơn, hoa hồng | Admin | `HoaDon/lap` → `xac-nhan-thanh-toan`; `HoaHong/danh-sach` → `chi-tra` |
| Báo cáo | Admin | `BaoCao/tong-quan`, `tong-quan/pdf` |

Mã (`maTinDang`, `maHopDong`...) trong JSON mẫu của Swagger chỉ là ví dụ, sửa theo kết quả của bước trước.

## Cấu hình cần biết

- **OTP ký hợp đồng:** chưa có email/SMS. `appsettings.Development.json` bật `Otp:TraVeTrongPhanHoi` nên mã nằm trong phản hồi `gui-otp`. Tắt đi thì `gui-otp` trả 503. Khi triển khai thật, thêm phần gửi mã vào `HopDongBLL.GuiOtp`.
- **Tệp riêng tư:** ảnh KYC và PDF hợp đồng nằm trong `API/App_Data/` (không commit, không truy cập trực tiếp được).
- **Job PDF:** `API/BackgroundJobs/`, hàng đợi trong bộ nhớ. Thiếu tệp thì `tai-pdf` tự tạo lại.
- **PDF:** thư viện QuestPDF, giấy phép Community (miễn phí cho học tập và tổ chức doanh thu dưới 1 triệu USD/năm).

## Giao diện web (AngularJS)

Chạy API trước, rồi nhấp đúp `Web/dangnhap.html`. Đổi địa chỉ API tại `current_url` trong `Web/angular/global.js`.

| Trang | Ai dùng | Nội dung |
|---|---|---|
| `dangnhap.html` | Mọi người | Đăng nhập, có sẵn tài khoản mẫu |
| `timtin.html` | Khách vãng lai, khách hàng | Tìm tin đã duyệt |
| `chitiettin.html` | Mọi người | Chi tiết tin; gửi duyệt, duyệt/trả lại, gửi yêu cầu, lập hợp đồng theo vai trò |
| `index.html`, `duan.html` | Admin, môi giới | Căn hộ, dự án; Admin thêm/sửa/xóa, CSV |
| `tindang.html`, `dangtin.html` | Admin, môi giới | Danh sách tin; môi giới tạo, sửa tin và ảnh |
| `yeucau.html` | Khách hàng, môi giới | Yêu cầu mua/thuê |
| `kyc.html`, `duyetkyc.html` | Khách hàng, Admin | Nộp và duyệt hồ sơ KYC |
| `hopdong.html`, `laphopdong.html`, `chitiethopdong.html` | Theo vai trò | Lập, sửa điều khoản, gửi ký, ký bằng OTP, hủy, thanh lý, PDF |
| `hoadon.html` | Admin, khách hàng | Lập, sửa, xác nhận thu, hủy, PDF |
| `hoahong.html` | Admin, môi giới | Chi trả hoa hồng; doanh thu cá nhân |
| `baocao.html` | Admin | Số liệu tổng hợp, biểu đồ theo tháng, PDF |
| `thongbao.html` | Người đã đăng nhập | Thông báo (mở từ thanh trên cùng) |

Mỗi trang `ten.html` có controller `angular/ten.js` (riêng `index.html` dùng `canho.js`).

`angular/global.js` chứa phần dùng chung: menu theo vai trò, gắn token, báo lỗi, định dạng tiền và ngày, phân trang, tải tệp.

Lưu ý khi sửa giao diện: bên trong `ng-if` / `ng-repeat`, `ng-model` phải có dấu chấm (`form.ten`, không phải `ten`) và nút đóng hộp thoại phải gọi hàm của controller, nếu không giá trị chỉ ghi vào scope con.

### Đi thử trọn luồng trên web

1. `moigioi01`: ở Căn hộ bấm **Đăng tin** → Lưu tin → **Xem tin** → **Gửi duyệt**.
2. `admin`: **Duyệt tin** → mở tin → **Phê duyệt**.
3. `khach181`: **Xác minh KYC** → nộp hồ sơ (chọn 2 ảnh bất kỳ).
4. `admin`: **Duyệt KYC** (hồ sơ mới ở trang cuối) → **Xác minh**.
5. `khach181`: tìm tin vừa duyệt → **Gửi yêu cầu**.
6. `moigioi01`: **Yêu cầu** → **Lập hợp đồng** (email `khach181@bds.vn`) → **Gửi ký**.
7. `khach181`: **Hợp đồng** → **Nhận mã OTP** → **Ký hợp đồng** → **Tải PDF**.
8. `admin`: **Hóa đơn** → **Lập hóa đơn** → **Đã thu**; **Hoa hồng** → **Chi trả**; xem **Báo cáo**.

Ảnh trong `Web/img/` là ảnh minh họa lấy từ Wikimedia Commons (giấy phép CC BY, phải giữ ghi nguồn ở [NGUON.md](Web/img/NGUON.md)).

## Đã làm

1. Dự án và căn hộ: CRUD, xóa mềm, tìm kiếm, CSV, cache.
2. Tin đăng: tạo, sửa, ảnh, gửi duyệt, phê duyệt, trả lại, lịch sử.
3. Khách: tìm công khai, xem chi tiết, gửi yêu cầu mua/thuê.
4. KYC: nộp, xem, duyệt, từ chối.
5. Hợp đồng: lập từ mẫu, phiên bản, gửi ký, ký bằng OTP, hủy, thanh lý, xuất PDF.
6. Hóa đơn và hoa hồng; doanh thu cá nhân của môi giới; hóa đơn PDF.
7. Báo cáo tổng quan và PDF; thông báo trong ứng dụng.

Redis đang tắt (dùng cache trong bộ nhớ); bật bằng `Redis:Enabled` trong `appsettings.json`.

## Chưa làm

Đăng ký, đặt lại mật khẩu, xác thực 2 bước; quản lý tài khoản, phân quyền theo màn hình; quản lý khách hàng và môi giới; tra cứu nhật ký hệ thống; gửi email; unit test, Docker, CI/CD.
