# CSDL Quản lý bất động sản (SQL Server)

## Cách chạy

Chạy theo thứ tự trong SSMS (mở file rồi nhấn F5):

| File | Nội dung |
|---|---|
| `01_tao_bang.sql` | Tạo database `QuanLyBatDongSan`, 21 bảng, chỉ mục, 9 trigger |
| `02_thu_tuc.sql` | 1 view và 81 stored procedure (chạy lại được) |
| `03_du_lieu_mau.sql` | Dữ liệu mẫu hơn 6.000 bản ghi (chạy lại không trùng) |

Connection string:

```
Server=.\SQLEXPRESS;Database=QuanLyBatDongSan;Trusted_Connection=True;TrustServerCertificate=True
```

Tài khoản mẫu, mật khẩu chung `Abc@123456`: `admin@bds.vn`, `moigioi01@bds.vn` … `moigioi20@bds.vn`, `khach001@bds.vn` … `khach200@bds.vn`.
Mật khẩu băm bằng `PasswordHasher<T>` của ASP.NET Core (không cần cài thêm gói). Nếu bạn dùng BCrypt thì thay chuỗi băm trong file 03.

## Quy ước khi viết API

- **`@MaTaiKhoan`** là người đang đăng nhập. Luôn lấy từ JWT, không nhận từ client.
- **Mã lỗi:** thủ tục ném 50400, 50403, 50404, 50409. HTTP = `SqlException.Number - 50000`, thông báo lỗi là tiếng Việt, trả thẳng cho client được.
- Lỗi ràng buộc của SQL Server: `547` → 400; `2601`, `2627` → 409.
- **Ký hợp đồng:** gọi `usp_MaXacThuc_KiemTra` thành công rồi mới gọi `usp_HopDong_Ky`, truyền đúng `@SoPhienBan` khách đang đọc.
- **`usp_HopDong_GanPdf`** không kiểm tra quyền: chỉ job nền gọi, không mở thành endpoint.
- Thủ tục danh sách trả thêm cột `TongSoDong` để phân trang. Chi tiết căn hộ và chi tiết tin trả **2 bảng kết quả** (thông tin, ảnh); báo cáo tổng quan trả **4 bảng**.
- CSV: API đọc file, gửi JSON vào `usp_DuAn_Nhap` / `usp_CanHo_Nhap`. Có dòng lỗi thì không nhập dòng nào.
- Gửi email, Redis, xuất PDF, lưu file ảnh: làm ở API. CSDL chỉ lưu đường dẫn và thông báo in-app.

Ví dụ gọi bằng ADO.NET:

```csharp
using var cmd = new SqlCommand("usp_TinDang_Duyet", conn) { CommandType = CommandType.StoredProcedure };
cmd.Parameters.AddWithValue("@MaTaiKhoan", userIdFromJwt);
cmd.Parameters.AddWithValue("@MaTinDang", id);
await cmd.ExecuteNonQueryAsync();   // bắt SqlException để đổi ra mã HTTP
```

## Phản biện tài liệu phân tích

### Lỗi logic nghiệp vụ (đã sửa trong CSDL)

| # | Vấn đề trong Word | Hậu quả | Cách xử lý |
|---|---|---|---|
| 1 | Mỗi căn chỉ 1 hợp đồng "Chờ ký / Đã ký", và không có bước kết thúc thuê | Căn đã cho thuê không bao giờ cho thuê lại được | Thêm trạng thái `Đã thanh lý` và `usp_HopDong_ThanhLy` |
| 2 | Quy tắc trên không tính bản `Nháp` | 2 bản nháp cùng giữ 1 căn; hủy một bản thì căn thành "Còn trống" dù bản kia còn | Ràng buộc tính cả `Nháp` |
| 3 | Được sửa điều khoản khi đang `Chờ ký` | Khách có thể ký bản khác với bản vừa đọc | Ký phải kèm số phiên bản |
| 4 | Môi giới tự nhập tỷ lệ hoa hồng (0–100%) | Tự đặt hoa hồng cho mình | Lấy tỷ lệ của môi giới; Admin chỉnh khi duyệt |
| 5 | Không giới hạn tổng tiền hóa đơn | Thu vượt giá trị hợp đồng | Chặn khi lập / sửa hóa đơn |
| 6 | "Sửa giá, **diện tích** thì duyệt lại tin" | Diện tích thuộc căn hộ, môi giới không được sửa | Chỉ áp dụng cho giá và loại giao dịch |

### Thiết kế bảng (đã sửa)

| Word | Sửa thành | Lý do |
|---|---|---|
| `QuanHuyen` bắt buộc | Thêm `PhuongXa` bắt buộc, `QuanHuyen` được rỗng | Đã bỏ cấp huyện từ 01/07/2025 |
| `GiaBan` bắt buộc | Được rỗng, phải có ít nhất 1 trong 2 giá | Căn chỉ cho thuê |
| `FLOAT` cho diện tích, tỷ lệ | `DECIMAL` | `FLOAT` làm sai số khi tính tiền |
| `HopDong` lưu cả `MaTinDang`, `MaCanHo` | Khóa ngoại theo cặp | Không để hai cột lệch nhau |
| `TongTien` nhập tay | Cột tự tính | Luôn khớp tiền trước thuế + thuế |

### Bảng bổ sung (cần thêm vào báo cáo)

| Bảng | Vì sao cần |
|---|---|
| `Quyen`, `VaiTroQuyen` | Word yêu cầu phân quyền theo màn hình và hành động |
| `MaXacThuc` | Đặt lại mật khẩu, xác thực 2 bước, OTP ký hợp đồng |
| `MauHopDong` | "Lập hợp đồng từ mẫu chuẩn" |
| `YeuCauGiaoDich` | Master Plan 6.2: khách gửi yêu cầu mua/thuê |
| `HinhAnhCanHo` | Master Plan 4.2: hình ảnh căn hộ |

### Chưa sửa, bạn quyết định

- **Hoa hồng** được chi trả ngay cả khi khách chưa trả đồng nào. Nếu muốn chặt hơn: chỉ cho chi trả sau khi thu đợt 1.
- **Hợp đồng đã ký không hủy được**, kể cả khi khách không thanh toán: căn kẹt ở "Đã bán".
- **"Doanh thu"** trong Word chưa rõ. Ở đây: tiền trước thuế của hóa đơn đã thanh toán; giá trị hợp đồng hiển thị riêng.
- **Master Plan** (sheet Hạ tầng) ghi tên bảng tiếng Anh (`projects`, `listings`…), khác với Word. CSDL này theo Word.
