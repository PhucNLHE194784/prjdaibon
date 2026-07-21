-- Chạy file này trong SQL Server Management Studio (SSMS)
-- Connect bằng Windows Authentication, Execute toàn bộ script

USE master;
GO

-- Đặt lại mật khẩu sa cho khớp với DBConnection.java / db.properties
ALTER LOGIN sa WITH PASSWORD = '123';
ALTER LOGIN sa ENABLE;
GO

-- Kiểm tra database dai đã tồn tại chưa
IF DB_ID('dai') IS NULL
BEGIN
    RAISERROR(N'Chua co database dai. Hay chay file db.sql truoc.', 16, 1);
END
ELSE
BEGIN
    PRINT N'OK: database dai da ton tai.';
END
GO
