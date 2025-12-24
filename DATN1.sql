cREATE TABLE dbo.DM_TrangThaiQR
(
    Ma NVARCHAR(50) NOT NULL PRIMARY KEY,      -- ACTIVE, REVOKED, ...
    MoTa NVARCHAR(200) NOT NULL
);


CREATE TABLE dbo.DM_LoaiSuKien
(
    Ma NVARCHAR(50) NOT NULL PRIMARY KEY,      -- SX, DONG_GOI, VAN_CHUYEN, KHO, PHAN_PHOI, BAN_LE, TRA_HANG, KHAC
    MoTa NVARCHAR(200) NOT NULL
);


CREATE TABLE dbo.VaiTro
(
    Id TINYINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Ma NVARCHAR(50) NOT NULL UNIQUE,
    Ten NVARCHAR(150) NOT NULL,
    MoTa NVARCHAR(250) NULL
);
GO

INSERT INTO dbo.VaiTro (Ma, Ten, MoTa)
VALUES
    ('DOANH_NGHIEP',    N'Tài khoản doanh nghiệp', N'Người dùng thuộc doanh nghiệp, quản lý sản phẩm, lô hàng...'),
    ('ADMIN',           N'Quản trị hệ thống',      N'Tài khoản quản trị cao nhất, quản lý toàn bộ hệ thống'),
    ('NGUOI_TIEU_DUNG', N'Người tiêu dùng',       N'Người dùng cuối, quét mã QR và báo cáo nghi vấn');
GO
/* ---------------------------
   2) Doanh nghiep / Nguoi dung / RBAC
   --------------------------- */

CREATE TABLE dbo.DoanhNghiep
(
    Id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    Ten NVARCHAR(200) NOT NULL,
    MaSoThue NVARCHAR(50) NULL,
    Email NVARCHAR(200) NULL,
    DienThoai NVARCHAR(50) NULL,
    DiaChi NVARCHAR(300) NULL,
    TrangThai NVARCHAR(30) NOT NULL,           -- ACTIVE/PENDING/SUSPENDED (BE quy uoc)
    CreatedAt DATETIME2(0) NOT NULL,
    UpdatedAt DATETIME2(0) NOT NULL,
    XoaMem BIT NOT NULL DEFAULT 0
);
CREATE UNIQUE INDEX IX_DoanhNghiep_Ten ON dbo.DoanhNghiep(Ten);

CREATE TABLE dbo.NguoiDung
(
    Id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    DoanhNghiepId UNIQUEIDENTIFIER NULL,
    HoTen NVARCHAR(150) NOT NULL,
    Email NVARCHAR(200) NOT NULL,
    MatKhauHash VARBINARY(256) NULL,
    DienThoai NVARCHAR(50) NULL,
    KichHoat BIT NOT NULL,
    CreatedAt DATETIME2(0) NOT NULL,
    UpdatedAt DATETIME2(0) NOT NULL,
    XoaMem BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_NguoiDung_DoanhNghiep FOREIGN KEY (DoanhNghiepId) REFERENCES dbo.DoanhNghiep(Id)
);
CREATE UNIQUE INDEX IX_NguoiDung_Email ON dbo.NguoiDung(Email);
CREATE TABLE dbo.DiaDiem
(
    Id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    Ten NVARCHAR(200) NOT NULL,
    Tinh NVARCHAR(100) NULL,
    Huyen NVARCHAR(100) NULL,
    Xa NVARCHAR(100) NULL,
    DiaChi NVARCHAR(300) NULL,
    ViDo DECIMAL(9,6) NULL,
    KinhDo DECIMAL(9,6) NULL,
    CreatedAt DATETIME2(0) NOT NULL,
    UpdatedAt DATETIME2(0) NOT NULL,
    XoaMem BIT NOT NULL DEFAULT 0
);


CREATE TABLE dbo.CuaHang
(
    Id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    DoanhNghiepId UNIQUEIDENTIFIER NOT NULL,
    Ten NVARCHAR(200) NOT NULL,
    DiaDiemId UNIQUEIDENTIFIER NULL,
    LienHe NVARCHAR(200) NULL,
    CreatedAt DATETIME2(0) NOT NULL,
    UpdatedAt DATETIME2(0) NOT NULL,
    XoaMem BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_CuaHang_DoanhNghiep FOREIGN KEY (DoanhNghiepId) REFERENCES dbo.DoanhNghiep(Id),
    CONSTRAINT FK_CuaHang_DiaDiem FOREIGN KEY (DiaDiemId) REFERENCES dbo.DiaDiem(Id)
);

/* ---------------------------
   4) San pham / Lo hang
   --------------------------- */

CREATE TABLE dbo.SanPham
(
    Id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    DoanhNghiepId UNIQUEIDENTIFIER NOT NULL,
    Ten NVARCHAR(200) NOT NULL,
    MaSanPham NVARCHAR(100) NULL,
    MoTa NVARCHAR(MAX) NULL,
    HinhAnhUrl NVARCHAR(500) NULL,
    TieuChuanApDung NVARCHAR(300) NULL,
    TrangThai NVARCHAR(30) NOT NULL,           -- PENDING/APPROVED/REJECTED
    CreatedAt DATETIME2(0) NOT NULL,
    UpdatedAt DATETIME2(0) NOT NULL,
    XoaMem BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_SanPham_DoanhNghiep FOREIGN KEY (DoanhNghiepId) REFERENCES dbo.DoanhNghiep(Id)
);
CREATE UNIQUE INDEX IX_SanPham_Ten_Per_DN ON dbo.SanPham(DoanhNghiepId, Ten);


CREATE TABLE dbo.LoHang
(
    Id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    SanPhamId UNIQUEIDENTIFIER NOT NULL,
    MaLo NVARCHAR(100) NOT NULL,
    NgaySanXuat DATE NOT NULL,
    HanSuDung DATE NULL,
    SoLuong INT NULL,
    TieuChuanApDung NVARCHAR(300) NULL,
    KetQuaKiemNghiem NVARCHAR(MAX) NULL,       -- luu JSON/text
    TrangThai NVARCHAR(30) NOT NULL,           -- ACTIVE/LOCKED/ARCHIVED
    CreatedAt DATETIME2(0) NOT NULL,
    UpdatedAt DATETIME2(0) NOT NULL,
    XoaMem BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_LoHang_SanPham FOREIGN KEY (SanPhamId) REFERENCES dbo.SanPham(Id),
    CONSTRAINT CK_LoHang_Dates CHECK (HanSuDung IS NULL OR NgaySanXuat <= HanSuDung)
);
CREATE UNIQUE INDEX IX_LoHang_MaLo_Per_SanPham ON dbo.LoHang(SanPhamId, MaLo);

/* ---------------------------
   5) Ma QR (gan voi Lo hang)
   --------------------------- */

CREATE TABLE dbo.MaQR_LoHang
(
    Id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    LoHangId UNIQUEIDENTIFIER NOT NULL,
    MaQR NVARCHAR(200) NOT NULL,               -- noi dung ma (URL/token/...)
    TrangThai NVARCHAR(50) NOT NULL,           -- FK -> DM_TrangThaiQR.Ma
    GhiChu NVARCHAR(300) NULL,
    CreatedAt DATETIME2(0) NOT NULL,
    UpdatedAt DATETIME2(0) NOT NULL,
    XoaMem BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_MaQR_LoHang FOREIGN KEY (LoHangId) REFERENCES dbo.LoHang(Id),
    CONSTRAINT FK_MaQR_TrangThai FOREIGN KEY (TrangThai) REFERENCES dbo.DM_TrangThaiQR(Ma)
);
-- Unique tren MaQR (bo loc XoaMem o BE)
CREATE UNIQUE INDEX UX_MaQR_Unique ON dbo.MaQR_LoHang(MaQR);

/* ---------------------------
   6) Su kien chuoi cung ung
   --------------------------- */

CREATE TABLE dbo.SuKienChuoiCungUng
(
    Id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    LoHangId UNIQUEIDENTIFIER NOT NULL,
    LoaiSuKien NVARCHAR(50) NOT NULL,          -- FK -> DM_LoaiSuKien.Ma
    ThoiGian DATETIME2(0) NOT NULL,
    DonViThucHien NVARCHAR(200) NULL,
    DiaDiemId UNIQUEIDENTIFIER NULL,
    TaiLieuDinhKemUrl NVARCHAR(500) NULL,
    MoTa NVARCHAR(MAX) NULL,
    CreatedAt DATETIME2(0) NOT NULL,
    UpdatedAt DATETIME2(0) NOT NULL,
    XoaMem BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_SKCCU_LoHang FOREIGN KEY (LoHangId) REFERENCES dbo.LoHang(Id),
    CONSTRAINT FK_SKCCU_Loai FOREIGN KEY (LoaiSuKien) REFERENCES dbo.DM_LoaiSuKien(Ma),
    CONSTRAINT FK_SKCCU_DiaDiem FOREIGN KEY (DiaDiemId) REFERENCES dbo.DiaDiem(Id)
);
CREATE INDEX IX_SKCCU_LoHang_ThoiGian ON dbo.SuKienChuoiCungUng(LoHangId, ThoiGian);


CREATE TABLE dbo.LichSuQuet
(
    Id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    MaQR_LoHangId UNIQUEIDENTIFIER NOT NULL,
    NguoiDungId UNIQUEIDENTIFIER NULL,         -- FK sang NguoiDung
    ThoiGian DATETIME2(0) NOT NULL,
    KetQua NVARCHAR(30) NOT NULL,              -- OK/WARNING/SUSPECT
    ThietBi NVARCHAR(150) NULL,
    HeDieuHanh NVARCHAR(80) NULL,
    ViDo DECIMAL(9,6) NULL,
    KinhDo DECIMAL(9,6) NULL,
    DiaChiGanDung NVARCHAR(300) NULL,
    CONSTRAINT FK_LanQuet_QR FOREIGN KEY (MaQR_LoHangId) REFERENCES dbo.MaQR_LoHang(Id),
    CONSTRAINT FK_LanQuet_User FOREIGN KEY (NguoiDungId) REFERENCES dbo.NguoiDung(Id)
);
CREATE INDEX IX_LanQuet_QR_ThoiGian ON dbo.LichSuQuet(MaQR_LoHangId, ThoiGian);

/* Bao cao nghi van cua nguoi dung cuoi */	
CREATE TABLE dbo.BaoCaoNguoiDung
(
    Id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    NguoiDungId UNIQUEIDENTIFIER NULL,         -- FK sang NguoiDung
    MaQR_LoHangId UNIQUEIDENTIFIER NULL,
    LanQuetId UNIQUEIDENTIFIER NULL,
    ThoiGian DATETIME2(0) NOT NULL,
    MucDo NVARCHAR(30) NOT NULL,               -- NGHI_VAN/THAP/TRUNG_BINH/CAO
    MoTa NVARCHAR(MAX) NULL,
    HinhAnhUrl NVARCHAR(500) NULL,
    TrangThaiXuLy NVARCHAR(30) NOT NULL,       -- OPEN/IN_PROGRESS/RESOLVED/REJECTED
    GhiChuXuLy NVARCHAR(500) NULL,
    CONSTRAINT FK_BCND_User FOREIGN KEY (NguoiDungId) REFERENCES dbo.NguoiDung(Id),
    CONSTRAINT FK_BCND_QR FOREIGN KEY (MaQR_LoHangId) REFERENCES dbo.MaQR_LoHang(Id),
    CONSTRAINT FK_BCND_LanQuet FOREIGN KEY (LanQuetId) REFERENCES dbo.LichSuQuet(Id)
);
CREATE INDEX IX_BCND_TrangThai ON dbo.BaoCaoNguoiDung(TrangThaiXuLy);

CREATE TABLE dbo.YeuCauDangKyDN
(
    Id UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID() PRIMARY KEY,
    TenDoanhNghiep NVARCHAR(200) NOT NULL,
    MaSoThue NVARCHAR(50) NULL,
    Email NVARCHAR(200) NOT NULL,
    DienThoai NVARCHAR(50) NULL,
    DiaChi NVARCHAR(300) NULL,
    TrangThai NVARCHAR(30) NOT NULL,           -- PENDING/APPROVED/REJECTED
    GhiChu NVARCHAR(500) NULL,
    CreatedAt DATETIME2(0) NOT NULL,
    UpdatedAt DATETIME2(0) NOT NULL
);
CREATE TABLE dbo.NguoiDung_VaiTro
(
    NguoiDungId UNIQUEIDENTIFIER NOT NULL,
    VaiTroId    TINYINT          NOT NULL,
    PRIMARY KEY (NguoiDungId, VaiTroId),
    CONSTRAINT FK_NDV_NguoiDung FOREIGN KEY (NguoiDungId) REFERENCES dbo.NguoiDung(Id),
    CONSTRAINT FK_NDV_VaiTro    FOREIGN KEY (VaiTroId)    REFERENCES dbo.VaiTro(Id)
);
GO

ALTER TABLE dbo.NguoiDung
ADD CONSTRAINT CK_NguoiDung_EmailOrPhone
CHECK (Email IS NOT NULL OR DienThoai IS NOT NULL);