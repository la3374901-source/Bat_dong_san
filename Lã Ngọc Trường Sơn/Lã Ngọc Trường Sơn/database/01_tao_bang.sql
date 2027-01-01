-- CSDL quản lý bất động sản (SQL Server)
-- Chạy theo thứ tự: 01 -> 02 -> 03.
CREATE DATABASE QuanLyBatDongSan;
GO
USE QuanLyBatDongSan;
GO
SET QUOTED_IDENTIFIER ON;   -- bắt buộc cho chỉ mục có điều kiện và cột tự tính
GO

-- ===== TÀI KHOẢN & PHÂN QUYỀN =====

CREATE TABLE VaiTro (
    MaVaiTro     INT IDENTITY(1,1) PRIMARY KEY,
    KyHieuVaiTro VARCHAR(20) NOT NULL UNIQUE,
    TenVaiTro    NVARCHAR(50) NOT NULL,
    MoTa         NVARCHAR(255) NULL
);

CREATE TABLE TaiKhoan (
    MaTaiKhoan        INT IDENTITY(1,1) PRIMARY KEY,
    Email             VARCHAR(100) NOT NULL UNIQUE,
    MatKhauBam        VARCHAR(255) NOT NULL,
    HoTen             NVARCHAR(100) NOT NULL,
    SoDienThoai       VARCHAR(15) NOT NULL,
    MaVaiTro          INT NOT NULL,
    BatXacThuc2Lop    BIT NOT NULL DEFAULT 0,
    TrangThaiHoatDong BIT NOT NULL DEFAULT 1,
    NgayTao           DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    CHECK (Email LIKE '%_@_%._%'),
    FOREIGN KEY (MaVaiTro) REFERENCES VaiTro(MaVaiTro)
);

-- Phân quyền theo màn hình + hành động (bảng bổ sung)
CREATE TABLE Quyen (
    MaQuyen  INT IDENTITY(1,1) PRIMARY KEY,
    ManHinh  VARCHAR(50) NOT NULL,
    HanhDong VARCHAR(30) NOT NULL,
    MoTa     NVARCHAR(255) NULL,
    UNIQUE (ManHinh, HanhDong)
);

CREATE TABLE VaiTroQuyen (
    MaVaiTro INT NOT NULL,
    MaQuyen  INT NOT NULL,
    PRIMARY KEY (MaVaiTro, MaQuyen),
    FOREIGN KEY (MaVaiTro) REFERENCES VaiTro(MaVaiTro),
    FOREIGN KEY (MaQuyen) REFERENCES Quyen(MaQuyen)
);

-- Mã dùng một lần: đặt lại mật khẩu, 2 bước, OTP ký hợp đồng. Chỉ lưu bản băm (bảng bổ sung)
CREATE TABLE MaXacThuc (
    MaXT        INT IDENTITY(1,1) PRIMARY KEY,
    MaTaiKhoan  INT NOT NULL,
    MucDich     VARCHAR(20) NOT NULL,
    MaThamChieu INT NULL,              -- MaHopDong khi MucDich = KY_HOP_DONG
    MaBam       VARCHAR(128) NOT NULL,
    HetHan      DATETIME2(0) NOT NULL,
    SoLanSai    INT NOT NULL DEFAULT 0,
    DaDung      BIT NOT NULL DEFAULT 0,
    NgayTao     DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    CHECK (MucDich IN ('DAT_LAI_MK', 'XAC_THUC_2_BUOC', 'KY_HOP_DONG')),
    FOREIGN KEY (MaTaiKhoan) REFERENCES TaiKhoan(MaTaiKhoan)
);

-- ===== DỰ ÁN & CĂN HỘ =====

CREATE TABLE DuAn (
    MaDuAn     INT IDENTITY(1,1) PRIMARY KEY,
    KyHieuDuAn VARCHAR(30) NOT NULL UNIQUE,
    TenDuAn    NVARCHAR(200) NOT NULL,
    DiaChi     NVARCHAR(255) NOT NULL,
    PhuongXa   NVARCHAR(100) NOT NULL,   -- địa giới 2 cấp từ 01/07/2025
    QuanHuyen  NVARCHAR(100) NULL,       -- không còn bắt buộc
    TinhThanh  NVARCHAR(100) NOT NULL,
    ChuDauTu   NVARCHAR(150) NOT NULL,
    TongSoCan  INT NOT NULL DEFAULT 0,
    TrangThai  NVARCHAR(30) NOT NULL DEFAULT N'Sắp mở bán',
    DaXoaMem   BIT NOT NULL DEFAULT 0,
    NgayTao    DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    CHECK (TongSoCan >= 0),
    CHECK (TrangThai IN (N'Đang mở bán', N'Sắp mở bán', N'Hoàn thành'))
);

CREATE TABLE CanHo (
    MaCanHo    INT IDENTITY(1,1) PRIMARY KEY,
    MaDuAn     INT NOT NULL,
    MaSoCan    VARCHAR(30) NOT NULL,
    Tang       INT NOT NULL,
    DienTich   DECIMAL(10,2) NOT NULL,
    SoPhongNgu INT NOT NULL DEFAULT 1,
    SoPhongTam INT NOT NULL DEFAULT 1,
    GiaBan     BIGINT NULL,              -- rỗng = căn chỉ cho thuê
    GiaChoThue BIGINT NULL,              -- giá thuê theo tháng
    TrangThai  NVARCHAR(30) NOT NULL DEFAULT N'Còn trống',
    DaXoaMem   BIT NOT NULL DEFAULT 0,
    NgayTao    DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    UNIQUE (MaDuAn, MaSoCan),
    CHECK (Tang >= 1),
    CHECK (DienTich > 0),
    CHECK (SoPhongNgu >= 0),
    CHECK (SoPhongTam >= 0),
    CHECK (GiaBan > 0),
    CHECK (GiaChoThue > 0),
    CHECK (GiaBan IS NOT NULL OR GiaChoThue IS NOT NULL),
    CHECK (TrangThai IN (N'Còn trống', N'Đang giao dịch', N'Đã bán', N'Đã thuê')),
    FOREIGN KEY (MaDuAn) REFERENCES DuAn(MaDuAn)
);

-- Ảnh căn hộ (bảng bổ sung, theo Master Plan 4.2)
CREATE TABLE HinhAnhCanHo (
    MaAnh        INT IDENTITY(1,1) PRIMARY KEY,
    MaCanHo      INT NOT NULL,
    DuongDanAnh  NVARCHAR(500) NOT NULL,
    ThuTuHienThi INT NOT NULL DEFAULT 1,
    NgayTao      DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    FOREIGN KEY (MaCanHo) REFERENCES CanHo(MaCanHo)
);

-- ===== MÔI GIỚI & KHÁCH HÀNG =====

CREATE TABLE MoiGioi (
    MaMoiGioi          INT IDENTITY(1,1) PRIMARY KEY,
    MaTaiKhoan         INT NOT NULL UNIQUE,
    SoChungChi         VARCHAR(50) NOT NULL UNIQUE,
    TyLeHoaHongMacDinh DECIMAL(5,2) NOT NULL DEFAULT 2,
    TrangThaiHoatDong  BIT NOT NULL DEFAULT 1,
    CHECK (TyLeHoaHongMacDinh BETWEEN 0 AND 100),
    FOREIGN KEY (MaTaiKhoan) REFERENCES TaiKhoan(MaTaiKhoan)
);

CREATE TABLE KhachHang (
    MaKhachHang  INT IDENTITY(1,1) PRIMARY KEY,
    MaTaiKhoan   INT NOT NULL UNIQUE,
    SoCccd       VARCHAR(20) NULL,
    NgaySinh     DATE NULL,
    DiaChi       NVARCHAR(255) NULL,
    TrangThaiKyc NVARCHAR(30) NOT NULL DEFAULT N'Chưa nộp',
    CHECK (TrangThaiKyc IN (N'Chưa nộp', N'Chờ duyệt', N'Đã xác minh', N'Từ chối')),
    FOREIGN KEY (MaTaiKhoan) REFERENCES TaiKhoan(MaTaiKhoan)
);
-- CCCD không trùng, nhưng cho phép nhiều người chưa nhập
CREATE UNIQUE INDEX UX_KhachHang_SoCccd ON KhachHang (SoCccd) WHERE SoCccd IS NOT NULL;

-- ===== TIN ĐĂNG =====

CREATE TABLE TinDang (
    MaTinDang    INT IDENTITY(1,1) PRIMARY KEY,
    MaCanHo      INT NOT NULL,
    MaMoiGioi    INT NOT NULL,
    TieuDe       NVARCHAR(255) NOT NULL,
    LoaiGiaoDich NVARCHAR(20) NOT NULL,
    GiaNiemYet   BIGINT NOT NULL,
    TyLeHoaHong  DECIMAL(5,2) NOT NULL,
    MoTa         NVARCHAR(MAX) NULL,
    TrangThai    NVARCHAR(30) NOT NULL DEFAULT N'Chờ duyệt',
    LyDoTraLai   NVARCHAR(500) NULL,
    NguoiDuyet   INT NULL,
    NgayDuyet    DATETIME2(0) NULL,
    DaXoaMem     BIT NOT NULL DEFAULT 0,
    NgayTao      DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    UNIQUE (MaTinDang, MaCanHo),         -- để HopDong tham chiếu đúng cặp (tin, căn)
    CHECK (LoaiGiaoDich IN (N'Bán', N'Cho thuê')),
    CHECK (GiaNiemYet > 0),
    CHECK (TyLeHoaHong BETWEEN 0 AND 100),
    CHECK (TrangThai IN (N'Nháp', N'Chờ duyệt', N'Đã duyệt', N'Trả lại', N'Đã giao dịch')),
    CHECK (TrangThai <> N'Trả lại' OR LyDoTraLai IS NOT NULL),
    FOREIGN KEY (MaCanHo) REFERENCES CanHo(MaCanHo),
    FOREIGN KEY (MaMoiGioi) REFERENCES MoiGioi(MaMoiGioi),
    FOREIGN KEY (NguoiDuyet) REFERENCES TaiKhoan(MaTaiKhoan)
);
-- Mỗi căn chỉ có 1 tin đang hiệu lực
CREATE UNIQUE INDEX UX_TinDang_CanHo_HieuLuc ON TinDang (MaCanHo)
    WHERE TrangThai IN (N'Chờ duyệt', N'Đã duyệt') AND DaXoaMem = 0;

CREATE TABLE HinhAnhTinDang (
    MaAnh        INT IDENTITY(1,1) PRIMARY KEY,
    MaTinDang    INT NOT NULL,
    DuongDanAnh  NVARCHAR(500) NOT NULL,
    LaAnhDaiDien BIT NOT NULL DEFAULT 0,
    ThuTuHienThi INT NOT NULL DEFAULT 1,
    NgayTao      DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    FOREIGN KEY (MaTinDang) REFERENCES TinDang(MaTinDang)
);
CREATE UNIQUE INDEX UX_HinhAnhTinDang_DaiDien ON HinhAnhTinDang (MaTinDang) WHERE LaAnhDaiDien = 1;

-- Khách gửi yêu cầu mua/thuê tới môi giới (bảng bổ sung, theo Master Plan 6.2)
CREATE TABLE YeuCauGiaoDich (
    MaYeuCau    INT IDENTITY(1,1) PRIMARY KEY,
    MaTinDang   INT NOT NULL,
    MaKhachHang INT NOT NULL,
    NoiDung     NVARCHAR(1000) NULL,
    TrangThai   NVARCHAR(30) NOT NULL DEFAULT N'Mới',
    NgayTao     DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    CHECK (TrangThai IN (N'Mới', N'Đã liên hệ', N'Đã đóng')),
    FOREIGN KEY (MaTinDang) REFERENCES TinDang(MaTinDang),
    FOREIGN KEY (MaKhachHang) REFERENCES KhachHang(MaKhachHang)
);
CREATE UNIQUE INDEX UX_YeuCau_DangMo ON YeuCauGiaoDich (MaTinDang, MaKhachHang) WHERE TrangThai <> N'Đã đóng';

-- ===== KYC =====

CREATE TABLE HoSoXacMinhDanhTinh (
    MaHoSoKyc   INT IDENTITY(1,1) PRIMARY KEY,
    MaKhachHang INT NOT NULL,
    LoaiGiayTo  NVARCHAR(50) NOT NULL,
    AnhMatTruoc NVARCHAR(500) NOT NULL,
    AnhMatSau   NVARCHAR(500) NOT NULL,
    AnhChanDung NVARCHAR(500) NULL,
    TrangThai   NVARCHAR(30) NOT NULL DEFAULT N'Chờ duyệt',
    LyDoTuChoi  NVARCHAR(500) NULL,
    NguoiDuyet  INT NULL,
    NgayDuyet   DATETIME2(0) NULL,
    NgayNop     DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    CHECK (TrangThai IN (N'Chờ duyệt', N'Đã xác minh', N'Từ chối')),
    CHECK (TrangThai <> N'Từ chối' OR LyDoTuChoi IS NOT NULL),
    FOREIGN KEY (MaKhachHang) REFERENCES KhachHang(MaKhachHang),
    FOREIGN KEY (NguoiDuyet) REFERENCES TaiKhoan(MaTaiKhoan)
);
CREATE UNIQUE INDEX UX_HoSoKyc_ChoDuyet ON HoSoXacMinhDanhTinh (MaKhachHang) WHERE TrangThai = N'Chờ duyệt';

-- ===== HỢP ĐỒNG =====

-- Mẫu hợp đồng (bảng bổ sung, theo Master Plan 8.1)
CREATE TABLE MauHopDong (
    MaMau       INT IDENTITY(1,1) PRIMARY KEY,
    TenMau      NVARCHAR(200) NOT NULL,
    LoaiHopDong NVARCHAR(20) NOT NULL,
    NoiDung     NVARCHAR(MAX) NOT NULL,
    DangDung    BIT NOT NULL DEFAULT 1,
    NgayTao     DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    CHECK (LoaiHopDong IN (N'Mua bán', N'Cho thuê'))
);

CREATE TABLE HopDong (
    MaHopDong       INT IDENTITY(1,1) PRIMARY KEY,
    SoHopDong       VARCHAR(30) NOT NULL UNIQUE,
    MaTinDang       INT NOT NULL,
    MaCanHo         INT NOT NULL,
    MaKhachHang     INT NOT NULL,
    MaMoiGioi       INT NOT NULL,
    LoaiHopDong     NVARCHAR(20) NOT NULL,
    TongGiaTri      BIGINT NOT NULL,
    NgayBatDau      DATE NULL,
    NgayKetThuc     DATE NULL,
    PhienBanHienTai INT NOT NULL DEFAULT 1,
    TrangThai       NVARCHAR(30) NOT NULL DEFAULT N'Nháp',
    NgayKy          DATETIME2(0) NULL,
    DuLieuChuKy     NVARCHAR(MAX) NULL,
    DuongDanPdf     NVARCHAR(500) NULL,
    LyDoHuy         NVARCHAR(500) NULL,
    DaXoaMem        BIT NOT NULL DEFAULT 0,
    NgayTao         DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    CHECK (LoaiHopDong IN (N'Mua bán', N'Cho thuê')),
    CHECK (TongGiaTri > 0),
    CHECK (TrangThai IN (N'Nháp', N'Chờ ký', N'Đã ký', N'Đã hủy', N'Đã thanh lý')),
    CHECK (NgayKetThuc IS NULL OR NgayBatDau IS NULL OR NgayKetThuc >= NgayBatDau),
    CHECK (LoaiHopDong <> N'Cho thuê' OR (NgayBatDau IS NOT NULL AND NgayKetThuc IS NOT NULL)),
    CHECK (LoaiHopDong <> N'Mua bán' OR NgayKetThuc IS NULL),
    CHECK (TrangThai NOT IN (N'Đã ký', N'Đã thanh lý') OR (NgayKy IS NOT NULL AND DuLieuChuKy IS NOT NULL)),
    CHECK (TrangThai <> N'Đã thanh lý' OR LoaiHopDong = N'Cho thuê'),
    CHECK (TrangThai <> N'Đã hủy' OR LyDoHuy IS NOT NULL),
    FOREIGN KEY (MaTinDang, MaCanHo) REFERENCES TinDang(MaTinDang, MaCanHo),
    FOREIGN KEY (MaCanHo) REFERENCES CanHo(MaCanHo),
    FOREIGN KEY (MaKhachHang) REFERENCES KhachHang(MaKhachHang),
    FOREIGN KEY (MaMoiGioi) REFERENCES MoiGioi(MaMoiGioi)
);
-- Mỗi căn tối đa 1 hợp đồng đang giữ chỗ (tính cả bản Nháp)
CREATE UNIQUE INDEX UX_HopDong_CanHo_HieuLuc ON HopDong (MaCanHo)
    WHERE TrangThai IN (N'Nháp', N'Chờ ký', N'Đã ký') AND DaXoaMem = 0;

CREATE TABLE PhienBanHopDong (
    MaPhienBan     INT IDENTITY(1,1) PRIMARY KEY,
    MaHopDong      INT NOT NULL,
    SoPhienBan     INT NOT NULL,
    NoiDungBanChup NVARCHAR(MAX) NOT NULL,
    DuongDanPdf    NVARCHAR(500) NULL,
    NguoiTao       INT NOT NULL,
    NgayTao        DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    UNIQUE (MaHopDong, SoPhienBan),
    CHECK (SoPhienBan >= 1),
    FOREIGN KEY (MaHopDong) REFERENCES HopDong(MaHopDong),
    FOREIGN KEY (NguoiTao) REFERENCES TaiKhoan(MaTaiKhoan)
);

-- ===== HÓA ĐƠN & HOA HỒNG =====

CREATE TABLE HoaDon (
    MaHoaDon      INT IDENTITY(1,1) PRIMARY KEY,
    SoHoaDon      VARCHAR(30) NOT NULL UNIQUE,
    MaHopDong     INT NOT NULL,
    DotThanhToan  NVARCHAR(50) NOT NULL DEFAULT N'Đợt 1',
    TienTruocThue BIGINT NOT NULL,
    TienThue      BIGINT NOT NULL DEFAULT 0,
    TongTien      AS (TienTruocThue + TienThue) PERSISTED,   -- tự tính
    TrangThai     NVARCHAR(30) NOT NULL DEFAULT N'Chưa thanh toán',
    NgayThanhToan DATETIME2(0) NULL,
    LyDoHuy       NVARCHAR(500) NULL,
    DaXoaMem      BIT NOT NULL DEFAULT 0,
    NgayTao       DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    CHECK (TienTruocThue >= 0),
    CHECK (TienThue >= 0),
    CHECK (TienTruocThue + TienThue > 0),
    CHECK (TrangThai IN (N'Chưa thanh toán', N'Đã thanh toán', N'Đã hủy')),
    CHECK (TrangThai <> N'Đã thanh toán' OR NgayThanhToan IS NOT NULL),
    CHECK (TrangThai <> N'Đã hủy' OR LyDoHuy IS NOT NULL),
    FOREIGN KEY (MaHopDong) REFERENCES HopDong(MaHopDong)
);
CREATE UNIQUE INDEX UX_HoaDon_Dot ON HoaDon (MaHopDong, DotThanhToan)
    WHERE TrangThai <> N'Đã hủy' AND DaXoaMem = 0;

CREATE TABLE HoaHongMoiGioi (
    MaHoaHong     INT IDENTITY(1,1) PRIMARY KEY,
    MaHopDong     INT NOT NULL UNIQUE,
    MaMoiGioi     INT NOT NULL,
    TyLeHoaHong   DECIMAL(5,2) NOT NULL,
    SoTienHoaHong BIGINT NOT NULL,
    TrangThai     NVARCHAR(30) NOT NULL DEFAULT N'Chờ chi trả',
    NgayChiTra    DATETIME2(0) NULL,
    NgayTao       DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    CHECK (TyLeHoaHong BETWEEN 0 AND 100),
    CHECK (SoTienHoaHong >= 0),
    CHECK (TrangThai IN (N'Chờ chi trả', N'Đã chi trả', N'Đã hủy')),
    FOREIGN KEY (MaHopDong) REFERENCES HopDong(MaHopDong),
    FOREIGN KEY (MaMoiGioi) REFERENCES MoiGioi(MaMoiGioi)
);

-- ===== NHẬT KÝ & THÔNG BÁO =====

CREATE TABLE NhatKyHeThong (
    MaNhatKy    INT IDENTITY(1,1) PRIMARY KEY,
    MaTaiKhoan  INT NULL,
    HanhDong    VARCHAR(50) NOT NULL,
    TenDoiTuong VARCHAR(50) NOT NULL,
    MaDoiTuong  INT NOT NULL,
    GiaTriCu    NVARCHAR(MAX) NULL,
    GiaTriMoi   NVARCHAR(MAX) NULL,
    NgayTao     DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    CHECK (ISJSON(GiaTriCu) = 1),
    CHECK (ISJSON(GiaTriMoi) = 1),
    FOREIGN KEY (MaTaiKhoan) REFERENCES TaiKhoan(MaTaiKhoan)
);

CREATE TABLE ThongBao (
    MaThongBao INT IDENTITY(1,1) PRIMARY KEY,
    MaTaiKhoan INT NOT NULL,
    TieuDe     NVARCHAR(200) NOT NULL,
    NoiDung    NVARCHAR(1000) NOT NULL,
    KenhGui    VARCHAR(20) NOT NULL DEFAULT 'IN_APP',
    DaDoc      BIT NOT NULL DEFAULT 0,
    NgayTao    DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    CHECK (KenhGui IN ('IN_APP', 'EMAIL')),
    FOREIGN KEY (MaTaiKhoan) REFERENCES TaiKhoan(MaTaiKhoan)
);

-- Số hợp đồng / hóa đơn tăng dần, không trùng khi nhiều người lập cùng lúc
CREATE SEQUENCE seq_HopDong AS INT START WITH 1;
CREATE SEQUENCE seq_HoaDon  AS INT START WITH 1;

-- ===== CHỈ MỤC TÌM KIẾM =====
CREATE INDEX IX_DuAn_ViTri        ON DuAn (TinhThanh, PhuongXa);
CREATE INDEX IX_CanHo_Loc         ON CanHo (TrangThai, GiaBan) INCLUDE (MaDuAn, DienTich, GiaChoThue, SoPhongNgu);
CREATE INDEX IX_HinhAnhCanHo      ON HinhAnhCanHo (MaCanHo);
CREATE INDEX IX_TinDang_TrangThai ON TinDang (TrangThai, NgayTao DESC) INCLUDE (MaCanHo, LoaiGiaoDich, GiaNiemYet);
CREATE INDEX IX_TinDang_MoiGioi   ON TinDang (MaMoiGioi, TrangThai);
CREATE INDEX IX_HinhAnhTinDang    ON HinhAnhTinDang (MaTinDang);
CREATE INDEX IX_HoSoKyc_Khach     ON HoSoXacMinhDanhTinh (MaKhachHang, NgayNop DESC);
CREATE INDEX IX_HopDong_Khach     ON HopDong (MaKhachHang);
CREATE INDEX IX_HopDong_MoiGioi   ON HopDong (MaMoiGioi);
CREATE INDEX IX_HopDong_NgayKy    ON HopDong (NgayKy) INCLUDE (TongGiaTri, TrangThai);
CREATE INDEX IX_HoaDon_HopDong    ON HoaDon (MaHopDong);
CREATE INDEX IX_HoaDon_ThanhToan  ON HoaDon (NgayThanhToan) INCLUDE (TienTruocThue, TrangThai);
CREATE INDEX IX_HoaHong_MoiGioi   ON HoaHongMoiGioi (MaMoiGioi, TrangThai);
CREATE INDEX IX_ThongBao_Nguoi    ON ThongBao (MaTaiKhoan, DaDoc, NgayTao DESC);
CREATE INDEX IX_NhatKy_DoiTuong   ON NhatKyHeThong (TenDoiTuong, MaDoiTuong, NgayTao DESC);
CREATE INDEX IX_MaXacThuc         ON MaXacThuc (MaTaiKhoan, MucDich, DaDung);
GO

-- ===== TRIGGER: không xóa cứng =====
CREATE TRIGGER TR_DuAn_ChanXoaCung ON DuAn INSTEAD OF DELETE AS
    IF EXISTS (SELECT 1 FROM deleted) THROW 50409, N'Không được xóa cứng dự án, hãy dùng xóa mềm.', 1;
GO
CREATE TRIGGER TR_CanHo_ChanXoaCung ON CanHo INSTEAD OF DELETE AS
    IF EXISTS (SELECT 1 FROM deleted) THROW 50409, N'Không được xóa cứng căn hộ, hãy dùng xóa mềm.', 1;
GO
CREATE TRIGGER TR_TinDang_ChanXoaCung ON TinDang INSTEAD OF DELETE AS
    IF EXISTS (SELECT 1 FROM deleted) THROW 50409, N'Không được xóa cứng tin đăng, hãy dùng xóa mềm.', 1;
GO
CREATE TRIGGER TR_HopDong_ChanXoaCung ON HopDong INSTEAD OF DELETE AS
    IF EXISTS (SELECT 1 FROM deleted) THROW 50409, N'Không được xóa cứng hợp đồng.', 1;
GO
CREATE TRIGGER TR_HoaDon_ChanXoaCung ON HoaDon INSTEAD OF DELETE AS
    IF EXISTS (SELECT 1 FROM deleted) THROW 50409, N'Không được xóa cứng hóa đơn.', 1;
GO

-- ===== TRIGGER: dữ liệu đã chốt không được sửa =====

-- Hợp đồng đã ký: chỉ được gắn PDF 1 lần hoặc thanh lý. Đã hủy / thanh lý: khóa hẳn.
CREATE TRIGGER TR_HopDong_BatBien ON HopDong AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM deleted d JOIN inserted i ON i.MaHopDong = d.MaHopDong
        WHERE d.TrangThai = N'Đã hủy'
           OR (d.TrangThai IN (N'Đã ký', N'Đã thanh lý') AND (
                 EXISTS (SELECT d.SoHopDong, d.MaTinDang, d.MaCanHo, d.MaKhachHang, d.MaMoiGioi, d.LoaiHopDong, d.TongGiaTri,
                                d.NgayBatDau, d.NgayKetThuc, d.PhienBanHienTai, d.NgayKy, d.DuLieuChuKy, d.DaXoaMem
                         EXCEPT
                         SELECT i.SoHopDong, i.MaTinDang, i.MaCanHo, i.MaKhachHang, i.MaMoiGioi, i.LoaiHopDong, i.TongGiaTri,
                                i.NgayBatDau, i.NgayKetThuc, i.PhienBanHienTai, i.NgayKy, i.DuLieuChuKy, i.DaXoaMem)
              OR (d.DuongDanPdf IS NOT NULL AND ISNULL(i.DuongDanPdf, N'') <> d.DuongDanPdf)
              OR (i.TrangThai <> d.TrangThai AND NOT (d.TrangThai = N'Đã ký' AND i.TrangThai = N'Đã thanh lý'))
           ))
    )
        THROW 50409, N'Hợp đồng đã ký hoặc đã hủy không được chỉnh sửa.', 1;
END
GO
CREATE TRIGGER TR_PhienBanHopDong_BatBien ON PhienBanHopDong AFTER INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM deleted) AND NOT EXISTS (SELECT 1 FROM inserted)
        THROW 50409, N'Không được xóa phiên bản hợp đồng.', 1;

    IF EXISTS (SELECT 1 FROM deleted d JOIN inserted i ON i.MaPhienBan = d.MaPhienBan
               WHERE i.MaHopDong <> d.MaHopDong OR i.SoPhienBan <> d.SoPhienBan
                  OR i.NoiDungBanChup <> d.NoiDungBanChup OR i.NguoiTao <> d.NguoiTao
                  OR (d.DuongDanPdf IS NOT NULL AND ISNULL(i.DuongDanPdf, N'') <> d.DuongDanPdf))
        THROW 50409, N'Phiên bản hợp đồng đã lưu không được sửa.', 1;

    IF NOT EXISTS (SELECT 1 FROM deleted)
       AND EXISTS (SELECT 1 FROM inserted i JOIN HopDong h ON h.MaHopDong = i.MaHopDong
                   WHERE h.TrangThai NOT IN (N'Nháp', N'Chờ ký'))
        THROW 50409, N'Chỉ thêm phiên bản khi hợp đồng chưa ký.', 1;
END
GO
CREATE TRIGGER TR_HoaDon_KhongSuaSauChot ON HoaDon AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM deleted WHERE TrangThai IN (N'Đã thanh toán', N'Đã hủy'))
        THROW 50409, N'Hóa đơn đã thanh toán hoặc đã hủy không được sửa.', 1;
END
GO
CREATE TRIGGER TR_NhatKy_ChiGhiThem ON NhatKyHeThong INSTEAD OF UPDATE, DELETE AS
    IF EXISTS (SELECT 1 FROM deleted) THROW 50409, N'Nhật ký hệ thống chỉ được ghi thêm.', 1;
GO
