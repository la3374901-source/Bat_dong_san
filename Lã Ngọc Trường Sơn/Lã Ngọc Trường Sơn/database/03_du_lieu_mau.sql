-- Dữ liệu mẫu quản lý bất động sản (hơn 2.000 bản ghi). Chạy lại nhiều lần không bị trùng.
-- Mọi tài khoản mẫu dùng mật khẩu: Abc@123456  (băm theo PasswordHasher của ASP.NET Core)
--   admin@bds.vn | moigioi01..20@bds.vn | khach001..200@bds.vn
USE QuanLyBatDongSan;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;

DECLARE @matKhau VARCHAR(255) = 'AQAAAAIAAYagAAAAEPcROG8+yZw9f8A8DTOP+b84U4a9/aSw0+4ETVmmMSaTDeaDXp7mV5vEupy1mY53zQ==';
DECLARE @so TABLE (n INT PRIMARY KEY);
INSERT INTO @so SELECT TOP (200) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) FROM sys.all_objects;

-- Vai trò
INSERT INTO VaiTro (KyHieuVaiTro, TenVaiTro, MoTa)
SELECT v.KyHieu, v.Ten, v.MoTa
FROM (VALUES ('QUAN_TRI', N'Quản trị', N'Quản lý toàn hệ thống'),
             ('MOI_GIOI', N'Môi giới', N'Đăng tin, lập hợp đồng'),
             ('KHACH_HANG', N'Khách hàng', N'Tìm căn hộ, ký hợp đồng')) v(KyHieu, Ten, MoTa)
WHERE NOT EXISTS (SELECT 1 FROM VaiTro r WHERE r.KyHieuVaiTro = v.KyHieu);
DECLARE @vtAdmin INT = (SELECT MaVaiTro FROM VaiTro WHERE KyHieuVaiTro = 'QUAN_TRI');
DECLARE @vtMG INT    = (SELECT MaVaiTro FROM VaiTro WHERE KyHieuVaiTro = 'MOI_GIOI');
DECLARE @vtKH INT    = (SELECT MaVaiTro FROM VaiTro WHERE KyHieuVaiTro = 'KHACH_HANG');

-- Quyền: màn hình + hành động
INSERT INTO Quyen (ManHinh, HanhDong)
SELECT v.ManHinh, h.value
FROM (VALUES ('TAI_KHOAN', 'XEM,THEM,SUA,KHOA'), ('PHAN_QUYEN', 'XEM,SUA'), ('MOI_GIOI', 'XEM,THEM,SUA'),
             ('KHACH_HANG', 'XEM,THEM,SUA'), ('DU_AN', 'XEM,THEM,SUA,XOA,NHAP_XUAT'), ('CAN_HO', 'XEM,THEM,SUA,XOA,NHAP_XUAT'),
             ('TIN_DANG', 'XEM,THEM,SUA,XOA,GUI_DUYET'), ('DUYET_TIN', 'XEM,DUYET'), ('KYC', 'XEM,NOP'),
             ('DUYET_KYC', 'XEM,DUYET'), ('HOP_DONG', 'XEM,THEM,SUA,HUY,KY,XUAT_PDF,THANH_LY'),
             ('HOA_DON', 'XEM,THEM,SUA,HUY,THANH_TOAN,XUAT_PDF'), ('HOA_HONG', 'XEM,CHI_TRA'),
             ('BAO_CAO', 'XEM,XUAT'), ('NHAT_KY', 'XEM'), ('THONG_BAO', 'XEM')) v(ManHinh, DsHanhDong)
CROSS APPLY STRING_SPLIT(v.DsHanhDong, ',') h
WHERE NOT EXISTS (SELECT 1 FROM Quyen q WHERE q.ManHinh = v.ManHinh AND q.HanhDong = h.value);

-- Gán quyền mặc định (chỉ khi chưa gán, để không ghi đè phần Admin đã chỉnh)
IF NOT EXISTS (SELECT 1 FROM VaiTroQuyen)
BEGIN
    INSERT INTO VaiTroQuyen (MaVaiTro, MaQuyen)
    SELECT @vtAdmin, MaQuyen FROM Quyen
    WHERE NOT (ManHinh = 'KYC' AND HanhDong = 'NOP')
      AND NOT (ManHinh = 'HOP_DONG' AND HanhDong = 'KY')
      AND NOT (ManHinh = 'TIN_DANG' AND HanhDong IN ('THEM', 'SUA', 'GUI_DUYET'));

    INSERT INTO VaiTroQuyen (MaVaiTro, MaQuyen)
    SELECT @vtMG, MaQuyen FROM Quyen
    WHERE ManHinh IN ('TIN_DANG', 'THONG_BAO')
       OR (ManHinh IN ('DU_AN', 'CAN_HO', 'HOA_HONG') AND HanhDong = 'XEM')
       OR (ManHinh = 'HOP_DONG' AND HanhDong IN ('XEM', 'THEM', 'SUA', 'HUY', 'XUAT_PDF'));

    INSERT INTO VaiTroQuyen (MaVaiTro, MaQuyen)
    SELECT @vtKH, MaQuyen FROM Quyen
    WHERE ManHinh IN ('KYC', 'THONG_BAO')
       OR (ManHinh IN ('DU_AN', 'CAN_HO', 'TIN_DANG') AND HanhDong = 'XEM')
       OR (ManHinh = 'HOP_DONG' AND HanhDong IN ('XEM', 'KY', 'XUAT_PDF'))
       OR (ManHinh = 'HOA_DON' AND HanhDong IN ('XEM', 'XUAT_PDF'));
END

-- Tài khoản: 1 admin, 20 môi giới, 200 khách hàng
IF NOT EXISTS (SELECT 1 FROM TaiKhoan WHERE Email = 'admin@bds.vn')
    INSERT INTO TaiKhoan (Email, MatKhauBam, HoTen, SoDienThoai, MaVaiTro)
    VALUES ('admin@bds.vn', @matKhau, N'Quản trị viên', '0900000000', @vtAdmin);

INSERT INTO TaiKhoan (Email, MatKhauBam, HoTen, SoDienThoai, MaVaiTro)
SELECT v.Email, @matKhau,
       CONCAT(CHOOSE(1 + v.n % 8, N'Nguyễn', N'Trần', N'Lê', N'Phạm', N'Hoàng', N'Vũ', N'Đặng', N'Bùi'), N' ',
              CHOOSE(1 + v.n % 7, N'Văn', N'Thị', N'Minh', N'Quốc', N'Thanh', N'Hữu', N'Ngọc'), N' ',
              CHOOSE(1 + v.n % 19, N'An', N'Bình', N'Cường', N'Dung', N'Giang', N'Hà', N'Hải', N'Hùng', N'Khánh', N'Lan',
                                   N'Linh', N'Long', N'Mai', N'Nam', N'Phong', N'Quân', N'Sơn', N'Thảo', N'Trang')),
       CONCAT(v.DauSo, FORMAT(v.n, '0000000')), v.MaVaiTro
FROM (SELECT n, CONCAT('moigioi', FORMAT(n, '00'), '@bds.vn') AS Email, '091' AS DauSo, @vtMG AS MaVaiTro FROM @so WHERE n <= 20
      UNION ALL
      SELECT n, CONCAT('khach', FORMAT(n, '000'), '@bds.vn'), '098', @vtKH FROM @so) v
WHERE NOT EXISTS (SELECT 1 FROM TaiKhoan t WHERE t.Email = v.Email);

DECLARE @admin INT = (SELECT MaTaiKhoan FROM TaiKhoan WHERE Email = 'admin@bds.vn');

INSERT INTO MoiGioi (MaTaiKhoan, SoChungChi, TyLeHoaHongMacDinh)
SELECT t.MaTaiKhoan, CONCAT('CCMG-', FORMAT(s.n, '0000')), 1.5 + (s.n % 4) * 0.5
FROM @so s JOIN TaiKhoan t ON t.Email = CONCAT('moigioi', FORMAT(s.n, '00'), '@bds.vn')
WHERE s.n <= 20 AND NOT EXISTS (SELECT 1 FROM MoiGioi m WHERE m.MaTaiKhoan = t.MaTaiKhoan);

INSERT INTO KhachHang (MaTaiKhoan, NgaySinh, DiaChi)
SELECT t.MaTaiKhoan, DATEADD(DAY, s.n * 37, '1975-01-01'), CONCAT(s.n, N' đường Lê Lợi')
FROM @so s JOIN TaiKhoan t ON t.Email = CONCAT('khach', FORMAT(s.n, '000'), '@bds.vn')
WHERE NOT EXISTS (SELECT 1 FROM KhachHang k WHERE k.MaTaiKhoan = t.MaTaiKhoan);

-- 20 dự án
INSERT INTO DuAn (KyHieuDuAn, TenDuAn, DiaChi, PhuongXa, TinhThanh, ChuDauTu, TongSoCan, TrangThai)
SELECT CONCAT('DA-', FORMAT(v.n, '000')), v.Ten, CONCAT(v.n * 12, N' ', v.Duong), v.PhuongXa, v.TinhThanh,
       CHOOSE(1 + v.n % 3, N'Công ty CP Địa ốc Sao Mai', N'Tập đoàn An Phát', N'Công ty TNHH Nhà Việt'), 100,
       CHOOSE(1 + v.n % 3, N'Đang mở bán', N'Hoàn thành', N'Đang mở bán')
FROM (VALUES
 (1,  N'Sao Mai Riverside',   N'Nguyễn Huệ',        N'Phường Sài Gòn',      N'TP. Hồ Chí Minh'),
 (2,  N'An Phát Garden',      N'Lê Thánh Tôn',      N'Phường Bến Thành',    N'TP. Hồ Chí Minh'),
 (3,  N'Nhà Việt Thủ Đức',    N'Võ Văn Ngân',       N'Phường Thủ Đức',      N'TP. Hồ Chí Minh'),
 (4,  N'Sunlight An Khánh',   N'Mai Chí Thọ',       N'Phường An Khánh',     N'TP. Hồ Chí Minh'),
 (5,  N'Green Bình Thạnh',    N'Xô Viết Nghệ Tĩnh', N'Phường Bình Thạnh',   N'TP. Hồ Chí Minh'),
 (6,  N'Tân Mỹ Residence',    N'Nguyễn Văn Linh',   N'Phường Tân Mỹ',       N'TP. Hồ Chí Minh'),
 (7,  N'Cầu Giấy Central',    N'Xuân Thủy',         N'Phường Cầu Giấy',     N'Hà Nội'),
 (8,  N'Hoàn Kiếm Heritage',  N'Tràng Tiền',        N'Phường Hoàn Kiếm',    N'Hà Nội'),
 (9,  N'Tây Hồ Lakeview',     N'Lạc Long Quân',     N'Phường Tây Hồ',       N'Hà Nội'),
 (10, N'Hà Đông Park',        N'Quang Trung',       N'Phường Hà Đông',      N'Hà Nội'),
 (11, N'Long Biên Homes',     N'Nguyễn Văn Cừ',     N'Phường Long Biên',    N'Hà Nội'),
 (12, N'Từ Liêm Sky',         N'Hồ Tùng Mậu',       N'Phường Từ Liêm',      N'Hà Nội'),
 (13, N'Hải Châu Tower',      N'Bạch Đằng',         N'Phường Hải Châu',     N'Đà Nẵng'),
 (14, N'Sơn Trà Ocean',       N'Võ Nguyên Giáp',    N'Phường Sơn Trà',      N'Đà Nẵng'),
 (15, N'Ngũ Hành Sơn Bay',    N'Trường Sa',         N'Phường Ngũ Hành Sơn', N'Đà Nẵng'),
 (16, N'Ngô Quyền Plaza',     N'Lạch Tray',         N'Phường Ngô Quyền',    N'Hải Phòng'),
 (17, N'Lê Chân Star',        N'Tô Hiệu',           N'Phường Lê Chân',      N'Hải Phòng'),
 (18, N'Nha Trang Marina',    N'Trần Phú',          N'Phường Nha Trang',    N'Khánh Hòa'),
 (19, N'Ninh Kiều River',     N'Hai Bà Trưng',      N'Phường Ninh Kiều',    N'Cần Thơ'),
 (20, N'Phú Thuận Vista',     N'Đào Trí',           N'Phường Phú Thuận',    N'TP. Hồ Chí Minh')
) v(n, Ten, Duong, PhuongXa, TinhThanh)
WHERE NOT EXISTS (SELECT 1 FROM DuAn d WHERE d.KyHieuDuAn = CONCAT('DA-', FORMAT(v.n, '000')));

-- 2.000 căn hộ: mỗi dự án 10 tầng x 10 căn
INSERT INTO CanHo (MaDuAn, MaSoCan, Tang, DienTich, SoPhongNgu, SoPhongTam, GiaBan, GiaChoThue)
SELECT d.MaDuAn, c.MaSoCan, c.Tang, c.DienTich, 1 + s.n % 3, 1 + s.n % 2,
       CAST(c.DienTich AS BIGINT) * (40 + (d.MaDuAn * 7) % 50) * 1000000,
       CAST(c.DienTich AS BIGINT) * 180000
FROM DuAn d
CROSS JOIN @so s
CROSS APPLY (SELECT (s.n - 1) / 10 + 1 AS Tang,
                    CONCAT('A-', FORMAT((s.n - 1) / 10 + 1, '00'), FORMAT((s.n - 1) % 10 + 1, '00')) AS MaSoCan,
                    45 + (s.n * 7) % 80 AS DienTich) c
WHERE d.KyHieuDuAn LIKE 'DA-0%' AND s.n <= 100
  AND NOT EXISTS (SELECT 1 FROM CanHo x WHERE x.MaDuAn = d.MaDuAn AND x.MaSoCan = c.MaSoCan);

-- Mẫu hợp đồng
INSERT INTO MauHopDong (TenMau, LoaiHopDong, NoiDung)
SELECT v.Ten, v.Loai, v.NoiDung
FROM (VALUES
 (N'Mẫu hợp đồng mua bán căn hộ', N'Mua bán',
  N'HỢP ĐỒNG MUA BÁN CĂN HỘ' + CHAR(10) + N'Bên mua: {{TenKhachHang}}. Căn hộ: {{MaSoCan}} - {{TenDuAn}}.' + CHAR(10) +
  N'Giá trị hợp đồng: {{TongGiaTri}} VNĐ.'),
 (N'Mẫu hợp đồng cho thuê căn hộ', N'Cho thuê',
  N'HỢP ĐỒNG CHO THUÊ CĂN HỘ' + CHAR(10) + N'Bên thuê: {{TenKhachHang}}. Căn hộ: {{MaSoCan}} - {{TenDuAn}}.' + CHAR(10) +
  N'Thời hạn: {{NgayBatDau}} đến {{NgayKetThuc}}. Tổng giá trị: {{TongGiaTri}} VNĐ.')
) v(Ten, Loai, NoiDung)
WHERE NOT EXISTS (SELECT 1 FROM MauHopDong m WHERE m.TenMau = v.Ten);

-- ===== Dữ liệu giao dịch: tin đăng, KYC, hợp đồng, hóa đơn (chỉ nạp 1 lần) =====
IF NOT EXISTS (SELECT 1 FROM HopDong WHERE SoHopDong LIKE 'HD__-MAU-%')
BEGIN
    BEGIN TRAN;

    DECLARE @mg TABLE (n INT PRIMARY KEY, MaMoiGioi INT, MaTaiKhoan INT, TyLe DECIMAL(5,2));
    INSERT INTO @mg
    SELECT s.n, m.MaMoiGioi, m.MaTaiKhoan, m.TyLeHoaHongMacDinh
    FROM @so s
    JOIN TaiKhoan t ON t.Email = CONCAT('moigioi', FORMAT(s.n, '00'), '@bds.vn')
    JOIN MoiGioi m ON m.MaTaiKhoan = t.MaTaiKhoan;

    DECLARE @kh TABLE (n INT PRIMARY KEY, MaKhachHang INT, MaTaiKhoan INT);
    INSERT INTO @kh
    SELECT s.n, k.MaKhachHang, k.MaTaiKhoan
    FROM @so s
    JOIN TaiKhoan t ON t.Email = CONCAT('khach', FORMAT(s.n, '000'), '@bds.vn')
    JOIN KhachHang k ON k.MaTaiKhoan = t.MaTaiKhoan;

    -- KYC: 1-150 đã xác minh, 151-170 chờ duyệt, 171-180 bị từ chối, còn lại chưa nộp
    UPDATE k SET SoCccd = CONCAT('0790', FORMAT(x.n, '00000000')),
                 TrangThaiKyc = CASE WHEN x.n <= 150 THEN N'Đã xác minh' WHEN x.n <= 170 THEN N'Chờ duyệt' ELSE N'Từ chối' END
    FROM KhachHang k JOIN @kh x ON x.MaKhachHang = k.MaKhachHang
    WHERE x.n <= 180;

    INSERT INTO HoSoXacMinhDanhTinh (MaKhachHang, LoaiGiayTo, AnhMatTruoc, AnhMatSau, TrangThai, LyDoTuChoi, NguoiDuyet, NgayDuyet)
    SELECT x.MaKhachHang, N'CCCD',
           CONCAT(N'/uploads/kyc/', x.MaKhachHang, N'-truoc.jpg'), CONCAT(N'/uploads/kyc/', x.MaKhachHang, N'-sau.jpg'),
           k.TrangThaiKyc,
           IIF(x.n > 170, N'Ảnh giấy tờ bị mờ', NULL),
           IIF(x.n <= 150 OR x.n > 170, @admin, NULL),
           IIF(x.n <= 150 OR x.n > 170, SYSDATETIME(), NULL)
    FROM @kh x JOIN KhachHang k ON k.MaKhachHang = x.MaKhachHang
    WHERE x.n <= 180;

    -- 600 tin đăng trên 600 căn đầu tiên
    DECLARE @tin TABLE (rn INT PRIMARY KEY, MaCanHo INT, MaSoCan VARCHAR(30), Loai NVARCHAR(20), Gia BIGINT,
                        TrangThai NVARCHAR(30), NgayTao DATETIME2(0), MaTinDang INT);
    INSERT INTO @tin (rn, MaCanHo, MaSoCan, Loai, Gia, TrangThai, NgayTao)
    SELECT r.rn, r.MaCanHo, r.MaSoCan,
           IIF(r.rn % 4 = 0, N'Cho thuê', N'Bán'),
           IIF(r.rn % 4 = 0, r.GiaChoThue, r.GiaBan),
           CASE WHEN r.rn <= 100 THEN N'Đã giao dịch' WHEN r.rn <= 430 THEN N'Đã duyệt'
                WHEN r.rn <= 510 THEN N'Chờ duyệt'    WHEN r.rn <= 560 THEN N'Trả lại' ELSE N'Nháp' END,
           DATEADD(DAY, -IIF(r.rn <= 100, r.rn * 3 + 20, 30 + r.rn % 30), SYSDATETIME())
    FROM (SELECT TOP (600) ROW_NUMBER() OVER (ORDER BY c.MaCanHo) AS rn, c.MaCanHo, c.MaSoCan, c.GiaBan, c.GiaChoThue
          FROM CanHo c JOIN DuAn d ON d.MaDuAn = c.MaDuAn
          WHERE d.KyHieuDuAn LIKE 'DA-0%' ORDER BY c.MaCanHo) r;

    INSERT INTO TinDang (MaCanHo, MaMoiGioi, TieuDe, LoaiGiaoDich, GiaNiemYet, TyLeHoaHong, MoTa, TrangThai,
                         LyDoTraLai, NguoiDuyet, NgayDuyet, NgayTao)
    SELECT t.MaCanHo, m.MaMoiGioi,
           CONCAT(IIF(t.Loai = N'Bán', N'Bán', N'Cho thuê'), N' căn hộ ', t.MaSoCan, N' view đẹp, nội thất đầy đủ'),
           t.Loai, t.Gia, m.TyLe, N'Căn hộ thoáng, gần trường học và trung tâm thương mại.', t.TrangThai,
           IIF(t.TrangThai = N'Trả lại', N'Ảnh chưa rõ, vui lòng bổ sung', NULL),
           IIF(t.TrangThai IN (N'Đã duyệt', N'Đã giao dịch', N'Trả lại'), @admin, NULL),
           IIF(t.TrangThai IN (N'Đã duyệt', N'Đã giao dịch', N'Trả lại'), DATEADD(DAY, 1, t.NgayTao), NULL),
           t.NgayTao
    FROM @tin t JOIN @mg m ON m.n = 1 + t.rn % 20;

    UPDATE t SET MaTinDang = d.MaTinDang FROM @tin t JOIN TinDang d ON d.MaCanHo = t.MaCanHo;

    INSERT INTO HinhAnhTinDang (MaTinDang, DuongDanAnh, LaAnhDaiDien, ThuTuHienThi)
    SELECT t.MaTinDang, CONCAT(N'/uploads/tin/', t.MaTinDang, N'-', v.ThuTu, N'.jpg'), v.DaiDien, v.ThuTu
    FROM @tin t CROSS JOIN (VALUES (1, 1), (2, 0)) v(ThuTu, DaiDien);

    INSERT INTO HinhAnhCanHo (MaCanHo, DuongDanAnh)
    SELECT MaCanHo, CONCAT(N'/uploads/canho/', MaCanHo, N'.jpg') FROM @tin WHERE rn <= 100;

    -- Khách gửi yêu cầu trên tin đang hiển thị
    INSERT INTO YeuCauGiaoDich (MaTinDang, MaKhachHang, NoiDung, TrangThai)
    SELECT t.MaTinDang, k.MaKhachHang, N'Tôi muốn xem căn hộ cuối tuần này.', IIF(t.rn % 3 = 0, N'Đã liên hệ', N'Mới')
    FROM @tin t JOIN @kh k ON k.n = 1 + t.rn % 150
    WHERE t.rn BETWEEN 131 AND 230;

    -- 130 hợp đồng: thêm ở trạng thái Chờ ký, sau đó ký 100 cái đầu
    INSERT INTO HopDong (SoHopDong, MaTinDang, MaCanHo, MaKhachHang, MaMoiGioi, LoaiHopDong, TongGiaTri,
                         NgayBatDau, NgayKetThuc, TrangThai, NgayTao)
    SELECT CONCAT(IIF(t.Loai = N'Bán', 'HDMB', 'HDCT'), '-MAU-', FORMAT(t.rn, '0000')),
           t.MaTinDang, t.MaCanHo, k.MaKhachHang, d.MaMoiGioi,
           IIF(t.Loai = N'Bán', N'Mua bán', N'Cho thuê'),
           IIF(t.Loai = N'Bán', t.Gia, t.Gia * 12),
           IIF(t.Loai = N'Bán', NULL, n.BatDau),
           IIF(t.Loai = N'Bán', NULL, DATEADD(DAY, -1, DATEADD(MONTH, 12, n.BatDau))),
           N'Chờ ký', DATEADD(DAY, -5, n.BatDau)
    FROM @tin t
    JOIN TinDang d ON d.MaTinDang = t.MaTinDang
    JOIN @kh k ON k.n = 1 + (t.rn - 1) % 150
    CROSS APPLY (SELECT CAST(DATEADD(DAY, IIF(t.rn <= 100, -t.rn * 3, 7), GETDATE()) AS DATE) AS BatDau) n
    WHERE t.rn <= 130;

    INSERT INTO PhienBanHopDong (MaHopDong, SoPhienBan, NoiDungBanChup, NguoiTao, NgayTao)
    SELECT h.MaHopDong, 1, CONCAT(N'Nội dung hợp đồng ', h.SoHopDong), g.MaTaiKhoan, h.NgayTao
    FROM HopDong h JOIN MoiGioi g ON g.MaMoiGioi = h.MaMoiGioi
    WHERE h.SoHopDong LIKE 'HD__-MAU-%';

    UPDATE h SET TrangThai = N'Đã ký', NgayKy = DATEADD(DAY, -t.rn * 3, SYSDATETIME()), DuLieuChuKy = N'chu-ky-mau'
    FROM HopDong h JOIN @tin t ON t.MaTinDang = h.MaTinDang
    WHERE t.rn <= 100;

    UPDATE c SET TrangThai = CASE WHEN t.rn > 100 THEN N'Đang giao dịch' WHEN t.Loai = N'Bán' THEN N'Đã bán' ELSE N'Đã thuê' END
    FROM CanHo c JOIN @tin t ON t.MaCanHo = c.MaCanHo
    WHERE t.rn <= 130;

    -- Hoa hồng
    INSERT INTO HoaHongMoiGioi (MaHopDong, MaMoiGioi, TyLeHoaHong, SoTienHoaHong, TrangThai, NgayChiTra, NgayTao)
    SELECT h.MaHopDong, h.MaMoiGioi, d.TyLeHoaHong,
           CAST(ROUND(CAST(h.TongGiaTri AS DECIMAL(19,0)) * d.TyLeHoaHong / 100, 0) AS BIGINT),
           IIF(t.rn > 50, N'Đã chi trả', N'Chờ chi trả'),
           IIF(t.rn > 50, DATEADD(DAY, 30, h.NgayKy), NULL),
           h.NgayKy
    FROM HopDong h JOIN @tin t ON t.MaTinDang = h.MaTinDang JOIN TinDang d ON d.MaTinDang = h.MaTinDang
    WHERE t.rn <= 100;

    -- Hóa đơn: mua bán 2 đợt (30% + 70%), cho thuê 3 tháng đầu
    INSERT INTO HoaDon (SoHoaDon, MaHopDong, DotThanhToan, TienTruocThue, TienThue, TrangThai, NgayThanhToan, NgayTao)
    SELECT CONCAT('HD-MAU-', FORMAT(ROW_NUMBER() OVER (ORDER BY h.MaHopDong, p.Dot), '00000')),
           h.MaHopDong, p.Dot, p.Tien, p.Tien / 10,
           IIF(p.DaTra = 1, N'Đã thanh toán', N'Chưa thanh toán'),
           IIF(p.DaTra = 1, p.Ngay, NULL),
           h.NgayKy
    FROM HopDong h
    JOIN @tin t ON t.MaTinDang = h.MaTinDang
    CROSS APPLY (
        SELECT N'Đợt 1' AS Dot, h.TongGiaTri * 30 / 100 AS Tien, DATEADD(DAY, 3, h.NgayKy) AS Ngay, 1 AS DaTra WHERE t.Loai = N'Bán'
        UNION ALL
        SELECT N'Đợt 2', h.TongGiaTri - h.TongGiaTri * 30 / 100, DATEADD(DAY, 30, h.NgayKy), IIF(t.rn > 40, 1, 0) WHERE t.Loai = N'Bán'
        UNION ALL
        SELECT CONCAT(N'Tháng ', m.k), t.Gia, DATEADD(MONTH, m.k - 1, h.NgayKy),
               IIF(DATEADD(MONTH, m.k - 1, h.NgayKy) <= SYSDATETIME(), 1, 0)
        FROM (VALUES (1), (2), (3)) m(k) WHERE t.Loai = N'Cho thuê'
    ) p
    WHERE t.rn <= 100;

    -- Thông báo và nhật ký
    INSERT INTO ThongBao (MaTaiKhoan, TieuDe, NoiDung, DaDoc, NgayTao)
    SELECT m.MaTaiKhoan, IIF(d.TrangThai = N'Trả lại', N'Tin đăng bị trả lại', N'Tin đăng đã được duyệt'),
           d.TieuDe, IIF(t.rn % 2 = 0, 1, 0), d.NgayDuyet
    FROM @tin t JOIN TinDang d ON d.MaTinDang = t.MaTinDang JOIN MoiGioi m ON m.MaMoiGioi = d.MaMoiGioi
    WHERE d.NgayDuyet IS NOT NULL;

    INSERT INTO NhatKyHeThong (MaTaiKhoan, HanhDong, TenDoiTuong, MaDoiTuong, GiaTriMoi, NgayTao)
    SELECT @admin, IIF(d.TrangThai = N'Trả lại', 'TRA_LAI_TIN', 'DUYET_TIN'), 'TinDang', d.MaTinDang,
           (SELECT d.TrangThai AS TrangThai FOR JSON PATH, WITHOUT_ARRAY_WRAPPER), d.NgayDuyet
    FROM @tin t JOIN TinDang d ON d.MaTinDang = t.MaTinDang
    WHERE d.NgayDuyet IS NOT NULL;

    INSERT INTO NhatKyHeThong (MaTaiKhoan, HanhDong, TenDoiTuong, MaDoiTuong, GiaTriMoi, NgayTao)
    SELECT k.MaTaiKhoan, 'KY_HOP_DONG', 'HopDong', h.MaHopDong, N'{"TrangThai":"Đã ký"}', h.NgayKy
    FROM HopDong h JOIN KhachHang k ON k.MaKhachHang = h.MaKhachHang
    WHERE h.SoHopDong LIKE 'HD__-MAU-%' AND h.TrangThai = N'Đã ký';

    COMMIT;
END

-- Kiểm tra số bản ghi
SELECT t.name AS Bang, SUM(p.rows) AS SoBanGhi
FROM sys.tables t JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
GROUP BY t.name ORDER BY t.name;
