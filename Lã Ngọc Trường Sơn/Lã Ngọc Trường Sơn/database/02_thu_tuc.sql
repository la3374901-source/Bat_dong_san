/* =====================================================================
   02. View và stored procedure (chạy lại được nhiều lần)
   Lỗi nghiệp vụ: 50400, 50403, 50404, 50409  ->  HTTP = SqlException.Number - 50000
   @MaTaiKhoan = người đang đăng nhập, API lấy từ JWT, KHÔNG nhận từ client.
   ===================================================================== */
USE QuanLyBatDongSan;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* ===================== View và thủ tục dùng chung ===================== */
-- Người dùng đang hoạt động: vai trò và mã môi giới / khách hàng tương ứng
CREATE OR ALTER VIEW vw_NguoiDung AS
SELECT t.MaTaiKhoan, v.KyHieuVaiTro,
       CASE WHEN v.KyHieuVaiTro = 'MOI_GIOI'   THEN m.MaMoiGioi   END AS MaMoiGioi,
       CASE WHEN v.KyHieuVaiTro = 'KHACH_HANG' THEN k.MaKhachHang END AS MaKhachHang
FROM TaiKhoan t
JOIN VaiTro v ON v.MaVaiTro = t.MaVaiTro
LEFT JOIN MoiGioi m ON m.MaTaiKhoan = t.MaTaiKhoan AND m.TrangThaiHoatDong = 1
LEFT JOIN KhachHang k ON k.MaTaiKhoan = t.MaTaiKhoan
WHERE t.TrangThaiHoatDong = 1;
GO
CREATE OR ALTER PROCEDURE usp_NhatKy_Ghi
    @MaTaiKhoan INT, @HanhDong VARCHAR(50), @TenDoiTuong VARCHAR(50), @MaDoiTuong INT,
    @GiaTriCu NVARCHAR(MAX) = NULL, @GiaTriMoi NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT NhatKyHeThong (MaTaiKhoan, HanhDong, TenDoiTuong, MaDoiTuong, GiaTriCu, GiaTriMoi)
    VALUES (@MaTaiKhoan, @HanhDong, @TenDoiTuong, @MaDoiTuong, @GiaTriCu, @GiaTriMoi);
END
GO
CREATE OR ALTER PROCEDURE usp_ThongBao_Gui @MaTaiKhoan INT, @TieuDe NVARCHAR(200), @NoiDung NVARCHAR(1000)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT ThongBao (MaTaiKhoan, TieuDe, NoiDung) VALUES (@MaTaiKhoan, @TieuDe, @NoiDung);
END
GO
CREATE OR ALTER PROCEDURE usp_ThongBao_GuiAdmin @TieuDe NVARCHAR(200), @NoiDung NVARCHAR(1000)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT ThongBao (MaTaiKhoan, TieuDe, NoiDung)
    SELECT t.MaTaiKhoan, @TieuDe, @NoiDung
    FROM TaiKhoan t JOIN VaiTro v ON v.MaVaiTro = t.MaVaiTro
    WHERE v.KyHieuVaiTro = 'QUAN_TRI' AND t.TrangThaiHoatDong = 1;
END
GO

/* ===================== Tài khoản, đăng nhập ===================== */
CREATE OR ALTER PROCEDURE usp_TaiKhoan_DangKy      -- khách hàng tự đăng ký
    @Email VARCHAR(100), @MatKhauBam VARCHAR(255), @HoTen NVARCHAR(100), @SoDienThoai VARCHAR(15)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF EXISTS (SELECT 1 FROM TaiKhoan WHERE Email = @Email) THROW 50409, N'Email đã được sử dụng.', 1;
    BEGIN TRAN;
    INSERT TaiKhoan (Email, MatKhauBam, HoTen, SoDienThoai, MaVaiTro)
    SELECT @Email, @MatKhauBam, @HoTen, @SoDienThoai, MaVaiTro FROM VaiTro WHERE KyHieuVaiTro = 'KHACH_HANG';
    DECLARE @Ma INT = SCOPE_IDENTITY();
    INSERT KhachHang (MaTaiKhoan) VALUES (@Ma);
    COMMIT;
    SELECT @Ma AS MaTaiKhoan;
END
GO
CREATE OR ALTER PROCEDURE usp_TaiKhoan_LayTheoEmail @Email VARCHAR(100)     -- dùng khi đăng nhập
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.MaTaiKhoan, t.Email, t.MatKhauBam, t.HoTen, t.SoDienThoai, v.KyHieuVaiTro,
           t.BatXacThuc2Lop, t.TrangThaiHoatDong, m.MaMoiGioi, k.MaKhachHang
    FROM TaiKhoan t
    JOIN VaiTro v ON v.MaVaiTro = t.MaVaiTro
    LEFT JOIN MoiGioi m ON m.MaTaiKhoan = t.MaTaiKhoan
    LEFT JOIN KhachHang k ON k.MaTaiKhoan = t.MaTaiKhoan
    WHERE t.Email = @Email;
END
GO
CREATE OR ALTER PROCEDURE usp_TaiKhoan_DoiMatKhau @MaTaiKhoan INT, @MatKhauBam VARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    UPDATE TaiKhoan SET MatKhauBam = @MatKhauBam WHERE MaTaiKhoan = @MaTaiKhoan;
    IF @@ROWCOUNT = 0 THROW 50404, N'Không tìm thấy tài khoản.', 1;
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'DOI_MAT_KHAU', 'TaiKhoan', @MaTaiKhoan;
END
GO
CREATE OR ALTER PROCEDURE usp_TaiKhoan_BatTat2Lop @MaTaiKhoan INT, @Bat BIT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE TaiKhoan SET BatXacThuc2Lop = @Bat WHERE MaTaiKhoan = @MaTaiKhoan;
END
GO
CREATE OR ALTER PROCEDURE usp_TaiKhoan_Tao
    @MaTaiKhoan INT, @Email VARCHAR(100), @MatKhauBam VARCHAR(255), @HoTen NVARCHAR(100),
    @SoDienThoai VARCHAR(15), @KyHieuVaiTro VARCHAR(20), @SoChungChi VARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được tạo tài khoản.', 1;
    IF EXISTS (SELECT 1 FROM TaiKhoan WHERE Email = @Email) THROW 50409, N'Email đã được sử dụng.', 1;
    DECLARE @MaVaiTro INT = (SELECT MaVaiTro FROM VaiTro WHERE KyHieuVaiTro = @KyHieuVaiTro);
    IF @MaVaiTro IS NULL THROW 50400, N'Vai trò không hợp lệ.', 1;
    IF @KyHieuVaiTro = 'MOI_GIOI' AND NULLIF(@SoChungChi, '') IS NULL THROW 50400, N'Môi giới phải có số chứng chỉ.', 1;

    BEGIN TRAN;
    INSERT TaiKhoan (Email, MatKhauBam, HoTen, SoDienThoai, MaVaiTro)
    VALUES (@Email, @MatKhauBam, @HoTen, @SoDienThoai, @MaVaiTro);
    DECLARE @Ma INT = SCOPE_IDENTITY();
    IF @KyHieuVaiTro = 'MOI_GIOI'   INSERT MoiGioi (MaTaiKhoan, SoChungChi) VALUES (@Ma, @SoChungChi);
    IF @KyHieuVaiTro = 'KHACH_HANG' INSERT KhachHang (MaTaiKhoan) VALUES (@Ma);
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'TAO_TAI_KHOAN', 'TaiKhoan', @Ma;
    COMMIT;
    SELECT @Ma AS MaTaiKhoan;
END
GO
CREATE OR ALTER PROCEDURE usp_TaiKhoan_CapNhat
    @MaTaiKhoan INT, @MaTaiKhoanSua INT, @HoTen NVARCHAR(100), @SoDienThoai VARCHAR(15)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF @MaTaiKhoan <> @MaTaiKhoanSua AND NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI')
        THROW 50403, N'Bạn chỉ được sửa thông tin của mình.', 1;
    UPDATE TaiKhoan SET HoTen = @HoTen, SoDienThoai = @SoDienThoai WHERE MaTaiKhoan = @MaTaiKhoanSua;
    IF @@ROWCOUNT = 0 THROW 50404, N'Không tìm thấy tài khoản.', 1;
END
GO
CREATE OR ALTER PROCEDURE usp_TaiKhoan_GanVaiTro
    @MaTaiKhoan INT, @MaTaiKhoanSua INT, @KyHieuVaiTro VARCHAR(20), @SoChungChi VARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được gán vai trò.', 1;
    IF @MaTaiKhoan = @MaTaiKhoanSua THROW 50409, N'Không tự đổi vai trò của chính mình.', 1;
    DECLARE @MaVaiTro INT = (SELECT MaVaiTro FROM VaiTro WHERE KyHieuVaiTro = @KyHieuVaiTro);
    IF @MaVaiTro IS NULL THROW 50400, N'Vai trò không hợp lệ.', 1;
    IF @KyHieuVaiTro = 'MOI_GIOI' AND NOT EXISTS (SELECT 1 FROM MoiGioi WHERE MaTaiKhoan = @MaTaiKhoanSua)
       AND NULLIF(@SoChungChi, '') IS NULL THROW 50400, N'Môi giới phải có số chứng chỉ.', 1;

    BEGIN TRAN;
    UPDATE TaiKhoan SET MaVaiTro = @MaVaiTro WHERE MaTaiKhoan = @MaTaiKhoanSua;
    IF @@ROWCOUNT = 0 THROW 50404, N'Không tìm thấy tài khoản.', 1;
    IF @KyHieuVaiTro = 'MOI_GIOI' AND NOT EXISTS (SELECT 1 FROM MoiGioi WHERE MaTaiKhoan = @MaTaiKhoanSua)
        INSERT MoiGioi (MaTaiKhoan, SoChungChi) VALUES (@MaTaiKhoanSua, @SoChungChi);
    IF @KyHieuVaiTro = 'KHACH_HANG' AND NOT EXISTS (SELECT 1 FROM KhachHang WHERE MaTaiKhoan = @MaTaiKhoanSua)
        INSERT KhachHang (MaTaiKhoan) VALUES (@MaTaiKhoanSua);
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'GAN_VAI_TRO', 'TaiKhoan', @MaTaiKhoanSua;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_TaiKhoan_KhoaMo @MaTaiKhoan INT, @MaTaiKhoanSua INT, @HoatDong BIT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được khóa/mở tài khoản.', 1;
    IF @MaTaiKhoan = @MaTaiKhoanSua THROW 50409, N'Không tự khóa tài khoản của mình.', 1;
    UPDATE TaiKhoan SET TrangThaiHoatDong = @HoatDong WHERE MaTaiKhoan = @MaTaiKhoanSua;
    IF @@ROWCOUNT = 0 THROW 50404, N'Không tìm thấy tài khoản.', 1;
    DECLARE @Moi NVARCHAR(MAX) = (SELECT @HoatDong AS TrangThaiHoatDong FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'KHOA_MO_TAI_KHOAN', 'TaiKhoan', @MaTaiKhoanSua, NULL, @Moi;
END
GO
CREATE OR ALTER PROCEDURE usp_TaiKhoan_TimKiem
    @MaTaiKhoan INT, @TuKhoa NVARCHAR(100) = NULL, @KyHieuVaiTro VARCHAR(20) = NULL, @Trang INT = 1, @SoDong INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được xem danh sách tài khoản.', 1;
    SET @Trang = IIF(@Trang > 0, @Trang, 1); SET @SoDong = IIF(@SoDong BETWEEN 1 AND 10000, @SoDong, 20);
    DECLARE @k NVARCHAR(110) = N'%' + @TuKhoa + N'%';
    SELECT t.MaTaiKhoan, t.Email, t.HoTen, t.SoDienThoai, v.KyHieuVaiTro, v.TenVaiTro, t.TrangThaiHoatDong, t.NgayTao,
           COUNT(*) OVER() AS TongSoDong
    FROM TaiKhoan t JOIN VaiTro v ON v.MaVaiTro = t.MaVaiTro
    WHERE (@KyHieuVaiTro IS NULL OR v.KyHieuVaiTro = @KyHieuVaiTro)
      AND (@TuKhoa IS NULL OR t.HoTen COLLATE Latin1_General_100_CI_AI LIKE @k OR t.Email LIKE @k OR t.SoDienThoai LIKE @k)
    ORDER BY t.MaTaiKhoan DESC
    OFFSET (@Trang - 1) * @SoDong ROWS FETCH NEXT @SoDong ROWS ONLY;
END
GO

/* ===================== Mã dùng một lần (OTP, đặt lại mật khẩu) ===================== */
CREATE OR ALTER PROCEDURE usp_MaXacThuc_Tao
    @MaTaiKhoan INT, @MucDich VARCHAR(20), @MaBam VARCHAR(128), @MaThamChieu INT = NULL, @HieuLucPhut INT = 5
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRAN;
    UPDATE MaXacThuc SET DaDung = 1 WHERE MaTaiKhoan = @MaTaiKhoan AND MucDich = @MucDich AND DaDung = 0;
    INSERT MaXacThuc (MaTaiKhoan, MucDich, MaThamChieu, MaBam, HetHan)
    VALUES (@MaTaiKhoan, @MucDich, @MaThamChieu, @MaBam, DATEADD(MINUTE, @HieuLucPhut, SYSDATETIME()));
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_MaXacThuc_KiemTra    -- đúng: chạy êm; sai/hết hạn: lỗi 50400 (tối đa 5 lần thử)
    @MaTaiKhoan INT, @MucDich VARCHAR(20), @MaBam VARCHAR(128), @MaThamChieu INT = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @Id INT, @Bam VARCHAR(128), @Sai INT;
    BEGIN TRAN;
    SELECT TOP (1) @Id = MaXT, @Bam = MaBam, @Sai = SoLanSai
    FROM MaXacThuc WITH (UPDLOCK)
    WHERE MaTaiKhoan = @MaTaiKhoan AND MucDich = @MucDich AND DaDung = 0 AND HetHan > SYSDATETIME()
      AND ISNULL(MaThamChieu, 0) = ISNULL(@MaThamChieu, 0)
    ORDER BY MaXT DESC;

    IF @Id IS NULL OR @Sai >= 5
    BEGIN
        COMMIT;
        THROW 50400, N'Mã đã hết hạn hoặc bị khóa, hãy yêu cầu mã mới.', 1;
    END
    IF @Bam COLLATE Latin1_General_BIN2 <> @MaBam COLLATE Latin1_General_BIN2
    BEGIN
        UPDATE MaXacThuc SET SoLanSai += 1 WHERE MaXT = @Id;
        COMMIT;   -- phải lưu số lần sai trước khi báo lỗi
        THROW 50400, N'Mã xác thực không đúng.', 1;
    END
    UPDATE MaXacThuc SET DaDung = 1 WHERE MaXT = @Id;
    COMMIT;
END
GO

/* ===================== Phân quyền ===================== */
CREATE OR ALTER PROCEDURE usp_Quyen_CuaTaiKhoan @MaTaiKhoan INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT q.MaQuyen, q.ManHinh, q.HanhDong
    FROM TaiKhoan t
    JOIN VaiTroQuyen vq ON vq.MaVaiTro = t.MaVaiTro
    JOIN Quyen q ON q.MaQuyen = vq.MaQuyen
    WHERE t.MaTaiKhoan = @MaTaiKhoan AND t.TrangThaiHoatDong = 1
    ORDER BY q.ManHinh, q.HanhDong;
END
GO
CREATE OR ALTER PROCEDURE usp_VaiTro_DanhSachQuyen @MaVaiTro INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT q.MaQuyen, q.ManHinh, q.HanhDong, q.MoTa, CAST(IIF(vq.MaQuyen IS NULL, 0, 1) AS BIT) AS DuocPhep
    FROM Quyen q
    LEFT JOIN VaiTroQuyen vq ON vq.MaQuyen = q.MaQuyen AND vq.MaVaiTro = @MaVaiTro
    ORDER BY q.ManHinh, q.HanhDong;
END
GO
CREATE OR ALTER PROCEDURE usp_VaiTro_GanQuyen @MaTaiKhoan INT, @MaVaiTro INT, @MaQuyen INT, @DuocPhep BIT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được phân quyền.', 1;
    IF @DuocPhep = 0
        DELETE VaiTroQuyen WHERE MaVaiTro = @MaVaiTro AND MaQuyen = @MaQuyen;
    ELSE IF NOT EXISTS (SELECT 1 FROM VaiTroQuyen WHERE MaVaiTro = @MaVaiTro AND MaQuyen = @MaQuyen)
        INSERT VaiTroQuyen (MaVaiTro, MaQuyen) VALUES (@MaVaiTro, @MaQuyen);
    DECLARE @Moi NVARCHAR(MAX) = (SELECT @MaQuyen AS MaQuyen, @DuocPhep AS DuocPhep FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'PHAN_QUYEN', 'VaiTro', @MaVaiTro, NULL, @Moi;
END
GO

/* ===================== Môi giới, khách hàng ===================== */
CREATE OR ALTER PROCEDURE usp_MoiGioi_TimKiem
    @MaTaiKhoan INT, @TuKhoa NVARCHAR(100) = NULL, @Trang INT = 1, @SoDong INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được xem danh sách môi giới.', 1;
    SET @Trang = IIF(@Trang > 0, @Trang, 1); SET @SoDong = IIF(@SoDong BETWEEN 1 AND 10000, @SoDong, 20);
    DECLARE @k NVARCHAR(110) = N'%' + @TuKhoa + N'%';
    SELECT m.MaMoiGioi, m.MaTaiKhoan, t.HoTen, t.Email, t.SoDienThoai, m.SoChungChi, m.TyLeHoaHongMacDinh,
           m.TrangThaiHoatDong, COUNT(*) OVER() AS TongSoDong
    FROM MoiGioi m JOIN TaiKhoan t ON t.MaTaiKhoan = m.MaTaiKhoan
    WHERE @TuKhoa IS NULL OR t.HoTen COLLATE Latin1_General_100_CI_AI LIKE @k OR t.Email LIKE @k
          OR t.SoDienThoai LIKE @k OR m.SoChungChi LIKE @k
    ORDER BY m.MaMoiGioi DESC
    OFFSET (@Trang - 1) * @SoDong ROWS FETCH NEXT @SoDong ROWS ONLY;
END
GO
CREATE OR ALTER PROCEDURE usp_MoiGioi_CapNhat
    @MaTaiKhoan INT, @MaMoiGioi INT, @SoChungChi VARCHAR(50), @TyLeHoaHongMacDinh DECIMAL(5,2), @TrangThaiHoatDong BIT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được sửa môi giới.', 1;
    DECLARE @Cu NVARCHAR(MAX) = (SELECT SoChungChi, TyLeHoaHongMacDinh, TrangThaiHoatDong FROM MoiGioi
                                 WHERE MaMoiGioi = @MaMoiGioi FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
    IF @Cu IS NULL THROW 50404, N'Không tìm thấy môi giới.', 1;
    BEGIN TRAN;
    UPDATE MoiGioi SET SoChungChi = @SoChungChi, TyLeHoaHongMacDinh = @TyLeHoaHongMacDinh,
           TrangThaiHoatDong = @TrangThaiHoatDong WHERE MaMoiGioi = @MaMoiGioi;
    DECLARE @Moi NVARCHAR(MAX) = (SELECT SoChungChi, TyLeHoaHongMacDinh, TrangThaiHoatDong FROM MoiGioi
                                  WHERE MaMoiGioi = @MaMoiGioi FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'SUA_MOI_GIOI', 'MoiGioi', @MaMoiGioi, @Cu, @Moi;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_KhachHang_TimKiem
    @MaTaiKhoan INT, @TuKhoa NVARCHAR(100) = NULL, @TrangThaiKyc NVARCHAR(30) = NULL, @Trang INT = 1, @SoDong INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được xem danh sách khách hàng.', 1;
    SET @Trang = IIF(@Trang > 0, @Trang, 1); SET @SoDong = IIF(@SoDong BETWEEN 1 AND 10000, @SoDong, 20);
    DECLARE @k NVARCHAR(110) = N'%' + @TuKhoa + N'%';
    SELECT k.MaKhachHang, k.MaTaiKhoan, t.HoTen, t.Email, t.SoDienThoai, k.TrangThaiKyc, t.TrangThaiHoatDong,
           COUNT(*) OVER() AS TongSoDong
    FROM KhachHang k JOIN TaiKhoan t ON t.MaTaiKhoan = k.MaTaiKhoan
    WHERE (@TrangThaiKyc IS NULL OR k.TrangThaiKyc = @TrangThaiKyc)
      AND (@TuKhoa IS NULL OR t.HoTen COLLATE Latin1_General_100_CI_AI LIKE @k OR t.Email LIKE @k OR t.SoDienThoai LIKE @k)
    ORDER BY k.MaKhachHang DESC
    OFFSET (@Trang - 1) * @SoDong ROWS FETCH NEXT @SoDong ROWS ONLY;
END
GO
CREATE OR ALTER PROCEDURE usp_KhachHang_TimTheoEmail @MaTaiKhoan INT, @Email VARCHAR(100)   -- môi giới chọn khách để lập HĐ
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro IN ('QUAN_TRI', 'MOI_GIOI')) THROW 50403, N'Không có quyền.', 1;
    SELECT k.MaKhachHang, t.HoTen, k.TrangThaiKyc
    FROM KhachHang k JOIN TaiKhoan t ON t.MaTaiKhoan = k.MaTaiKhoan
    WHERE t.Email = @Email AND t.TrangThaiHoatDong = 1;
END
GO
CREATE OR ALTER PROCEDURE usp_KhachHang_LayChiTiet @MaTaiKhoan INT, @MaKhachHang INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') AND ISNULL((SELECT MaKhachHang FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan), 0) <> @MaKhachHang
        THROW 50403, N'Không được xem hồ sơ của khách hàng khác.', 1;
    SELECT k.*, t.HoTen, t.Email, t.SoDienThoai, t.TrangThaiHoatDong
    FROM KhachHang k JOIN TaiKhoan t ON t.MaTaiKhoan = k.MaTaiKhoan
    WHERE k.MaKhachHang = @MaKhachHang;
END
GO
CREATE OR ALTER PROCEDURE usp_KhachHang_CapNhat @MaTaiKhoan INT, @MaKhachHang INT, @NgaySinh DATE, @DiaChi NVARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') AND ISNULL((SELECT MaKhachHang FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan), 0) <> @MaKhachHang
        THROW 50403, N'Không được sửa hồ sơ của khách hàng khác.', 1;
    UPDATE KhachHang SET NgaySinh = @NgaySinh, DiaChi = @DiaChi WHERE MaKhachHang = @MaKhachHang;
    IF @@ROWCOUNT = 0 THROW 50404, N'Không tìm thấy khách hàng.', 1;
END
GO

/* ===================== Dự án ===================== */
CREATE OR ALTER PROCEDURE usp_DuAn_Them
    @MaTaiKhoan INT, @KyHieuDuAn VARCHAR(30), @TenDuAn NVARCHAR(200), @DiaChi NVARCHAR(255), @PhuongXa NVARCHAR(100),
    @TinhThanh NVARCHAR(100), @ChuDauTu NVARCHAR(150), @TongSoCan INT = 0,
    @TrangThai NVARCHAR(30) = N'Sắp mở bán', @QuanHuyen NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được thêm dự án.', 1;
    IF EXISTS (SELECT 1 FROM DuAn WHERE KyHieuDuAn = @KyHieuDuAn) THROW 50409, N'Mã dự án đã tồn tại.', 1;
    BEGIN TRAN;
    INSERT DuAn (KyHieuDuAn, TenDuAn, DiaChi, PhuongXa, QuanHuyen, TinhThanh, ChuDauTu, TongSoCan, TrangThai)
    VALUES (@KyHieuDuAn, @TenDuAn, @DiaChi, @PhuongXa, @QuanHuyen, @TinhThanh, @ChuDauTu, @TongSoCan, @TrangThai);
    DECLARE @Ma INT = SCOPE_IDENTITY();
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'THEM_DU_AN', 'DuAn', @Ma;
    COMMIT;
    SELECT @Ma AS MaDuAn;
END
GO
CREATE OR ALTER PROCEDURE usp_DuAn_CapNhat
    @MaTaiKhoan INT, @MaDuAn INT, @TenDuAn NVARCHAR(200), @DiaChi NVARCHAR(255), @PhuongXa NVARCHAR(100),
    @TinhThanh NVARCHAR(100), @ChuDauTu NVARCHAR(150), @TongSoCan INT, @TrangThai NVARCHAR(30), @QuanHuyen NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được sửa dự án.', 1;
    DECLARE @Cu NVARCHAR(MAX) = (SELECT * FROM DuAn WHERE MaDuAn = @MaDuAn AND DaXoaMem = 0 FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
    IF @Cu IS NULL THROW 50404, N'Không tìm thấy dự án.', 1;
    BEGIN TRAN;
    UPDATE DuAn SET TenDuAn = @TenDuAn, DiaChi = @DiaChi, PhuongXa = @PhuongXa, QuanHuyen = @QuanHuyen,
           TinhThanh = @TinhThanh, ChuDauTu = @ChuDauTu, TongSoCan = @TongSoCan, TrangThai = @TrangThai
    WHERE MaDuAn = @MaDuAn;
    DECLARE @Moi NVARCHAR(MAX) = (SELECT * FROM DuAn WHERE MaDuAn = @MaDuAn FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'SUA_DU_AN', 'DuAn', @MaDuAn, @Cu, @Moi;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_DuAn_XoaMem @MaTaiKhoan INT, @MaDuAn INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được xóa dự án.', 1;
    BEGIN TRAN;
    IF NOT EXISTS (SELECT 1 FROM DuAn WITH (UPDLOCK, HOLDLOCK) WHERE MaDuAn = @MaDuAn AND DaXoaMem = 0)
        THROW 50404, N'Không tìm thấy dự án.', 1;
    IF EXISTS (SELECT 1 FROM CanHo c WITH (UPDLOCK, HOLDLOCK)
               WHERE c.MaDuAn = @MaDuAn AND c.DaXoaMem = 0 AND (
                     c.TrangThai IN (N'Đang giao dịch', N'Đã thuê')
                  OR EXISTS (SELECT 1 FROM TinDang t WHERE t.MaCanHo = c.MaCanHo AND t.DaXoaMem = 0
                             AND t.TrangThai IN (N'Chờ duyệt', N'Đã duyệt'))))
        THROW 50409, N'Dự án còn căn đang giao dịch / đang cho thuê / có tin hiệu lực, không xóa được.', 1;
    UPDATE t SET DaXoaMem = 1 FROM TinDang t JOIN CanHo c ON c.MaCanHo = t.MaCanHo
    WHERE c.MaDuAn = @MaDuAn AND t.TrangThai IN (N'Nháp', N'Trả lại') AND t.DaXoaMem = 0;
    UPDATE CanHo SET DaXoaMem = 1 WHERE MaDuAn = @MaDuAn AND DaXoaMem = 0;
    UPDATE DuAn  SET DaXoaMem = 1 WHERE MaDuAn = @MaDuAn;
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'XOA_DU_AN', 'DuAn', @MaDuAn;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_DuAn_LayChiTiet @MaDuAn INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT d.*, (SELECT COUNT(*) FROM CanHo c WHERE c.MaDuAn = d.MaDuAn AND c.DaXoaMem = 0) AS SoCanDaNhap,
           (SELECT COUNT(*) FROM CanHo c WHERE c.MaDuAn = d.MaDuAn AND c.DaXoaMem = 0 AND c.TrangThai = N'Còn trống') AS SoCanConTrong
    FROM DuAn d WHERE d.MaDuAn = @MaDuAn AND d.DaXoaMem = 0;
END
GO
CREATE OR ALTER PROCEDURE usp_DuAn_TimKiem
    @TuKhoa NVARCHAR(100) = NULL, @TinhThanh NVARCHAR(100) = NULL, @PhuongXa NVARCHAR(100) = NULL,
    @TrangThai NVARCHAR(30) = NULL, @SapXep VARCHAR(20) = 'moi_nhat', @Trang INT = 1, @SoDong INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    SET @Trang = IIF(@Trang > 0, @Trang, 1); SET @SoDong = IIF(@SoDong BETWEEN 1 AND 10000, @SoDong, 20);
    DECLARE @k NVARCHAR(110) = N'%' + @TuKhoa + N'%';
    SELECT d.*, COUNT(*) OVER() AS TongSoDong
    FROM DuAn d
    WHERE d.DaXoaMem = 0
      AND (@TuKhoa IS NULL OR d.TenDuAn COLLATE Latin1_General_100_CI_AI LIKE @k
           OR d.DiaChi COLLATE Latin1_General_100_CI_AI LIKE @k OR d.KyHieuDuAn LIKE @k)
      AND (@TinhThanh IS NULL OR d.TinhThanh = @TinhThanh)
      AND (@PhuongXa IS NULL OR d.PhuongXa = @PhuongXa)
      AND (@TrangThai IS NULL OR d.TrangThai = @TrangThai)
    ORDER BY CASE WHEN @SapXep = 'ten' THEN d.TenDuAn END, d.NgayTao DESC, d.MaDuAn DESC
    OFFSET (@Trang - 1) * @SoDong ROWS FETCH NEXT @SoDong ROWS ONLY
    OPTION (RECOMPILE);
END
GO
/* Nhập CSV: API đọc file, gửi JSON. Có 1 dòng lỗi thì không nhập dòng nào; trả về danh sách lỗi.
   [{"Dong":2,"KyHieuDuAn":"DA-01","TenDuAn":"...","DiaChi":"...","PhuongXa":"...","TinhThanh":"...","ChuDauTu":"...","TongSoCan":"100"}] */
CREATE OR ALTER PROCEDURE usp_DuAn_Nhap @MaTaiKhoan INT, @Json NVARCHAR(MAX), @SoDaNhap INT = 0 OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được nhập dữ liệu.', 1;
    DECLARE @d TABLE (Dong INT, KyHieuDuAn NVARCHAR(100), TenDuAn NVARCHAR(400), DiaChi NVARCHAR(400), PhuongXa NVARCHAR(200),
                      TinhThanh NVARCHAR(200), ChuDauTu NVARCHAR(300), TongSoCan NVARCHAR(50));
    INSERT @d SELECT * FROM OPENJSON(@Json) WITH (Dong INT, KyHieuDuAn NVARCHAR(100), TenDuAn NVARCHAR(400), DiaChi NVARCHAR(400),
        PhuongXa NVARCHAR(200), TinhThanh NVARCHAR(200), ChuDauTu NVARCHAR(300), TongSoCan NVARCHAR(50));
    DECLARE @Loi TABLE (Dong INT, Ma NVARCHAR(100), Loi NVARCHAR(200));
    BEGIN TRAN;
    ;WITH s AS (SELECT *, COUNT(*) OVER (PARTITION BY KyHieuDuAn) AS SoLan FROM @d)
    INSERT @Loi SELECT s.Dong, s.KyHieuDuAn, x.Loi FROM s CROSS APPLY (VALUES
        (IIF(ISNULL(s.KyHieuDuAn, N'') = N'' OR LEN(s.KyHieuDuAn) > 30, N'Mã dự án trống hoặc quá 30 ký tự', NULL)),
        (IIF(ISNULL(s.TenDuAn, N'') = N'' OR ISNULL(s.DiaChi, N'') = N'' OR ISNULL(s.PhuongXa, N'') = N''
             OR ISNULL(s.TinhThanh, N'') = N'' OR ISNULL(s.ChuDauTu, N'') = N'', N'Thiếu thông tin bắt buộc', NULL)),
        (IIF(LEN(s.TenDuAn) > 200 OR LEN(s.DiaChi) > 255 OR LEN(s.PhuongXa) > 100 OR LEN(s.TinhThanh) > 100
             OR LEN(s.ChuDauTu) > 150, N'Nội dung quá độ dài cho phép', NULL)),
        (IIF(ISNULL(TRY_CONVERT(INT, ISNULL(s.TongSoCan, N'0')), -1) < 0, N'Tổng số căn phải là số >= 0', NULL)),
        (IIF(s.SoLan > 1, N'Mã dự án bị lặp trong file', NULL)),
        (IIF(EXISTS (SELECT 1 FROM DuAn d WHERE d.KyHieuDuAn = s.KyHieuDuAn), N'Mã dự án đã tồn tại', NULL))
    ) x(Loi) WHERE x.Loi IS NOT NULL;

    SET @SoDaNhap = 0;
    IF NOT EXISTS (SELECT 1 FROM @Loi)
    BEGIN
        INSERT DuAn (KyHieuDuAn, TenDuAn, DiaChi, PhuongXa, TinhThanh, ChuDauTu, TongSoCan)
        SELECT KyHieuDuAn, TenDuAn, DiaChi, PhuongXa, TinhThanh, ChuDauTu, ISNULL(TRY_CONVERT(INT, TongSoCan), 0) FROM @d;
        SET @SoDaNhap = @@ROWCOUNT;
        EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'NHAP_CSV_DU_AN', 'DuAn', 0;
    END
    COMMIT;
    SELECT Dong, Ma, Loi FROM @Loi ORDER BY Dong;
END
GO

/* ===================== Căn hộ ===================== */
CREATE OR ALTER PROCEDURE usp_CanHo_Them
    @MaTaiKhoan INT, @MaDuAn INT, @MaSoCan VARCHAR(30), @Tang INT, @DienTich DECIMAL(10,2),
    @SoPhongNgu INT = 1, @SoPhongTam INT = 1, @GiaBan BIGINT = NULL, @GiaChoThue BIGINT = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được thêm căn hộ.', 1;
    IF NOT EXISTS (SELECT 1 FROM DuAn WHERE MaDuAn = @MaDuAn AND DaXoaMem = 0) THROW 50404, N'Dự án không tồn tại.', 1;
    IF EXISTS (SELECT 1 FROM CanHo WHERE MaDuAn = @MaDuAn AND MaSoCan = @MaSoCan) THROW 50409, N'Mã căn đã có trong dự án.', 1;
    IF @GiaBan IS NULL AND @GiaChoThue IS NULL THROW 50400, N'Phải nhập giá bán hoặc giá cho thuê.', 1;
    BEGIN TRAN;
    INSERT CanHo (MaDuAn, MaSoCan, Tang, DienTich, SoPhongNgu, SoPhongTam, GiaBan, GiaChoThue)
    VALUES (@MaDuAn, @MaSoCan, @Tang, @DienTich, @SoPhongNgu, @SoPhongTam, @GiaBan, @GiaChoThue);
    DECLARE @Ma INT = SCOPE_IDENTITY();
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'THEM_CAN_HO', 'CanHo', @Ma;
    COMMIT;
    SELECT @Ma AS MaCanHo;
END
GO
CREATE OR ALTER PROCEDURE usp_CanHo_CapNhat
    @MaTaiKhoan INT, @MaCanHo INT, @Tang INT, @DienTich DECIMAL(10,2), @SoPhongNgu INT, @SoPhongTam INT,
    @GiaBan BIGINT, @GiaChoThue BIGINT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được sửa căn hộ.', 1;
    IF @GiaBan IS NULL AND @GiaChoThue IS NULL THROW 50400, N'Phải có giá bán hoặc giá cho thuê.', 1;
    DECLARE @Cu NVARCHAR(MAX) = (SELECT * FROM CanHo WHERE MaCanHo = @MaCanHo AND DaXoaMem = 0 FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
    IF @Cu IS NULL THROW 50404, N'Không tìm thấy căn hộ.', 1;
    BEGIN TRAN;
    UPDATE CanHo SET Tang = @Tang, DienTich = @DienTich, SoPhongNgu = @SoPhongNgu, SoPhongTam = @SoPhongTam,
           GiaBan = @GiaBan, GiaChoThue = @GiaChoThue WHERE MaCanHo = @MaCanHo;
    DECLARE @Moi NVARCHAR(MAX) = (SELECT * FROM CanHo WHERE MaCanHo = @MaCanHo FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'SUA_CAN_HO', 'CanHo', @MaCanHo, @Cu, @Moi;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_CanHo_XoaMem @MaTaiKhoan INT, @MaCanHo INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được xóa căn hộ.', 1;
    BEGIN TRAN;
    DECLARE @TrangThai NVARCHAR(30) = (SELECT TrangThai FROM CanHo WITH (UPDLOCK, HOLDLOCK) WHERE MaCanHo = @MaCanHo AND DaXoaMem = 0);
    IF @TrangThai IS NULL THROW 50404, N'Không tìm thấy căn hộ.', 1;
    IF @TrangThai IN (N'Đang giao dịch', N'Đã thuê')
       OR EXISTS (SELECT 1 FROM TinDang WHERE MaCanHo = @MaCanHo AND DaXoaMem = 0 AND TrangThai IN (N'Chờ duyệt', N'Đã duyệt'))
        THROW 50409, N'Căn hộ đang giao dịch / đang cho thuê / có tin hiệu lực, không xóa được.', 1;
    UPDATE TinDang SET DaXoaMem = 1 WHERE MaCanHo = @MaCanHo AND TrangThai IN (N'Nháp', N'Trả lại') AND DaXoaMem = 0;
    UPDATE CanHo SET DaXoaMem = 1 WHERE MaCanHo = @MaCanHo;
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'XOA_CAN_HO', 'CanHo', @MaCanHo;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_CanHo_LayChiTiet @MaCanHo INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.*, d.KyHieuDuAn, d.TenDuAn, d.DiaChi, d.PhuongXa, d.TinhThanh, d.ChuDauTu
    FROM CanHo c JOIN DuAn d ON d.MaDuAn = c.MaDuAn
    WHERE c.MaCanHo = @MaCanHo AND c.DaXoaMem = 0;
    SELECT MaAnh, DuongDanAnh, ThuTuHienThi FROM HinhAnhCanHo WHERE MaCanHo = @MaCanHo ORDER BY ThuTuHienThi, MaAnh;
END
GO
CREATE OR ALTER PROCEDURE usp_CanHo_TimKiem
    @TuKhoa NVARCHAR(100) = NULL, @MaDuAn INT = NULL, @TinhThanh NVARCHAR(100) = NULL, @PhuongXa NVARCHAR(100) = NULL,
    @LoaiGiaoDich NVARCHAR(20) = N'Bán',   -- quyết định lọc theo GiaBan hay GiaChoThue
    @GiaTu BIGINT = NULL, @GiaDen BIGINT = NULL, @DienTichTu DECIMAL(10,2) = NULL, @DienTichDen DECIMAL(10,2) = NULL,
    @SoPhongNgu INT = NULL, @TrangThai NVARCHAR(30) = NULL, @SapXep VARCHAR(20) = 'moi_nhat', @Trang INT = 1, @SoDong INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    SET @Trang = IIF(@Trang > 0, @Trang, 1); SET @SoDong = IIF(@SoDong BETWEEN 1 AND 10000, @SoDong, 20);
    DECLARE @k NVARCHAR(110) = N'%' + @TuKhoa + N'%';
    SELECT c.*, d.KyHieuDuAn, d.TenDuAn, d.PhuongXa, d.TinhThanh, COUNT(*) OVER() AS TongSoDong
    FROM CanHo c
    JOIN DuAn d ON d.MaDuAn = c.MaDuAn
    CROSS APPLY (SELECT IIF(@LoaiGiaoDich = N'Cho thuê', c.GiaChoThue, c.GiaBan) AS Gia) g
    WHERE c.DaXoaMem = 0 AND d.DaXoaMem = 0
      AND (@TuKhoa IS NULL OR c.MaSoCan LIKE @k OR d.TenDuAn COLLATE Latin1_General_100_CI_AI LIKE @k
           OR d.DiaChi COLLATE Latin1_General_100_CI_AI LIKE @k)
      AND (@MaDuAn IS NULL OR c.MaDuAn = @MaDuAn)
      AND (@TinhThanh IS NULL OR d.TinhThanh = @TinhThanh)
      AND (@PhuongXa IS NULL OR d.PhuongXa = @PhuongXa)
      AND (@GiaTu IS NULL OR g.Gia >= @GiaTu)
      AND (@GiaDen IS NULL OR g.Gia <= @GiaDen)
      AND (@DienTichTu IS NULL OR c.DienTich >= @DienTichTu)
      AND (@DienTichDen IS NULL OR c.DienTich <= @DienTichDen)
      AND (@SoPhongNgu IS NULL OR c.SoPhongNgu = @SoPhongNgu)
      AND (@TrangThai IS NULL OR c.TrangThai = @TrangThai)
    ORDER BY CASE WHEN @SapXep = 'gia_tang' THEN g.Gia END ASC,
             CASE WHEN @SapXep = 'gia_giam' THEN g.Gia END DESC,
             CASE WHEN @SapXep = 'dien_tich_tang' THEN c.DienTich END ASC,
             CASE WHEN @SapXep = 'dien_tich_giam' THEN c.DienTich END DESC,
             c.NgayTao DESC, c.MaCanHo DESC
    OFFSET (@Trang - 1) * @SoDong ROWS FETCH NEXT @SoDong ROWS ONLY
    OPTION (RECOMPILE);
END
GO
/* [{"Dong":2,"KyHieuDuAn":"DA-01","MaSoCan":"A-0101","Tang":"1","DienTich":"65.5","SoPhongNgu":"2",
     "SoPhongTam":"2","GiaBan":"3500000000","GiaChoThue":""}] */
CREATE OR ALTER PROCEDURE usp_CanHo_Nhap @MaTaiKhoan INT, @Json NVARCHAR(MAX), @SoDaNhap INT = 0 OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được nhập dữ liệu.', 1;
    DECLARE @d TABLE (Dong INT, KyHieuDuAn NVARCHAR(100), MaSoCan NVARCHAR(100), Tang NVARCHAR(50), DienTich NVARCHAR(50),
                      SoPhongNgu NVARCHAR(50), SoPhongTam NVARCHAR(50), GiaBan NVARCHAR(50), GiaChoThue NVARCHAR(50));
    INSERT @d SELECT * FROM OPENJSON(@Json) WITH (Dong INT, KyHieuDuAn NVARCHAR(100), MaSoCan NVARCHAR(100), Tang NVARCHAR(50),
        DienTich NVARCHAR(50), SoPhongNgu NVARCHAR(50), SoPhongTam NVARCHAR(50), GiaBan NVARCHAR(50), GiaChoThue NVARCHAR(50));
    UPDATE @d SET SoPhongNgu = NULLIF(SoPhongNgu, N''), SoPhongTam = NULLIF(SoPhongTam, N''),
                  GiaBan = NULLIF(GiaBan, N''), GiaChoThue = NULLIF(GiaChoThue, N'');
    DECLARE @Loi TABLE (Dong INT, Ma NVARCHAR(100), Loi NVARCHAR(200));
    BEGIN TRAN;
    ;WITH s AS (SELECT *, COUNT(*) OVER (PARTITION BY KyHieuDuAn, MaSoCan) AS SoLan FROM @d)
    INSERT @Loi SELECT s.Dong, s.MaSoCan, x.Loi
    FROM s LEFT JOIN DuAn p ON p.KyHieuDuAn = s.KyHieuDuAn AND p.DaXoaMem = 0
    CROSS APPLY (VALUES
        (IIF(p.MaDuAn IS NULL, N'Mã dự án không tồn tại', NULL)),
        (IIF(ISNULL(s.MaSoCan, N'') = N'' OR LEN(s.MaSoCan) > 30, N'Mã căn trống hoặc quá 30 ký tự', NULL)),
        (IIF(ISNULL(TRY_CONVERT(INT, s.Tang), 0) < 1, N'Tầng phải là số nguyên >= 1', NULL)),
        (IIF(ISNULL(TRY_CONVERT(DECIMAL(10,2), s.DienTich), 0) <= 0, N'Diện tích phải là số > 0', NULL)),
        (IIF(s.SoPhongNgu IS NOT NULL AND ISNULL(TRY_CONVERT(INT, s.SoPhongNgu), -1) < 0, N'Số phòng ngủ không hợp lệ', NULL)),
        (IIF(s.SoPhongTam IS NOT NULL AND ISNULL(TRY_CONVERT(INT, s.SoPhongTam), -1) < 0, N'Số phòng tắm không hợp lệ', NULL)),
        (IIF(s.GiaBan IS NULL AND s.GiaChoThue IS NULL, N'Phải có giá bán hoặc giá thuê', NULL)),
        (IIF(s.GiaBan IS NOT NULL AND ISNULL(TRY_CONVERT(BIGINT, s.GiaBan), 0) <= 0, N'Giá bán không hợp lệ', NULL)),
        (IIF(s.GiaChoThue IS NOT NULL AND ISNULL(TRY_CONVERT(BIGINT, s.GiaChoThue), 0) <= 0, N'Giá thuê không hợp lệ', NULL)),
        (IIF(s.SoLan > 1, N'Mã căn bị lặp trong file', NULL)),
        (IIF(EXISTS (SELECT 1 FROM CanHo c WHERE c.MaDuAn = p.MaDuAn AND c.MaSoCan = s.MaSoCan), N'Mã căn đã tồn tại', NULL))
    ) x(Loi) WHERE x.Loi IS NOT NULL;

    SET @SoDaNhap = 0;
    IF NOT EXISTS (SELECT 1 FROM @Loi)
    BEGIN
        INSERT CanHo (MaDuAn, MaSoCan, Tang, DienTich, SoPhongNgu, SoPhongTam, GiaBan, GiaChoThue)
        SELECT p.MaDuAn, d.MaSoCan, TRY_CONVERT(INT, d.Tang), TRY_CONVERT(DECIMAL(10,2), d.DienTich),
               ISNULL(TRY_CONVERT(INT, d.SoPhongNgu), 1), ISNULL(TRY_CONVERT(INT, d.SoPhongTam), 1),
               TRY_CONVERT(BIGINT, d.GiaBan), TRY_CONVERT(BIGINT, d.GiaChoThue)
        FROM @d d JOIN DuAn p ON p.KyHieuDuAn = d.KyHieuDuAn;
        SET @SoDaNhap = @@ROWCOUNT;
        EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'NHAP_CSV_CAN_HO', 'CanHo', 0;
    END
    COMMIT;
    SELECT Dong, Ma, Loi FROM @Loi ORDER BY Dong;
END
GO
CREATE OR ALTER PROCEDURE usp_HinhAnhCanHo_Them @MaTaiKhoan INT, @MaCanHo INT, @DuongDanAnh NVARCHAR(500), @ThuTuHienThi INT = 1
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được thêm ảnh căn hộ.', 1;
    INSERT HinhAnhCanHo (MaCanHo, DuongDanAnh, ThuTuHienThi) VALUES (@MaCanHo, @DuongDanAnh, @ThuTuHienThi);
    SELECT CAST(SCOPE_IDENTITY() AS INT) AS MaAnh;
END
GO
CREATE OR ALTER PROCEDURE usp_HinhAnhCanHo_Xoa @MaTaiKhoan INT, @MaAnh INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được xóa ảnh căn hộ.', 1;
    DELETE HinhAnhCanHo WHERE MaAnh = @MaAnh;
END
GO

/* ===================== Tin đăng ===================== */
CREATE OR ALTER PROCEDURE usp_TinDang_Tao
    @MaTaiKhoan INT, @MaCanHo INT, @TieuDe NVARCHAR(255), @LoaiGiaoDich NVARCHAR(20), @GiaNiemYet BIGINT,
    @MoTa NVARCHAR(MAX) = NULL, @GuiDuyet BIT = 0
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @MaMG INT = (SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan);
    IF @MaMG IS NULL THROW 50403, N'Chỉ môi giới đang hoạt động được đăng tin.', 1;
    IF NULLIF(LTRIM(@TieuDe), N'') IS NULL THROW 50400, N'Tiêu đề không được để trống.', 1;
    BEGIN TRAN;
    IF NOT EXISTS (SELECT 1 FROM CanHo WITH (UPDLOCK, HOLDLOCK)
                   WHERE MaCanHo = @MaCanHo AND DaXoaMem = 0 AND TrangThai = N'Còn trống')
        THROW 50409, N'Căn hộ không tồn tại hoặc không còn trống.', 1;
    IF EXISTS (SELECT 1 FROM TinDang WHERE MaCanHo = @MaCanHo AND DaXoaMem = 0 AND TrangThai IN (N'Chờ duyệt', N'Đã duyệt'))
        THROW 50409, N'Căn hộ đã có tin đang chờ duyệt hoặc đã duyệt.', 1;
    /* Tỷ lệ hoa hồng lấy theo môi giới; môi giới không tự đặt, Admin chỉnh được khi duyệt */
    INSERT TinDang (MaCanHo, MaMoiGioi, TieuDe, LoaiGiaoDich, GiaNiemYet, TyLeHoaHong, MoTa, TrangThai)
    SELECT @MaCanHo, MaMoiGioi, @TieuDe, @LoaiGiaoDich, @GiaNiemYet, TyLeHoaHongMacDinh, @MoTa,
           IIF(@GuiDuyet = 1, N'Chờ duyệt', N'Nháp')
    FROM MoiGioi WHERE MaMoiGioi = @MaMG;
    DECLARE @Ma INT = SCOPE_IDENTITY();
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'TAO_TIN', 'TinDang', @Ma;
    IF @GuiDuyet = 1 EXEC usp_ThongBao_GuiAdmin N'Có tin đăng chờ duyệt', @TieuDe;
    COMMIT;
    SELECT @Ma AS MaTinDang;
END
GO
CREATE OR ALTER PROCEDURE usp_TinDang_CapNhat
    @MaTaiKhoan INT, @MaTinDang INT, @TieuDe NVARCHAR(255), @LoaiGiaoDich NVARCHAR(20), @GiaNiemYet BIGINT,
    @MoTa NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @MaMG INT = (SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan), @TT NVARCHAR(30), @Chu INT, @Gia BIGINT, @Loai NVARCHAR(20);
    BEGIN TRAN;
    SELECT @TT = TrangThai, @Chu = MaMoiGioi, @Gia = GiaNiemYet, @Loai = LoaiGiaoDich
    FROM TinDang WITH (UPDLOCK) WHERE MaTinDang = @MaTinDang AND DaXoaMem = 0;
    IF @TT IS NULL THROW 50404, N'Không tìm thấy tin đăng.', 1;
    IF @MaMG IS NULL OR @MaMG <> @Chu THROW 50403, N'Bạn chỉ được sửa tin của mình.', 1;
    IF @TT = N'Đã giao dịch' THROW 50409, N'Tin đã giao dịch, không sửa được.', 1;
    IF EXISTS (SELECT 1 FROM HopDong WHERE MaTinDang = @MaTinDang AND DaXoaMem = 0 AND TrangThai IN (N'Nháp', N'Chờ ký'))
        THROW 50409, N'Tin đang có hợp đồng chờ ký, không sửa được.', 1;

    DECLARE @Cu NVARCHAR(MAX) = (SELECT TieuDe, LoaiGiaoDich, GiaNiemYet, MoTa, TrangThai FROM TinDang
                                 WHERE MaTinDang = @MaTinDang FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
    DECLARE @DuyetLai BIT = IIF(@TT = N'Đã duyệt' AND (@Gia <> @GiaNiemYet OR @Loai <> @LoaiGiaoDich), 1, 0);
    UPDATE TinDang SET TieuDe = @TieuDe, LoaiGiaoDich = @LoaiGiaoDich, GiaNiemYet = @GiaNiemYet, MoTa = @MoTa,
           TrangThai  = IIF(@DuyetLai = 1, N'Chờ duyệt', TrangThai),
           NguoiDuyet = IIF(@DuyetLai = 1, NULL, NguoiDuyet),
           NgayDuyet  = IIF(@DuyetLai = 1, NULL, NgayDuyet)
    WHERE MaTinDang = @MaTinDang;
    DECLARE @Moi NVARCHAR(MAX) = (SELECT TieuDe, LoaiGiaoDich, GiaNiemYet, MoTa, TrangThai FROM TinDang
                                  WHERE MaTinDang = @MaTinDang FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'SUA_TIN', 'TinDang', @MaTinDang, @Cu, @Moi;
    IF @DuyetLai = 1 EXEC usp_ThongBao_GuiAdmin N'Tin đã duyệt vừa đổi giá/loại, cần duyệt lại', @TieuDe;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_TinDang_GuiDuyet @MaTaiKhoan INT, @MaTinDang INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @MaMG INT = (SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan), @Chu INT, @TT NVARCHAR(30), @CanHo INT, @TieuDe NVARCHAR(255);
    BEGIN TRAN;
    SELECT @Chu = MaMoiGioi, @TT = TrangThai, @CanHo = MaCanHo, @TieuDe = TieuDe
    FROM TinDang WITH (UPDLOCK) WHERE MaTinDang = @MaTinDang AND DaXoaMem = 0;
    IF @TT IS NULL THROW 50404, N'Không tìm thấy tin đăng.', 1;
    IF @MaMG IS NULL OR @MaMG <> @Chu THROW 50403, N'Bạn chỉ được gửi duyệt tin của mình.', 1;
    IF @TT NOT IN (N'Nháp', N'Trả lại') THROW 50409, N'Chỉ gửi duyệt tin Nháp hoặc Trả lại.', 1;
    IF NOT EXISTS (SELECT 1 FROM CanHo WITH (UPDLOCK, HOLDLOCK) WHERE MaCanHo = @CanHo AND DaXoaMem = 0 AND TrangThai = N'Còn trống')
        THROW 50409, N'Căn hộ không còn trống.', 1;
    IF EXISTS (SELECT 1 FROM TinDang WHERE MaCanHo = @CanHo AND DaXoaMem = 0 AND TrangThai IN (N'Chờ duyệt', N'Đã duyệt'))
        THROW 50409, N'Căn hộ đã có tin khác đang hiệu lực.', 1;
    UPDATE TinDang SET TrangThai = N'Chờ duyệt' WHERE MaTinDang = @MaTinDang;
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'GUI_DUYET_TIN', 'TinDang', @MaTinDang;
    EXEC usp_ThongBao_GuiAdmin N'Có tin đăng chờ duyệt', @TieuDe;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_TinDang_Duyet @MaTaiKhoan INT, @MaTinDang INT, @TyLeHoaHong DECIMAL(5,2) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được duyệt tin.', 1;
    BEGIN TRAN;
    UPDATE t SET TrangThai = N'Đã duyệt', NguoiDuyet = @MaTaiKhoan, NgayDuyet = SYSDATETIME(), LyDoTraLai = NULL,
                 TyLeHoaHong = ISNULL(@TyLeHoaHong, t.TyLeHoaHong)
    FROM TinDang t JOIN CanHo c ON c.MaCanHo = t.MaCanHo
    WHERE t.MaTinDang = @MaTinDang AND t.DaXoaMem = 0 AND t.TrangThai = N'Chờ duyệt' AND c.TrangThai = N'Còn trống';
    IF @@ROWCOUNT = 0 THROW 50409, N'Tin không ở trạng thái Chờ duyệt hoặc căn hộ không còn trống.', 1;
    DECLARE @Moi NVARCHAR(MAX) = (SELECT TrangThai, TyLeHoaHong FROM TinDang WHERE MaTinDang = @MaTinDang FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'DUYET_TIN', 'TinDang', @MaTinDang, N'{"TrangThai":"Chờ duyệt"}', @Moi;
    DECLARE @Nhan INT, @TieuDe NVARCHAR(255);
    SELECT @Nhan = m.MaTaiKhoan, @TieuDe = t.TieuDe FROM TinDang t JOIN MoiGioi m ON m.MaMoiGioi = t.MaMoiGioi WHERE t.MaTinDang = @MaTinDang;
    EXEC usp_ThongBao_Gui @Nhan, N'Tin đăng đã được duyệt', @TieuDe;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_TinDang_TraLai @MaTaiKhoan INT, @MaTinDang INT, @LyDo NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được trả lại tin.', 1;
    IF NULLIF(LTRIM(@LyDo), N'') IS NULL THROW 50400, N'Bắt buộc nhập lý do trả lại.', 1;
    BEGIN TRAN;
    UPDATE TinDang SET TrangThai = N'Trả lại', LyDoTraLai = @LyDo, NguoiDuyet = @MaTaiKhoan, NgayDuyet = SYSDATETIME()
    WHERE MaTinDang = @MaTinDang AND DaXoaMem = 0 AND TrangThai = N'Chờ duyệt';
    IF @@ROWCOUNT = 0 THROW 50409, N'Tin không ở trạng thái Chờ duyệt.', 1;
    DECLARE @Moi NVARCHAR(MAX) = (SELECT N'Trả lại' AS TrangThai, @LyDo AS LyDoTraLai FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'TRA_LAI_TIN', 'TinDang', @MaTinDang, N'{"TrangThai":"Chờ duyệt"}', @Moi;
    DECLARE @Nhan INT = (SELECT m.MaTaiKhoan FROM TinDang t JOIN MoiGioi m ON m.MaMoiGioi = t.MaMoiGioi WHERE t.MaTinDang = @MaTinDang);
    EXEC usp_ThongBao_Gui @Nhan, N'Tin đăng bị trả lại', @LyDo;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_TinDang_XoaMem @MaTaiKhoan INT, @MaTinDang INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @Chu INT;
    BEGIN TRAN;
    SELECT @Chu = MaMoiGioi FROM TinDang WITH (UPDLOCK) WHERE MaTinDang = @MaTinDang AND DaXoaMem = 0;
    IF @Chu IS NULL THROW 50404, N'Không tìm thấy tin đăng.', 1;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') AND ISNULL((SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan), 0) <> @Chu
        THROW 50403, N'Bạn chỉ được gỡ tin của mình.', 1;
    IF EXISTS (SELECT 1 FROM HopDong WHERE MaTinDang = @MaTinDang AND DaXoaMem = 0 AND TrangThai IN (N'Nháp', N'Chờ ký'))
        THROW 50409, N'Tin đang có hợp đồng chờ ký, không gỡ được.', 1;
    UPDATE TinDang SET DaXoaMem = 1 WHERE MaTinDang = @MaTinDang;
    UPDATE YeuCauGiaoDich SET TrangThai = N'Đã đóng' WHERE MaTinDang = @MaTinDang;
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'XOA_TIN', 'TinDang', @MaTinDang;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_TinDang_LayChiTiet @MaTinDang INT, @MaTaiKhoan INT = NULL   -- NULL = khách vãng lai
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM TinDang t WHERE t.MaTinDang = @MaTinDang AND t.DaXoaMem = 0 AND (
            t.TrangThai = N'Đã duyệt'
         OR EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI')
         OR t.MaMoiGioi = (SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan)))
        THROW 50404, N'Không tìm thấy tin đăng.', 1;
    -- Tỷ lệ hoa hồng, lý do trả lại là thông tin nội bộ: khách không được thấy
    DECLARE @NoiBo BIT = 0;
    IF EXISTS (SELECT 1 FROM vw_NguoiDung v WHERE v.MaTaiKhoan = @MaTaiKhoan AND (v.KyHieuVaiTro = 'QUAN_TRI'
               OR v.MaMoiGioi = (SELECT MaMoiGioi FROM TinDang WHERE MaTinDang = @MaTinDang)))
        SET @NoiBo = 1;
    SELECT t.MaTinDang, t.MaCanHo, t.MaMoiGioi, t.TieuDe, t.LoaiGiaoDich, t.GiaNiemYet, t.MoTa, t.TrangThai,
           t.NgayTao, t.NgayDuyet,
           IIF(@NoiBo = 1, t.TyLeHoaHong, NULL) AS TyLeHoaHong, IIF(@NoiBo = 1, t.LyDoTraLai, NULL) AS LyDoTraLai,
           c.MaSoCan, c.Tang, c.DienTich, c.SoPhongNgu, c.SoPhongTam, c.TrangThai AS TrangThaiCanHo,
           d.TenDuAn, d.DiaChi, d.PhuongXa, d.TinhThanh, tk.HoTen AS TenMoiGioi, tk.SoDienThoai AS SdtMoiGioi
    FROM TinDang t
    JOIN CanHo c ON c.MaCanHo = t.MaCanHo
    JOIN DuAn d ON d.MaDuAn = c.MaDuAn
    JOIN MoiGioi m ON m.MaMoiGioi = t.MaMoiGioi
    JOIN TaiKhoan tk ON tk.MaTaiKhoan = m.MaTaiKhoan
    WHERE t.MaTinDang = @MaTinDang;
    SELECT MaAnh, DuongDanAnh, LaAnhDaiDien, ThuTuHienThi FROM HinhAnhTinDang
    WHERE MaTinDang = @MaTinDang ORDER BY LaAnhDaiDien DESC, ThuTuHienThi, MaAnh;
END
GO
CREATE OR ALTER PROCEDURE usp_TinDang_TimCongKhai     -- màn hình tìm căn hộ của khách
    @TuKhoa NVARCHAR(100) = NULL, @TinhThanh NVARCHAR(100) = NULL, @PhuongXa NVARCHAR(100) = NULL, @MaDuAn INT = NULL,
    @LoaiGiaoDich NVARCHAR(20) = NULL, @GiaTu BIGINT = NULL, @GiaDen BIGINT = NULL,
    @DienTichTu DECIMAL(10,2) = NULL, @DienTichDen DECIMAL(10,2) = NULL, @SoPhongNgu INT = NULL,
    @SapXep VARCHAR(20) = 'moi_nhat', @Trang INT = 1, @SoDong INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    SET @Trang = IIF(@Trang > 0, @Trang, 1); SET @SoDong = IIF(@SoDong BETWEEN 1 AND 100, @SoDong, 20);
    DECLARE @k NVARCHAR(110) = N'%' + @TuKhoa + N'%';
    SELECT t.MaTinDang, t.TieuDe, t.LoaiGiaoDich, t.GiaNiemYet, c.MaCanHo, c.MaSoCan, c.Tang, c.DienTich,
           c.SoPhongNgu, c.SoPhongTam, d.TenDuAn, d.PhuongXa, d.TinhThanh, a.DuongDanAnh AS AnhDaiDien, t.NgayDuyet,
           COUNT(*) OVER() AS TongSoDong
    FROM TinDang t
    JOIN CanHo c ON c.MaCanHo = t.MaCanHo
    JOIN DuAn d ON d.MaDuAn = c.MaDuAn
    LEFT JOIN HinhAnhTinDang a ON a.MaTinDang = t.MaTinDang AND a.LaAnhDaiDien = 1
    WHERE t.TrangThai = N'Đã duyệt' AND t.DaXoaMem = 0 AND c.DaXoaMem = 0 AND d.DaXoaMem = 0 AND c.TrangThai = N'Còn trống'
      AND (@TuKhoa IS NULL OR t.TieuDe COLLATE Latin1_General_100_CI_AI LIKE @k
           OR d.TenDuAn COLLATE Latin1_General_100_CI_AI LIKE @k OR d.DiaChi COLLATE Latin1_General_100_CI_AI LIKE @k
           OR d.PhuongXa COLLATE Latin1_General_100_CI_AI LIKE @k OR d.TinhThanh COLLATE Latin1_General_100_CI_AI LIKE @k)
      AND (@TinhThanh IS NULL OR d.TinhThanh = @TinhThanh)
      AND (@PhuongXa IS NULL OR d.PhuongXa = @PhuongXa)
      AND (@MaDuAn IS NULL OR d.MaDuAn = @MaDuAn)
      AND (@LoaiGiaoDich IS NULL OR t.LoaiGiaoDich = @LoaiGiaoDich)
      AND (@GiaTu IS NULL OR t.GiaNiemYet >= @GiaTu)
      AND (@GiaDen IS NULL OR t.GiaNiemYet <= @GiaDen)
      AND (@DienTichTu IS NULL OR c.DienTich >= @DienTichTu)
      AND (@DienTichDen IS NULL OR c.DienTich <= @DienTichDen)
      AND (@SoPhongNgu IS NULL OR c.SoPhongNgu = @SoPhongNgu)
    ORDER BY CASE WHEN @SapXep = 'gia_tang' THEN t.GiaNiemYet END ASC,
             CASE WHEN @SapXep = 'gia_giam' THEN t.GiaNiemYet END DESC,
             CASE WHEN @SapXep = 'dien_tich_tang' THEN c.DienTich END ASC,
             CASE WHEN @SapXep = 'dien_tich_giam' THEN c.DienTich END DESC,
             t.NgayDuyet DESC, t.MaTinDang DESC
    OFFSET (@Trang - 1) * @SoDong ROWS FETCH NEXT @SoDong ROWS ONLY
    OPTION (RECOMPILE);
END
GO
CREATE OR ALTER PROCEDURE usp_TinDang_DanhSach      -- môi giới: tin của mình; admin: mọi tin trừ Nháp
    @MaTaiKhoan INT, @TrangThai NVARCHAR(30) = NULL, @TuKhoa NVARCHAR(100) = NULL, @Trang INT = 1, @SoDong INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @VaiTro VARCHAR(20) = ISNULL((SELECT KyHieuVaiTro FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan), ''), @MaMG INT = (SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan);
    IF @VaiTro <> 'QUAN_TRI' AND @MaMG IS NULL THROW 50403, N'Không có quyền.', 1;
    SET @Trang = IIF(@Trang > 0, @Trang, 1); SET @SoDong = IIF(@SoDong BETWEEN 1 AND 10000, @SoDong, 20);
    DECLARE @k NVARCHAR(110) = N'%' + @TuKhoa + N'%';
    SELECT t.MaTinDang, t.TieuDe, t.LoaiGiaoDich, t.GiaNiemYet, t.TyLeHoaHong, t.TrangThai, t.LyDoTraLai, t.NgayTao,
           t.NgayDuyet, c.MaCanHo, c.MaSoCan, d.TenDuAn, tk.HoTen AS TenMoiGioi, COUNT(*) OVER() AS TongSoDong
    FROM TinDang t
    JOIN CanHo c ON c.MaCanHo = t.MaCanHo
    JOIN DuAn d ON d.MaDuAn = c.MaDuAn
    JOIN MoiGioi m ON m.MaMoiGioi = t.MaMoiGioi
    JOIN TaiKhoan tk ON tk.MaTaiKhoan = m.MaTaiKhoan
    WHERE t.DaXoaMem = 0
      AND ((@VaiTro = 'QUAN_TRI' AND t.TrangThai <> N'Nháp') OR t.MaMoiGioi = @MaMG)
      AND (@TrangThai IS NULL OR t.TrangThai = @TrangThai)
      AND (@TuKhoa IS NULL OR t.TieuDe COLLATE Latin1_General_100_CI_AI LIKE @k OR c.MaSoCan LIKE @k)
    ORDER BY t.NgayTao DESC, t.MaTinDang DESC
    OFFSET (@Trang - 1) * @SoDong ROWS FETCH NEXT @SoDong ROWS ONLY
    OPTION (RECOMPILE);
END
GO
CREATE OR ALTER PROCEDURE usp_TinDang_LichSuDuyet @MaTaiKhoan INT, @MaTinDang INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') AND NOT EXISTS
       (SELECT 1 FROM TinDang WHERE MaTinDang = @MaTinDang AND MaMoiGioi = (SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan))
        THROW 50403, N'Không có quyền xem lịch sử tin này.', 1;
    SELECT n.HanhDong, n.GiaTriCu, n.GiaTriMoi, n.NgayTao, t.HoTen AS NguoiThucHien
    FROM NhatKyHeThong n LEFT JOIN TaiKhoan t ON t.MaTaiKhoan = n.MaTaiKhoan
    WHERE n.TenDoiTuong = 'TinDang' AND n.MaDoiTuong = @MaTinDang
    ORDER BY n.MaNhatKy;
END
GO
CREATE OR ALTER PROCEDURE usp_HinhAnhTinDang_Them
    @MaTaiKhoan INT, @MaTinDang INT, @DuongDanAnh NVARCHAR(500), @LaAnhDaiDien BIT = 0, @ThuTuHienThi INT = 1
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM TinDang WHERE MaTinDang = @MaTinDang AND DaXoaMem = 0 AND MaMoiGioi = (SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan))
        THROW 50403, N'Bạn chỉ được thêm ảnh cho tin của mình.', 1;
    BEGIN TRAN;
    IF @LaAnhDaiDien = 1 UPDATE HinhAnhTinDang SET LaAnhDaiDien = 0 WHERE MaTinDang = @MaTinDang AND LaAnhDaiDien = 1;
    INSERT HinhAnhTinDang (MaTinDang, DuongDanAnh, LaAnhDaiDien, ThuTuHienThi)
    VALUES (@MaTinDang, @DuongDanAnh, @LaAnhDaiDien, @ThuTuHienThi);
    DECLARE @Ma INT = SCOPE_IDENTITY();
    COMMIT;
    SELECT @Ma AS MaAnh;
END
GO
CREATE OR ALTER PROCEDURE usp_HinhAnhTinDang_Xoa @MaTaiKhoan INT, @MaAnh INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE a FROM HinhAnhTinDang a JOIN TinDang t ON t.MaTinDang = a.MaTinDang
    WHERE a.MaAnh = @MaAnh AND t.MaMoiGioi = (SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan);
    IF @@ROWCOUNT = 0 THROW 50404, N'Không tìm thấy ảnh thuộc tin của bạn.', 1;
END
GO

/* ===================== Yêu cầu mua / thuê ===================== */
CREATE OR ALTER PROCEDURE usp_YeuCau_Gui @MaTaiKhoan INT, @MaTinDang INT, @NoiDung NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @MaKH INT = (SELECT MaKhachHang FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan), @Nhan INT, @TieuDe NVARCHAR(255);
    IF @MaKH IS NULL THROW 50403, N'Chỉ khách hàng được gửi yêu cầu.', 1;
    SELECT @Nhan = m.MaTaiKhoan, @TieuDe = t.TieuDe FROM TinDang t JOIN MoiGioi m ON m.MaMoiGioi = t.MaMoiGioi
    WHERE t.MaTinDang = @MaTinDang AND t.DaXoaMem = 0 AND t.TrangThai = N'Đã duyệt';
    IF @Nhan IS NULL THROW 50404, N'Tin không còn hiển thị.', 1;
    IF EXISTS (SELECT 1 FROM YeuCauGiaoDich WHERE MaTinDang = @MaTinDang AND MaKhachHang = @MaKH AND TrangThai <> N'Đã đóng')
        THROW 50409, N'Bạn đã gửi yêu cầu cho tin này.', 1;
    BEGIN TRAN;
    INSERT YeuCauGiaoDich (MaTinDang, MaKhachHang, NoiDung) VALUES (@MaTinDang, @MaKH, @NoiDung);
    DECLARE @Ma INT = SCOPE_IDENTITY();
    EXEC usp_ThongBao_Gui @Nhan, N'Khách hàng quan tâm tin đăng', @TieuDe;
    COMMIT;
    SELECT @Ma AS MaYeuCau;
END
GO
CREATE OR ALTER PROCEDURE usp_YeuCau_DanhSach @MaTaiKhoan INT, @TrangThai NVARCHAR(30) = NULL, @Trang INT = 1, @SoDong INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaMG INT = (SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan), @MaKH INT = (SELECT MaKhachHang FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan);
    IF @MaMG IS NULL AND @MaKH IS NULL THROW 50403, N'Không có quyền.', 1;
    SET @Trang = IIF(@Trang > 0, @Trang, 1); SET @SoDong = IIF(@SoDong BETWEEN 1 AND 10000, @SoDong, 20);
    SELECT y.MaYeuCau, y.MaTinDang, t.TieuDe, y.MaKhachHang, tk.HoTen AS TenKhachHang, tk.SoDienThoai, k.TrangThaiKyc,
           y.NoiDung, y.TrangThai, y.NgayTao, COUNT(*) OVER() AS TongSoDong
    FROM YeuCauGiaoDich y
    JOIN TinDang t ON t.MaTinDang = y.MaTinDang
    JOIN KhachHang k ON k.MaKhachHang = y.MaKhachHang
    JOIN TaiKhoan tk ON tk.MaTaiKhoan = k.MaTaiKhoan
    WHERE (t.MaMoiGioi = @MaMG OR y.MaKhachHang = @MaKH) AND (@TrangThai IS NULL OR y.TrangThai = @TrangThai)
    ORDER BY y.NgayTao DESC, y.MaYeuCau DESC
    OFFSET (@Trang - 1) * @SoDong ROWS FETCH NEXT @SoDong ROWS ONLY;
END
GO
CREATE OR ALTER PROCEDURE usp_YeuCau_CapNhat @MaTaiKhoan INT, @MaYeuCau INT, @TrangThai NVARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE y SET TrangThai = @TrangThai
    FROM YeuCauGiaoDich y JOIN TinDang t ON t.MaTinDang = y.MaTinDang
    WHERE y.MaYeuCau = @MaYeuCau AND t.MaMoiGioi = (SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan);
    IF @@ROWCOUNT = 0 THROW 50404, N'Không tìm thấy yêu cầu thuộc tin của bạn.', 1;
END
GO

/* ===================== KYC ===================== */
CREATE OR ALTER PROCEDURE usp_KYC_Nop
    @MaTaiKhoan INT, @SoCccd VARCHAR(20), @LoaiGiayTo NVARCHAR(50),
    @AnhMatTruoc NVARCHAR(500), @AnhMatSau NVARCHAR(500), @AnhChanDung NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @MaKH INT = (SELECT MaKhachHang FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan), @TT NVARCHAR(30);
    IF @MaKH IS NULL THROW 50403, N'Chỉ khách hàng được nộp KYC.', 1;
    IF NULLIF(@SoCccd, '') IS NULL THROW 50400, N'Bắt buộc nhập số giấy tờ.', 1;
    BEGIN TRAN;
    SELECT @TT = TrangThaiKyc FROM KhachHang WITH (UPDLOCK) WHERE MaKhachHang = @MaKH;
    IF @TT NOT IN (N'Chưa nộp', N'Từ chối') THROW 50409, N'Hồ sơ đang chờ duyệt hoặc đã xác minh.', 1;
    IF EXISTS (SELECT 1 FROM KhachHang WHERE SoCccd = @SoCccd AND MaKhachHang <> @MaKH)
        THROW 50409, N'Số giấy tờ đã được tài khoản khác sử dụng.', 1;
    INSERT HoSoXacMinhDanhTinh (MaKhachHang, LoaiGiayTo, AnhMatTruoc, AnhMatSau, AnhChanDung)
    VALUES (@MaKH, @LoaiGiayTo, @AnhMatTruoc, @AnhMatSau, @AnhChanDung);
    DECLARE @Ma INT = SCOPE_IDENTITY();
    UPDATE KhachHang SET SoCccd = @SoCccd, TrangThaiKyc = N'Chờ duyệt' WHERE MaKhachHang = @MaKH;
    EXEC usp_ThongBao_GuiAdmin N'Có hồ sơ KYC chờ duyệt', N'Khách hàng vừa nộp hồ sơ xác minh danh tính.';
    COMMIT;
    SELECT @Ma AS MaHoSoKyc;
END
GO
CREATE OR ALTER PROCEDURE usp_KYC_Duyet @MaTaiKhoan INT, @MaHoSoKyc INT, @ChapNhan BIT, @LyDo NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được duyệt KYC.', 1;
    IF @ChapNhan = 0 AND NULLIF(LTRIM(@LyDo), N'') IS NULL THROW 50400, N'Bắt buộc nhập lý do từ chối.', 1;
    DECLARE @KQ NVARCHAR(30) = IIF(@ChapNhan = 1, N'Đã xác minh', N'Từ chối');
    BEGIN TRAN;
    UPDATE HoSoXacMinhDanhTinh
    SET TrangThai = @KQ, LyDoTuChoi = IIF(@ChapNhan = 1, NULL, @LyDo), NguoiDuyet = @MaTaiKhoan, NgayDuyet = SYSDATETIME()
    WHERE MaHoSoKyc = @MaHoSoKyc AND TrangThai = N'Chờ duyệt';
    IF @@ROWCOUNT = 0 THROW 50409, N'Hồ sơ không ở trạng thái Chờ duyệt.', 1;
    DECLARE @MaKH INT, @Nhan INT;
    SELECT @MaKH = k.MaKhachHang, @Nhan = k.MaTaiKhoan FROM HoSoXacMinhDanhTinh h
    JOIN KhachHang k ON k.MaKhachHang = h.MaKhachHang WHERE h.MaHoSoKyc = @MaHoSoKyc;
    UPDATE KhachHang SET TrangThaiKyc = @KQ WHERE MaKhachHang = @MaKH;
    DECLARE @Moi NVARCHAR(MAX) = (SELECT @KQ AS TrangThai, @LyDo AS LyDo FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'DUYET_KYC', 'HoSoXacMinhDanhTinh', @MaHoSoKyc, NULL, @Moi;
    DECLARE @ND NVARCHAR(1000) = IIF(@ChapNhan = 1, N'Bạn đã có thể ký hợp đồng trực tuyến.', @LyDo);
    DECLARE @TD NVARCHAR(200) = N'Kết quả KYC: ' + @KQ;
    EXEC usp_ThongBao_Gui @Nhan, @TD, @ND;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_KYC_DanhSach
    @MaTaiKhoan INT, @TrangThai NVARCHAR(30) = N'Chờ duyệt', @Trang INT = 1, @SoDong INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được xem hồ sơ KYC.', 1;
    SET @Trang = IIF(@Trang > 0, @Trang, 1); SET @SoDong = IIF(@SoDong BETWEEN 1 AND 10000, @SoDong, 20);
    SELECT h.MaHoSoKyc, h.MaKhachHang, t.HoTen, t.Email, h.LoaiGiayTo, h.TrangThai, h.NgayNop, h.NgayDuyet,
           COUNT(*) OVER() AS TongSoDong
    FROM HoSoXacMinhDanhTinh h
    JOIN KhachHang k ON k.MaKhachHang = h.MaKhachHang
    JOIN TaiKhoan t ON t.MaTaiKhoan = k.MaTaiKhoan
    WHERE @TrangThai IS NULL OR h.TrangThai = @TrangThai
    ORDER BY h.NgayNop, h.MaHoSoKyc
    OFFSET (@Trang - 1) * @SoDong ROWS FETCH NEXT @SoDong ROWS ONLY;
END
GO
CREATE OR ALTER PROCEDURE usp_KYC_LayChiTiet @MaTaiKhoan INT, @MaHoSoKyc INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') AND NOT EXISTS
       (SELECT 1 FROM HoSoXacMinhDanhTinh WHERE MaHoSoKyc = @MaHoSoKyc AND MaKhachHang = (SELECT MaKhachHang FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan))
        THROW 50403, N'Không được xem hồ sơ KYC của người khác.', 1;
    SELECT h.*, k.SoCccd, k.NgaySinh, k.DiaChi, t.HoTen, t.Email, t.SoDienThoai
    FROM HoSoXacMinhDanhTinh h
    JOIN KhachHang k ON k.MaKhachHang = h.MaKhachHang
    JOIN TaiKhoan t ON t.MaTaiKhoan = k.MaTaiKhoan
    WHERE h.MaHoSoKyc = @MaHoSoKyc;
END
GO
CREATE OR ALTER PROCEDURE usp_KYC_CuaToi @MaTaiKhoan INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaHoSoKyc, LoaiGiayTo, TrangThai, LyDoTuChoi, NgayNop, NgayDuyet
    FROM HoSoXacMinhDanhTinh WHERE MaKhachHang = (SELECT MaKhachHang FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan)
    ORDER BY MaHoSoKyc DESC;
END
GO

/* ===================== Hợp đồng ===================== */
CREATE OR ALTER PROCEDURE usp_MauHopDong_DanhSach @LoaiHopDong NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MaMau, TenMau, LoaiHopDong, NoiDung FROM MauHopDong
    WHERE DangDung = 1 AND (@LoaiHopDong IS NULL OR LoaiHopDong = @LoaiHopDong) ORDER BY TenMau;
END
GO
CREATE OR ALTER PROCEDURE usp_HopDong_Tao
    @MaTaiKhoan INT, @MaTinDang INT, @MaKhachHang INT, @NoiDung NVARCHAR(MAX),
    @TongGiaTri BIGINT = NULL, @NgayBatDau DATE = NULL, @NgayKetThuc DATE = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @VaiTro VARCHAR(20) = ISNULL((SELECT KyHieuVaiTro FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan), ''), @MaMG INT, @CanHo INT, @Loai NVARCHAR(20), @Gia BIGINT;
    IF @VaiTro NOT IN ('QUAN_TRI', 'MOI_GIOI') THROW 50403, N'Chỉ môi giới hoặc Admin được lập hợp đồng.', 1;
    IF NULLIF(LTRIM(@NoiDung), N'') IS NULL THROW 50400, N'Nội dung hợp đồng không được trống.', 1;

    BEGIN TRAN;
    SELECT @MaMG = MaMoiGioi, @CanHo = MaCanHo, @Loai = IIF(LoaiGiaoDich = N'Bán', N'Mua bán', N'Cho thuê'), @Gia = GiaNiemYet
    FROM TinDang WITH (UPDLOCK) WHERE MaTinDang = @MaTinDang AND DaXoaMem = 0 AND TrangThai = N'Đã duyệt';
    IF @CanHo IS NULL THROW 50409, N'Tin đăng chưa được duyệt hoặc không còn hiệu lực.', 1;
    IF @VaiTro = 'MOI_GIOI' AND ISNULL((SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan), 0) <> @MaMG
        THROW 50403, N'Chỉ môi giới phụ trách tin được lập hợp đồng cho tin này.', 1;
    IF NOT EXISTS (SELECT 1 FROM CanHo WITH (UPDLOCK, HOLDLOCK) WHERE MaCanHo = @CanHo AND DaXoaMem = 0 AND TrangThai = N'Còn trống')
        THROW 50409, N'Căn hộ đang giao dịch hoặc đã bán/thuê.', 1;
    IF NOT EXISTS (SELECT 1 FROM KhachHang k JOIN TaiKhoan t ON t.MaTaiKhoan = k.MaTaiKhoan
                   WHERE k.MaKhachHang = @MaKhachHang AND k.TrangThaiKyc = N'Đã xác minh' AND t.TrangThaiHoatDong = 1)
        THROW 50409, N'Khách hàng chưa được xác minh KYC.', 1;

    IF @Loai = N'Cho thuê' AND (@NgayBatDau IS NULL OR @NgayKetThuc IS NULL OR @NgayKetThuc <= @NgayBatDau)
        THROW 50400, N'Hợp đồng thuê cần ngày bắt đầu và ngày kết thúc hợp lệ.', 1;
    IF @Loai = N'Mua bán' SET @NgayKetThuc = NULL;
    /* Giá thuê trên tin là theo tháng: tổng giá trị = giá x số tháng (tròn tháng) */
    IF @TongGiaTri IS NULL
        SET @TongGiaTri = IIF(@Loai = N'Mua bán', @Gia, @Gia * DATEDIFF(MONTH, @NgayBatDau, DATEADD(DAY, 1, @NgayKetThuc)));
    IF ISNULL(@TongGiaTri, 0) <= 0 THROW 50400, N'Tổng giá trị hợp đồng phải lớn hơn 0.', 1;

    DECLARE @Stt INT;
    SET @Stt = NEXT VALUE FOR seq_HopDong;
    DECLARE @So VARCHAR(30) = CONCAT(IIF(@Loai = N'Mua bán', 'HDMB-', 'HDCT-'), YEAR(GETDATE()), '-', FORMAT(@Stt, '0000'));
    INSERT HopDong (SoHopDong, MaTinDang, MaCanHo, MaKhachHang, MaMoiGioi, LoaiHopDong, TongGiaTri, NgayBatDau, NgayKetThuc)
    VALUES (@So, @MaTinDang, @CanHo, @MaKhachHang, @MaMG, @Loai, @TongGiaTri, @NgayBatDau, @NgayKetThuc);
    DECLARE @Ma INT = SCOPE_IDENTITY();
    INSERT PhienBanHopDong (MaHopDong, SoPhienBan, NoiDungBanChup, NguoiTao) VALUES (@Ma, 1, @NoiDung, @MaTaiKhoan);
    UPDATE CanHo SET TrangThai = N'Đang giao dịch' WHERE MaCanHo = @CanHo;
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'TAO_HOP_DONG', 'HopDong', @Ma;
    COMMIT;
    SELECT @Ma AS MaHopDong, @So AS SoHopDong;
END
GO
CREATE OR ALTER PROCEDURE usp_HopDong_SuaDieuKhoan     -- mỗi lần sửa sinh 1 phiên bản mới
    @MaTaiKhoan INT, @MaHopDong INT, @NoiDung NVARCHAR(MAX),
    @TongGiaTri BIGINT = NULL, @NgayBatDau DATE = NULL, @NgayKetThuc DATE = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @TT NVARCHAR(30), @MaMG INT, @PB INT, @MaKH INT;
    IF NULLIF(LTRIM(@NoiDung), N'') IS NULL THROW 50400, N'Nội dung hợp đồng không được trống.', 1;
    BEGIN TRAN;
    SELECT @TT = TrangThai, @MaMG = MaMoiGioi, @PB = PhienBanHienTai, @MaKH = MaKhachHang
    FROM HopDong WITH (UPDLOCK) WHERE MaHopDong = @MaHopDong AND DaXoaMem = 0;
    IF @TT IS NULL THROW 50404, N'Không tìm thấy hợp đồng.', 1;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') AND ISNULL((SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan), 0) <> @MaMG
        THROW 50403, N'Không phải hợp đồng bạn phụ trách.', 1;
    IF @TT NOT IN (N'Nháp', N'Chờ ký') THROW 50409, N'Chỉ sửa hợp đồng chưa ký.', 1;
    UPDATE HopDong SET PhienBanHienTai = @PB + 1,
           TongGiaTri  = ISNULL(@TongGiaTri, TongGiaTri),
           NgayBatDau  = ISNULL(@NgayBatDau, NgayBatDau),
           NgayKetThuc = ISNULL(@NgayKetThuc, NgayKetThuc)
    WHERE MaHopDong = @MaHopDong;
    INSERT PhienBanHopDong (MaHopDong, SoPhienBan, NoiDungBanChup, NguoiTao) VALUES (@MaHopDong, @PB + 1, @NoiDung, @MaTaiKhoan);
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'SUA_HOP_DONG', 'HopDong', @MaHopDong;
    IF @TT = N'Chờ ký'
    BEGIN
        DECLARE @Nhan INT = (SELECT MaTaiKhoan FROM KhachHang WHERE MaKhachHang = @MaKH);
        EXEC usp_ThongBao_Gui @Nhan, N'Hợp đồng vừa được cập nhật', N'Vui lòng đọc lại phiên bản mới trước khi ký.';
    END
    COMMIT;
    SELECT @PB + 1 AS SoPhienBan;
END
GO
CREATE OR ALTER PROCEDURE usp_HopDong_GuiKy @MaTaiKhoan INT, @MaHopDong INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @MaMG INT, @MaKH INT, @So VARCHAR(30);
    BEGIN TRAN;
    SELECT @MaMG = MaMoiGioi, @MaKH = MaKhachHang, @So = SoHopDong FROM HopDong WITH (UPDLOCK)
    WHERE MaHopDong = @MaHopDong AND DaXoaMem = 0 AND TrangThai = N'Nháp';
    IF @So IS NULL THROW 50409, N'Hợp đồng không tồn tại hoặc không ở trạng thái Nháp.', 1;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') AND ISNULL((SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan), 0) <> @MaMG
        THROW 50403, N'Không phải hợp đồng bạn phụ trách.', 1;
    UPDATE HopDong SET TrangThai = N'Chờ ký' WHERE MaHopDong = @MaHopDong;
    DECLARE @Nhan INT = (SELECT MaTaiKhoan FROM KhachHang WHERE MaKhachHang = @MaKH);
    EXEC usp_ThongBao_Gui @Nhan, N'Bạn có hợp đồng chờ ký', @So;
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'GUI_KY_HOP_DONG', 'HopDong', @MaHopDong;
    COMMIT;
END
GO
/* API phải gọi usp_MaXacThuc_KiemTra (KY_HOP_DONG, @MaThamChieu = @MaHopDong) thành công TRƯỚC khi gọi thủ tục này. */
CREATE OR ALTER PROCEDURE usp_HopDong_Ky
    @MaTaiKhoan INT, @MaHopDong INT, @SoPhienBan INT, @DuLieuChuKy NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @MaKH INT = (SELECT MaKhachHang FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan), @TT NVARCHAR(30), @PB INT, @Chu INT, @CanHo INT, @Tin INT,
            @MaMG INT, @Loai NVARCHAR(20), @Tong BIGINT, @So VARCHAR(30), @TyLe DECIMAL(5,2);
    IF NULLIF(@DuLieuChuKy, N'') IS NULL THROW 50400, N'Thiếu chữ ký.', 1;
    BEGIN TRAN;
    SELECT @TT = TrangThai, @PB = PhienBanHienTai, @Chu = MaKhachHang, @CanHo = MaCanHo, @Tin = MaTinDang,
           @MaMG = MaMoiGioi, @Loai = LoaiHopDong, @Tong = TongGiaTri, @So = SoHopDong
    FROM HopDong WITH (UPDLOCK) WHERE MaHopDong = @MaHopDong AND DaXoaMem = 0;
    IF @TT IS NULL THROW 50404, N'Không tìm thấy hợp đồng.', 1;
    IF @MaKH IS NULL OR @MaKH <> @Chu THROW 50403, N'Đây không phải hợp đồng của bạn.', 1;
    IF @TT <> N'Chờ ký' THROW 50409, N'Hợp đồng không ở trạng thái Chờ ký.', 1;
    IF @PB <> @SoPhienBan THROW 50409, N'Hợp đồng đã được sửa sau khi bạn mở. Hãy đọc lại phiên bản mới.', 1;
    IF NOT EXISTS (SELECT 1 FROM KhachHang WHERE MaKhachHang = @MaKH AND TrangThaiKyc = N'Đã xác minh')
        THROW 50409, N'Bạn chưa được xác minh KYC.', 1;

    UPDATE HopDong SET TrangThai = N'Đã ký', NgayKy = SYSDATETIME(), DuLieuChuKy = @DuLieuChuKy, DuongDanPdf = NULL
    WHERE MaHopDong = @MaHopDong;
    UPDATE CanHo SET TrangThai = IIF(@Loai = N'Mua bán', N'Đã bán', N'Đã thuê') WHERE MaCanHo = @CanHo;
    SELECT @TyLe = TyLeHoaHong FROM TinDang WHERE MaTinDang = @Tin;
    UPDATE TinDang SET TrangThai = N'Đã giao dịch' WHERE MaTinDang = @Tin;
    INSERT HoaHongMoiGioi (MaHopDong, MaMoiGioi, TyLeHoaHong, SoTienHoaHong)
    VALUES (@MaHopDong, @MaMG, @TyLe, CAST(ROUND(CAST(@Tong AS DECIMAL(19,0)) * @TyLe / 100, 0) AS BIGINT));
    UPDATE YeuCauGiaoDich SET TrangThai = N'Đã đóng' WHERE MaTinDang = @Tin;

    DECLARE @Moi NVARCHAR(MAX) = (SELECT N'Đã ký' AS TrangThai, @PB AS SoPhienBan FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'KY_HOP_DONG', 'HopDong', @MaHopDong, N'{"TrangThai":"Chờ ký"}', @Moi;
    DECLARE @NhanMG INT = (SELECT MaTaiKhoan FROM MoiGioi WHERE MaMoiGioi = @MaMG);
    EXEC usp_ThongBao_Gui @MaTaiKhoan, N'Ký hợp đồng thành công', @So;
    EXEC usp_ThongBao_Gui @NhanMG, N'Khách hàng đã ký hợp đồng', @So;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_HopDong_Huy @MaTaiKhoan INT, @MaHopDong INT, @LyDo NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @TT NVARCHAR(30), @MaMG INT, @MaKH INT, @CanHo INT, @So VARCHAR(30);
    IF NULLIF(LTRIM(@LyDo), N'') IS NULL THROW 50400, N'Bắt buộc nhập lý do hủy.', 1;
    BEGIN TRAN;
    SELECT @TT = TrangThai, @MaMG = MaMoiGioi, @MaKH = MaKhachHang, @CanHo = MaCanHo, @So = SoHopDong
    FROM HopDong WITH (UPDLOCK) WHERE MaHopDong = @MaHopDong AND DaXoaMem = 0;
    IF @TT IS NULL THROW 50404, N'Không tìm thấy hợp đồng.', 1;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') AND ISNULL((SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan), 0) <> @MaMG
        THROW 50403, N'Không phải hợp đồng bạn phụ trách.', 1;
    IF @TT NOT IN (N'Nháp', N'Chờ ký') THROW 50409, N'Chỉ hủy được hợp đồng chưa ký.', 1;
    UPDATE HopDong SET TrangThai = N'Đã hủy', LyDoHuy = @LyDo WHERE MaHopDong = @MaHopDong;
    UPDATE CanHo SET TrangThai = N'Còn trống' WHERE MaCanHo = @CanHo AND TrangThai = N'Đang giao dịch';
    DECLARE @Moi NVARCHAR(MAX) = (SELECT N'Đã hủy' AS TrangThai, @LyDo AS LyDoHuy FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'HUY_HOP_DONG', 'HopDong', @MaHopDong, NULL, @Moi;
    IF @TT = N'Chờ ký'
    BEGIN
        DECLARE @Nhan INT = (SELECT MaTaiKhoan FROM KhachHang WHERE MaKhachHang = @MaKH);
        EXEC usp_ThongBao_Gui @Nhan, N'Hợp đồng đã bị hủy', @So;
    END
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_HopDong_ThanhLy @MaTaiKhoan INT, @MaHopDong INT    -- kết thúc thuê, mở lại căn
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được thanh lý hợp đồng.', 1;
    DECLARE @CanHo INT;
    BEGIN TRAN;
    SELECT @CanHo = MaCanHo FROM HopDong WITH (UPDLOCK)
    WHERE MaHopDong = @MaHopDong AND LoaiHopDong = N'Cho thuê' AND TrangThai = N'Đã ký';
    IF @CanHo IS NULL THROW 50409, N'Chỉ thanh lý được hợp đồng cho thuê đã ký.', 1;
    UPDATE HopDong SET TrangThai = N'Đã thanh lý' WHERE MaHopDong = @MaHopDong;
    UPDATE CanHo SET TrangThai = N'Còn trống' WHERE MaCanHo = @CanHo AND TrangThai = N'Đã thuê';
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'THANH_LY_HOP_DONG', 'HopDong', @MaHopDong;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_HopDong_GanPdf @MaHopDong INT, @DuongDanPdf NVARCHAR(500)   -- job nền gọi sau khi ký
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @PB INT;
    BEGIN TRAN;
    SELECT @PB = PhienBanHienTai FROM HopDong WITH (UPDLOCK)
    WHERE MaHopDong = @MaHopDong AND TrangThai = N'Đã ký' AND DuongDanPdf IS NULL;
    IF @PB IS NOT NULL    -- đã gắn rồi thì bỏ qua để job chạy lại không lỗi
    BEGIN
        UPDATE HopDong SET DuongDanPdf = @DuongDanPdf WHERE MaHopDong = @MaHopDong;
        UPDATE PhienBanHopDong SET DuongDanPdf = @DuongDanPdf
        WHERE MaHopDong = @MaHopDong AND SoPhienBan = @PB AND DuongDanPdf IS NULL;
    END
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_HopDong_LayChiTiet @MaTaiKhoan INT, @MaHopDong INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM HopDong h WHERE h.MaHopDong = @MaHopDong AND h.DaXoaMem = 0 AND (
            EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI')
         OR h.MaMoiGioi = (SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan)
         OR (h.MaKhachHang = (SELECT MaKhachHang FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan) AND h.TrangThai <> N'Nháp')))
        THROW 50404, N'Không tìm thấy hợp đồng.', 1;
    SELECT h.*, p.NoiDungBanChup, c.MaSoCan, d.TenDuAn, tkk.HoTen AS TenKhachHang, tkm.HoTen AS TenMoiGioi
    FROM HopDong h
    JOIN PhienBanHopDong p ON p.MaHopDong = h.MaHopDong AND p.SoPhienBan = h.PhienBanHienTai
    JOIN CanHo c ON c.MaCanHo = h.MaCanHo
    JOIN DuAn d ON d.MaDuAn = c.MaDuAn
    JOIN KhachHang k ON k.MaKhachHang = h.MaKhachHang
    JOIN TaiKhoan tkk ON tkk.MaTaiKhoan = k.MaTaiKhoan
    JOIN MoiGioi m ON m.MaMoiGioi = h.MaMoiGioi
    JOIN TaiKhoan tkm ON tkm.MaTaiKhoan = m.MaTaiKhoan
    WHERE h.MaHopDong = @MaHopDong;
END
GO
CREATE OR ALTER PROCEDURE usp_HopDong_DanhSach
    @MaTaiKhoan INT, @TrangThai NVARCHAR(30) = NULL, @TuKhoa NVARCHAR(100) = NULL, @Trang INT = 1, @SoDong INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @VaiTro VARCHAR(20) = ISNULL((SELECT KyHieuVaiTro FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan), ''), @MaMG INT = (SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan),
            @MaKH INT = (SELECT MaKhachHang FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan);
    IF @VaiTro = '' THROW 50403, N'Không có quyền.', 1;
    SET @Trang = IIF(@Trang > 0, @Trang, 1); SET @SoDong = IIF(@SoDong BETWEEN 1 AND 10000, @SoDong, 20);
    DECLARE @k NVARCHAR(110) = N'%' + @TuKhoa + N'%';
    SELECT h.MaHopDong, h.SoHopDong, h.LoaiHopDong, h.TongGiaTri, h.TrangThai, h.PhienBanHienTai, h.NgayTao, h.NgayKy,
           h.NgayBatDau, h.NgayKetThuc, h.DuongDanPdf, c.MaSoCan, d.TenDuAn, tkk.HoTen AS TenKhachHang,
           COUNT(*) OVER() AS TongSoDong
    FROM HopDong h
    JOIN CanHo c ON c.MaCanHo = h.MaCanHo
    JOIN DuAn d ON d.MaDuAn = c.MaDuAn
    JOIN KhachHang kh ON kh.MaKhachHang = h.MaKhachHang
    JOIN TaiKhoan tkk ON tkk.MaTaiKhoan = kh.MaTaiKhoan
    WHERE h.DaXoaMem = 0
      AND (@VaiTro = 'QUAN_TRI' OR h.MaMoiGioi = @MaMG OR (h.MaKhachHang = @MaKH AND h.TrangThai <> N'Nháp'))
      AND (@TrangThai IS NULL OR h.TrangThai = @TrangThai)
      AND (@TuKhoa IS NULL OR h.SoHopDong LIKE @k OR tkk.HoTen COLLATE Latin1_General_100_CI_AI LIKE @k OR c.MaSoCan LIKE @k)
    ORDER BY h.NgayTao DESC, h.MaHopDong DESC
    OFFSET (@Trang - 1) * @SoDong ROWS FETCH NEXT @SoDong ROWS ONLY
    OPTION (RECOMPILE);
END
GO
CREATE OR ALTER PROCEDURE usp_HopDong_LichSuPhienBan @MaTaiKhoan INT, @MaHopDong INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') AND NOT EXISTS
       (SELECT 1 FROM HopDong WHERE MaHopDong = @MaHopDong AND MaMoiGioi = (SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan))
        THROW 50403, N'Không có quyền xem lịch sử hợp đồng.', 1;
    SELECT p.SoPhienBan, p.NoiDungBanChup, p.DuongDanPdf, p.NgayTao, t.HoTen AS NguoiTao
    FROM PhienBanHopDong p JOIN TaiKhoan t ON t.MaTaiKhoan = p.NguoiTao
    WHERE p.MaHopDong = @MaHopDong ORDER BY p.SoPhienBan DESC;
END
GO

/* ===================== Hóa đơn ===================== */
CREATE OR ALTER PROCEDURE usp_HoaDon_Lap
    @MaTaiKhoan INT, @MaHopDong INT, @DotThanhToan NVARCHAR(50), @TienTruocThue BIGINT, @TienThue BIGINT = 0
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được lập hóa đơn.', 1;
    DECLARE @Tong BIGINT, @MaKH INT;
    BEGIN TRAN;
    SELECT @Tong = TongGiaTri, @MaKH = MaKhachHang FROM HopDong WITH (UPDLOCK, HOLDLOCK)
    WHERE MaHopDong = @MaHopDong AND TrangThai = N'Đã ký' AND DaXoaMem = 0;
    IF @Tong IS NULL THROW 50409, N'Chỉ lập hóa đơn cho hợp đồng Đã ký.', 1;
    IF EXISTS (SELECT 1 FROM HoaDon WHERE MaHopDong = @MaHopDong AND DotThanhToan = @DotThanhToan
               AND TrangThai <> N'Đã hủy' AND DaXoaMem = 0)
        THROW 50409, N'Đợt thanh toán này đã có hóa đơn.', 1;
    IF @TienTruocThue + ISNULL((SELECT SUM(TienTruocThue) FROM HoaDon
                                WHERE MaHopDong = @MaHopDong AND TrangThai <> N'Đã hủy' AND DaXoaMem = 0), 0) > @Tong
        THROW 50409, N'Tổng các hóa đơn vượt giá trị hợp đồng.', 1;
    DECLARE @Stt INT;
    SET @Stt = NEXT VALUE FOR seq_HoaDon;
    DECLARE @So VARCHAR(30) = CONCAT('HD-', YEAR(GETDATE()), '-', FORMAT(@Stt, '0000'));
    INSERT HoaDon (SoHoaDon, MaHopDong, DotThanhToan, TienTruocThue, TienThue)
    VALUES (@So, @MaHopDong, @DotThanhToan, @TienTruocThue, @TienThue);
    DECLARE @Ma INT = SCOPE_IDENTITY();
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'LAP_HOA_DON', 'HoaDon', @Ma;
    DECLARE @Nhan INT = (SELECT MaTaiKhoan FROM KhachHang WHERE MaKhachHang = @MaKH);
    EXEC usp_ThongBao_Gui @Nhan, N'Bạn có hóa đơn mới', @So;
    COMMIT;
    SELECT @Ma AS MaHoaDon, @So AS SoHoaDon;
END
GO
CREATE OR ALTER PROCEDURE usp_HoaDon_CapNhat
    @MaTaiKhoan INT, @MaHoaDon INT, @DotThanhToan NVARCHAR(50), @TienTruocThue BIGINT, @TienThue BIGINT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được sửa hóa đơn.', 1;
    DECLARE @MaHopDong INT, @Tong BIGINT;
    BEGIN TRAN;
    SELECT @MaHopDong = MaHopDong FROM HoaDon WHERE MaHoaDon = @MaHoaDon AND TrangThai = N'Chưa thanh toán' AND DaXoaMem = 0;
    IF @MaHopDong IS NULL THROW 50409, N'Chỉ sửa hóa đơn Chưa thanh toán.', 1;
    SELECT @Tong = TongGiaTri FROM HopDong WITH (UPDLOCK, HOLDLOCK) WHERE MaHopDong = @MaHopDong;
    IF @TienTruocThue + ISNULL((SELECT SUM(TienTruocThue) FROM HoaDon WHERE MaHopDong = @MaHopDong
                                AND MaHoaDon <> @MaHoaDon AND TrangThai <> N'Đã hủy' AND DaXoaMem = 0), 0) > @Tong
        THROW 50409, N'Tổng các hóa đơn vượt giá trị hợp đồng.', 1;
    DECLARE @Cu NVARCHAR(MAX) = (SELECT DotThanhToan, TienTruocThue, TienThue FROM HoaDon WHERE MaHoaDon = @MaHoaDon FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
    UPDATE HoaDon SET DotThanhToan = @DotThanhToan, TienTruocThue = @TienTruocThue, TienThue = @TienThue
    WHERE MaHoaDon = @MaHoaDon AND TrangThai = N'Chưa thanh toán';
    DECLARE @Moi NVARCHAR(MAX) = (SELECT DotThanhToan, TienTruocThue, TienThue FROM HoaDon WHERE MaHoaDon = @MaHoaDon FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'SUA_HOA_DON', 'HoaDon', @MaHoaDon, @Cu, @Moi;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_HoaDon_XacNhanThanhToan @MaTaiKhoan INT, @MaHoaDon INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được xác nhận thanh toán.', 1;
    BEGIN TRAN;
    UPDATE HoaDon SET TrangThai = N'Đã thanh toán', NgayThanhToan = SYSDATETIME()
    WHERE MaHoaDon = @MaHoaDon AND TrangThai = N'Chưa thanh toán' AND DaXoaMem = 0;
    IF @@ROWCOUNT = 0 THROW 50409, N'Hóa đơn không ở trạng thái Chưa thanh toán.', 1;
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'THANH_TOAN_HOA_DON', 'HoaDon', @MaHoaDon;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_HoaDon_Huy @MaTaiKhoan INT, @MaHoaDon INT, @LyDo NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được hủy hóa đơn.', 1;
    IF NULLIF(LTRIM(@LyDo), N'') IS NULL THROW 50400, N'Bắt buộc nhập lý do hủy.', 1;
    BEGIN TRAN;
    UPDATE HoaDon SET TrangThai = N'Đã hủy', LyDoHuy = @LyDo
    WHERE MaHoaDon = @MaHoaDon AND TrangThai = N'Chưa thanh toán' AND DaXoaMem = 0;
    IF @@ROWCOUNT = 0 THROW 50409, N'Chỉ hủy hóa đơn Chưa thanh toán.', 1;
    DECLARE @Moi NVARCHAR(MAX) = (SELECT N'Đã hủy' AS TrangThai, @LyDo AS LyDoHuy FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'HUY_HOA_DON', 'HoaDon', @MaHoaDon, NULL, @Moi;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_HoaDon_DanhSach      -- admin: tất cả; khách: của mình
    @MaTaiKhoan INT, @TrangThai NVARCHAR(30) = NULL, @MaHopDong INT = NULL, @TuKhoa NVARCHAR(100) = NULL,
    @Trang INT = 1, @SoDong INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @VaiTro VARCHAR(20) = ISNULL((SELECT KyHieuVaiTro FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan), ''), @MaKH INT = (SELECT MaKhachHang FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan);
    IF @VaiTro <> 'QUAN_TRI' AND @MaKH IS NULL THROW 50403, N'Không có quyền xem hóa đơn.', 1;
    SET @Trang = IIF(@Trang > 0, @Trang, 1); SET @SoDong = IIF(@SoDong BETWEEN 1 AND 10000, @SoDong, 20);
    DECLARE @k NVARCHAR(110) = N'%' + @TuKhoa + N'%';
    SELECT i.MaHoaDon, i.SoHoaDon, i.MaHopDong, h.SoHopDong, i.DotThanhToan, i.TienTruocThue, i.TienThue, i.TongTien,
           i.TrangThai, i.NgayTao, i.NgayThanhToan, COUNT(*) OVER() AS TongSoDong
    FROM HoaDon i JOIN HopDong h ON h.MaHopDong = i.MaHopDong
    WHERE i.DaXoaMem = 0
      AND (@VaiTro = 'QUAN_TRI' OR h.MaKhachHang = @MaKH)
      AND (@TrangThai IS NULL OR i.TrangThai = @TrangThai)
      AND (@MaHopDong IS NULL OR i.MaHopDong = @MaHopDong)
      AND (@TuKhoa IS NULL OR i.SoHoaDon LIKE @k OR h.SoHopDong LIKE @k)
    ORDER BY i.NgayTao DESC, i.MaHoaDon DESC
    OFFSET (@Trang - 1) * @SoDong ROWS FETCH NEXT @SoDong ROWS ONLY
    OPTION (RECOMPILE);
END
GO
CREATE OR ALTER PROCEDURE usp_HoaDon_LayChiTiet @MaTaiKhoan INT, @MaHoaDon INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM HoaDon i JOIN HopDong h ON h.MaHopDong = i.MaHopDong
                   WHERE i.MaHoaDon = @MaHoaDon AND (EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI')
                         OR h.MaKhachHang = (SELECT MaKhachHang FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan)))
        THROW 50404, N'Không tìm thấy hóa đơn.', 1;
    SELECT i.*, h.SoHopDong, h.LoaiHopDong, h.TongGiaTri, t.HoTen AS TenKhachHang, t.Email, t.SoDienThoai, k.DiaChi
    FROM HoaDon i
    JOIN HopDong h ON h.MaHopDong = i.MaHopDong
    JOIN KhachHang k ON k.MaKhachHang = h.MaKhachHang
    JOIN TaiKhoan t ON t.MaTaiKhoan = k.MaTaiKhoan
    WHERE i.MaHoaDon = @MaHoaDon;
END
GO

/* ===================== Hoa hồng ===================== */
CREATE OR ALTER PROCEDURE usp_HoaHong_DanhSach     -- môi giới chỉ thấy của mình
    @MaTaiKhoan INT, @MaMoiGioi INT = NULL, @TrangThai NVARCHAR(30) = NULL,
    @TuNgay DATE = NULL, @DenNgay DATE = NULL, @Trang INT = 1, @SoDong INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI')
    BEGIN
        SET @MaMoiGioi = (SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan);
        IF @MaMoiGioi IS NULL THROW 50403, N'Không có quyền xem hoa hồng.', 1;
    END
    SET @Trang = IIF(@Trang > 0, @Trang, 1); SET @SoDong = IIF(@SoDong BETWEEN 1 AND 10000, @SoDong, 20);
    SELECT hh.MaHoaHong, hh.MaHopDong, h.SoHopDong, h.TongGiaTri, hh.MaMoiGioi, t.HoTen AS TenMoiGioi,
           hh.TyLeHoaHong, hh.SoTienHoaHong, hh.TrangThai, hh.NgayTao, hh.NgayChiTra,
           COUNT(*) OVER() AS TongSoDong, SUM(hh.SoTienHoaHong) OVER() AS TongHoaHong
    FROM HoaHongMoiGioi hh
    JOIN HopDong h ON h.MaHopDong = hh.MaHopDong
    JOIN MoiGioi m ON m.MaMoiGioi = hh.MaMoiGioi
    JOIN TaiKhoan t ON t.MaTaiKhoan = m.MaTaiKhoan
    WHERE (@MaMoiGioi IS NULL OR hh.MaMoiGioi = @MaMoiGioi)
      AND (@TrangThai IS NULL OR hh.TrangThai = @TrangThai)
      AND (@TuNgay IS NULL OR hh.NgayTao >= @TuNgay)
      AND (@DenNgay IS NULL OR hh.NgayTao < DATEADD(DAY, 1, @DenNgay))
    ORDER BY hh.NgayTao DESC, hh.MaHoaHong DESC
    OFFSET (@Trang - 1) * @SoDong ROWS FETCH NEXT @SoDong ROWS ONLY
    OPTION (RECOMPILE);
END
GO
CREATE OR ALTER PROCEDURE usp_HoaHong_XacNhanChiTra @MaTaiKhoan INT, @MaHoaHong INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được xác nhận chi trả.', 1;
    BEGIN TRAN;
    UPDATE HoaHongMoiGioi SET TrangThai = N'Đã chi trả', NgayChiTra = SYSDATETIME()
    WHERE MaHoaHong = @MaHoaHong AND TrangThai = N'Chờ chi trả';
    IF @@ROWCOUNT = 0 THROW 50409, N'Hoa hồng không ở trạng thái Chờ chi trả.', 1;
    EXEC usp_NhatKy_Ghi @MaTaiKhoan, 'CHI_TRA_HOA_HONG', 'HoaHongMoiGioi', @MaHoaHong;
    COMMIT;
END
GO
CREATE OR ALTER PROCEDURE usp_MoiGioi_DoanhThuCaNhan @MaTaiKhoan INT, @TuNgay DATE = NULL, @DenNgay DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaMG INT = (SELECT MaMoiGioi FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan);
    IF @MaMG IS NULL THROW 50403, N'Chỉ dành cho môi giới.', 1;
    SELECT COUNT(*) AS SoHopDongDaKy,
           ISNULL(SUM(h.TongGiaTri), 0) AS TongGiaTriHopDong,
           ISNULL(SUM(hh.SoTienHoaHong), 0) AS TongHoaHong,
           ISNULL(SUM(IIF(hh.TrangThai = N'Đã chi trả', hh.SoTienHoaHong, 0)), 0) AS DaChiTra,
           ISNULL(SUM(IIF(hh.TrangThai = N'Chờ chi trả', hh.SoTienHoaHong, 0)), 0) AS ChoChiTra
    FROM HoaHongMoiGioi hh JOIN HopDong h ON h.MaHopDong = hh.MaHopDong
    WHERE hh.MaMoiGioi = @MaMG
      AND (@TuNgay IS NULL OR h.NgayKy >= @TuNgay)
      AND (@DenNgay IS NULL OR h.NgayKy < DATEADD(DAY, 1, @DenNgay));
END
GO

/* ===================== Báo cáo (API cache bằng Redis) =====================
   GiaTriHopDong = tổng giá trị hợp đồng đã ký; DoanhThu = tiền trước thuế của hóa đơn đã thanh toán. */
CREATE OR ALTER PROCEDURE usp_BaoCao_TongQuan @MaTaiKhoan INT, @TuNgay DATE, @DenNgay DATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được xem báo cáo.', 1;
    DECLARE @Den DATE = DATEADD(DAY, 1, @DenNgay);

    /* 1. Số tổng */
    SELECT
      (SELECT COUNT(*) FROM TinDang WHERE DaXoaMem = 0 AND NgayTao >= @TuNgay AND NgayTao < @Den) AS SoTinDang,
      (SELECT COUNT(*) FROM HopDong WHERE TrangThai IN (N'Đã ký', N'Đã thanh lý') AND NgayKy >= @TuNgay AND NgayKy < @Den) AS SoHopDongDaKy,
      (SELECT ISNULL(SUM(TongGiaTri), 0) FROM HopDong WHERE TrangThai IN (N'Đã ký', N'Đã thanh lý') AND NgayKy >= @TuNgay AND NgayKy < @Den) AS GiaTriHopDong,
      (SELECT ISNULL(SUM(TienTruocThue), 0) FROM HoaDon WHERE TrangThai = N'Đã thanh toán' AND NgayThanhToan >= @TuNgay AND NgayThanhToan < @Den) AS DoanhThu,
      (SELECT ISNULL(SUM(hh.SoTienHoaHong), 0) FROM HoaHongMoiGioi hh JOIN HopDong h ON h.MaHopDong = hh.MaHopDong
        WHERE hh.TrangThai <> N'Đã hủy' AND h.NgayKy >= @TuNgay AND h.NgayKy < @Den) AS TongHoaHong;

    /* 2. Theo tháng */
    SELECT Thang, SUM(SoHopDong) AS SoHopDong, SUM(GiaTri) AS GiaTriHopDong, SUM(DoanhThu) AS DoanhThu, SUM(HoaHong) AS HoaHong
    FROM (
        SELECT DATEFROMPARTS(YEAR(h.NgayKy), MONTH(h.NgayKy), 1) AS Thang, 1 AS SoHopDong, h.TongGiaTri AS GiaTri,
               CAST(0 AS BIGINT) AS DoanhThu, ISNULL(hh.SoTienHoaHong, 0) AS HoaHong
        FROM HopDong h LEFT JOIN HoaHongMoiGioi hh ON hh.MaHopDong = h.MaHopDong AND hh.TrangThai <> N'Đã hủy'
        WHERE h.TrangThai IN (N'Đã ký', N'Đã thanh lý') AND h.NgayKy >= @TuNgay AND h.NgayKy < @Den
        UNION ALL
        SELECT DATEFROMPARTS(YEAR(NgayThanhToan), MONTH(NgayThanhToan), 1), 0, 0, TienTruocThue, 0
        FROM HoaDon WHERE TrangThai = N'Đã thanh toán' AND NgayThanhToan >= @TuNgay AND NgayThanhToan < @Den
    ) x
    GROUP BY Thang ORDER BY Thang;

    /* 3. Tin đăng theo trạng thái */
    SELECT TrangThai, COUNT(*) AS SoLuong FROM TinDang
    WHERE DaXoaMem = 0 AND NgayTao >= @TuNgay AND NgayTao < @Den GROUP BY TrangThai;

    /* 4. Hoa hồng theo môi giới */
    SELECT m.MaMoiGioi, t.HoTen, COUNT(*) AS SoHopDong, SUM(h.TongGiaTri) AS GiaTriHopDong, SUM(hh.SoTienHoaHong) AS HoaHong
    FROM HoaHongMoiGioi hh
    JOIN HopDong h ON h.MaHopDong = hh.MaHopDong
    JOIN MoiGioi m ON m.MaMoiGioi = hh.MaMoiGioi
    JOIN TaiKhoan t ON t.MaTaiKhoan = m.MaTaiKhoan
    WHERE hh.TrangThai <> N'Đã hủy' AND h.NgayKy >= @TuNgay AND h.NgayKy < @Den
    GROUP BY m.MaMoiGioi, t.HoTen ORDER BY HoaHong DESC;
END
GO

/* ===================== Thông báo, nhật ký ===================== */
CREATE OR ALTER PROCEDURE usp_ThongBao_DanhSach
    @MaTaiKhoan INT, @ChiChuaDoc BIT = 0, @Trang INT = 1, @SoDong INT = 20, @SoChuaDoc INT = 0 OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Trang = IIF(@Trang > 0, @Trang, 1); SET @SoDong = IIF(@SoDong BETWEEN 1 AND 100, @SoDong, 20);
    SELECT @SoChuaDoc = COUNT(*) FROM ThongBao WHERE MaTaiKhoan = @MaTaiKhoan AND DaDoc = 0;
    SELECT MaThongBao, TieuDe, NoiDung, KenhGui, DaDoc, NgayTao, COUNT(*) OVER() AS TongSoDong
    FROM ThongBao
    WHERE MaTaiKhoan = @MaTaiKhoan AND (@ChiChuaDoc = 0 OR DaDoc = 0)
    ORDER BY NgayTao DESC, MaThongBao DESC
    OFFSET (@Trang - 1) * @SoDong ROWS FETCH NEXT @SoDong ROWS ONLY;
END
GO
CREATE OR ALTER PROCEDURE usp_ThongBao_DanhDauDaDoc @MaTaiKhoan INT, @MaThongBao INT = NULL    -- NULL = tất cả
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE ThongBao SET DaDoc = 1
    WHERE MaTaiKhoan = @MaTaiKhoan AND DaDoc = 0 AND (@MaThongBao IS NULL OR MaThongBao = @MaThongBao);
END
GO
CREATE OR ALTER PROCEDURE usp_NhatKy_TimKiem
    @MaTaiKhoan INT, @MaNguoiThucHien INT = NULL, @HanhDong VARCHAR(50) = NULL, @TenDoiTuong VARCHAR(50) = NULL,
    @MaDoiTuong INT = NULL, @TuNgay DATE = NULL, @DenNgay DATE = NULL, @Trang INT = 1, @SoDong INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM vw_NguoiDung WHERE MaTaiKhoan = @MaTaiKhoan AND KyHieuVaiTro = 'QUAN_TRI') THROW 50403, N'Chỉ Admin được xem nhật ký.', 1;
    SET @Trang = IIF(@Trang > 0, @Trang, 1); SET @SoDong = IIF(@SoDong BETWEEN 1 AND 10000, @SoDong, 20);
    SELECT n.*, t.HoTen AS NguoiThucHien, COUNT(*) OVER() AS TongSoDong
    FROM NhatKyHeThong n LEFT JOIN TaiKhoan t ON t.MaTaiKhoan = n.MaTaiKhoan
    WHERE (@MaNguoiThucHien IS NULL OR n.MaTaiKhoan = @MaNguoiThucHien)
      AND (@HanhDong IS NULL OR n.HanhDong = @HanhDong)
      AND (@TenDoiTuong IS NULL OR n.TenDoiTuong = @TenDoiTuong)
      AND (@MaDoiTuong IS NULL OR n.MaDoiTuong = @MaDoiTuong)
      AND (@TuNgay IS NULL OR n.NgayTao >= @TuNgay)
      AND (@DenNgay IS NULL OR n.NgayTao < DATEADD(DAY, 1, @DenNgay))
    ORDER BY n.MaNhatKy DESC
    OFFSET (@Trang - 1) * @SoDong ROWS FETCH NEXT @SoDong ROWS ONLY
    OPTION (RECOMPILE);
END
GO
