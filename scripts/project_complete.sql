-- ============================================================
-- المشروع: تنظيف ودمج بيانات عضوية الرابطات اللوجستية
-- التاريخ: 2026-07-01
-- الوصف: استيراد وتنظيف ودمج بيانات من ملفين CSV
-- ============================================================

-- ============================================================
-- الجزء 1: إنشاء قاعدة البيانات
-- ============================================================

-- حذف قاعدة البيانات إذا كانت موجودة (للبدء من الصفر)
USE master;
GO

IF EXISTS (SELECT * FROM sys.databases WHERE name = 'Logistics_Project')
BEGIN
    ALTER DATABASE Logistics_Project SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Logistics_Project;
END
GO

-- إنشاء قاعدة البيانات الجديدة
CREATE DATABASE Logistics_Project;
GO

-- استخدام قاعدة البيانات
USE Logistics_Project;
GO

-- ============================================================
-- الجزء 2: إنشاء الجداول المؤقتة (Staging)
-- ============================================================

-- 2.1 جدول مؤقت لـ GLA
CREATE TABLE GLA_Staging (
    Member_ID NVARCHAR(100),
    Last_Name NVARCHAR(50),
    First_Name NVARCHAR(50),
    Street NVARCHAR(200),
    Apt_Unit NVARCHAR(50),
    New_Address NVARCHAR(300),
    City NVARCHAR(100),
    State_Province NVARCHAR(50),
    Country NVARCHAR(100),
    Zip_Code NVARCHAR(20),
    Dues_Amount_Text NVARCHAR(50),
    Membership_End_Date_Text NVARCHAR(50),
    Member_Type NVARCHAR(50)
);
GO

-- 2.2 جدول مؤقت لـ ABC
CREATE TABLE ABC_Staging (
    Member_ID NVARCHAR(20),
    Last_Name NVARCHAR(100),
    First_Name NVARCHAR(100),
    Address_1 NVARCHAR(MAX),
    Address_2 NVARCHAR(MAX),
    Address_3 NVARCHAR(MAX),
    Address_4 NVARCHAR(MAX),
    Address_5 NVARCHAR(MAX),
    Dues_Amount_Text NVARCHAR(50),
    Membership_Valid_Through_Text NVARCHAR(50),
    Member_Type NVARCHAR(100)
);
GO

-- ============================================================
-- الجزء 3: استيراد البيانات من CSV
-- ============================================================

-- 3.1 استيراد بيانات GLA
BULK INSERT GLA_Staging
FROM 'C:\Users\USER\Desktop\Data\GLA_Members.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001',
    MAXERRORS = 100
);
GO

-- 3.2 استيراد بيانات ABC
BULK INSERT ABC_Staging
FROM 'C:\Users\USER\Desktop\Data\ABC_Members.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001',
    MAXERRORS = 100
);
GO

-- ============================================================
-- الجزء 4: إنشاء الجداول النهائية
-- ============================================================

-- 4.1 جدول GLA النهائي
CREATE TABLE GLA_Members (
    Member_ID NVARCHAR(100) PRIMARY KEY,
    Last_Name NVARCHAR(50),
    First_Name NVARCHAR(50),
    Street NVARCHAR(200),
    Apt_Unit NVARCHAR(50),
    New_Address NVARCHAR(300),
    City NVARCHAR(100),
    State_Province NVARCHAR(50),
    Country NVARCHAR(100),
    Zip_Code NVARCHAR(20),
    Dues_Amount DECIMAL(10,2),
    Membership_End_Date DATE,
    Member_Type NVARCHAR(50)
);
GO

-- 4.2 جدول ABC النهائي
CREATE TABLE ABC_Members (
    Member_ID NVARCHAR(20) PRIMARY KEY,
    Last_Name NVARCHAR(100),
    First_Name NVARCHAR(100),
    Address_1 NVARCHAR(MAX),
    Address_2 NVARCHAR(MAX),
    Address_3 NVARCHAR(MAX),
    Address_4 NVARCHAR(MAX),
    Address_5 NVARCHAR(MAX),
    Dues_Amount DECIMAL(10,2),
    Membership_Valid_Through DATE,
    Member_Type NVARCHAR(100)
);
GO

-- ============================================================
-- الجزء 5: تنظيف البيانات ونقلها إلى الجداول النهائية
-- ============================================================

-- 5.1 تنظيف ونقل بيانات GLA
INSERT INTO GLA_Members (
    Member_ID, Last_Name, First_Name,
    Street, Apt_Unit, New_Address,
    City, State_Province, Country, Zip_Code,
    Dues_Amount, Membership_End_Date, Member_Type
)
SELECT 
    Member_ID,
    Last_Name,
    First_Name,
    Street,
    Apt_Unit,
    New_Address,
    City,
    State_Province,
    Country,
    Zip_Code,
    -- إزالة $ والفواصل والمسافات وعلامات التنصيص
    CAST(
        REPLACE(
            REPLACE(
                REPLACE(
                    REPLACE(Dues_Amount_Text, '$', ''), 
                    ',', ''
                ), 
                ' ', ''
            ),
            '"', ''
        ) AS DECIMAL(10,2)
    ) AS Dues_Amount,
    TRY_CONVERT(DATE, Membership_End_Date_Text) AS Membership_End_Date,
    Member_Type
FROM GLA_Staging
WHERE TRY_CAST(
        REPLACE(
            REPLACE(
                REPLACE(
                    REPLACE(Dues_Amount_Text, '$', ''), 
                    ',', ''
                ), 
                ' ', ''
            ),
            '"', ''
        ) AS DECIMAL(10,2)
      ) IS NOT NULL;
GO

-- 5.2 تنظيف ونقل بيانات ABC
INSERT INTO ABC_Members (
    Member_ID, Last_Name, First_Name,
    Address_1, Address_2, Address_3, Address_4, Address_5,
    Dues_Amount, Membership_Valid_Through, Member_Type
)
SELECT 
    Member_ID,
    Last_Name,
    First_Name,
    Address_1,
    Address_2,
    Address_3,
    Address_4,
    Address_5,
    -- إزالة $ والفواصل والمسافات
    CAST(
        REPLACE(
            REPLACE(
                REPLACE(Dues_Amount_Text, '$', ''), 
                ',', ''
            ), 
            ' ', ''
        ) AS DECIMAL(10,2)
    ) AS Dues_Amount,
    TRY_CONVERT(DATE, Membership_Valid_Through_Text) AS Membership_Valid_Through,
    REPLACE(Member_Type, '{', 'P') AS Member_Type
FROM ABC_Staging
WHERE Member_ID != '100027'  -- إزالة المكرر
  AND TRY_CAST(
        REPLACE(
            REPLACE(
                REPLACE(Dues_Amount_Text, '$', ''), 
                ',', ''
            ), 
            ' ', ''
        ) AS DECIMAL(10,2)
      ) IS NOT NULL;
GO

-- ============================================================
-- الجزء 6: التحقق من نجاح الاستيراد
-- ============================================================

-- 6.1 عدد السجلات في GLA
SELECT COUNT(*) AS GLA_Count FROM GLA_Members;
GO

-- 6.2 عدد السجلات في ABC
SELECT COUNT(*) AS ABC_Count FROM ABC_Members;
GO

-- 6.3 عرض عينة من GLA
SELECT TOP 5 * FROM GLA_Members;
GO

-- 6.4 عرض عينة من ABC
SELECT TOP 5 * FROM ABC_Members;
GO

-- ============================================================
-- الجزء 7: دمج الجداول في جدول موحد
-- ============================================================

-- 7.1 إنشاء الجدول الموحد
CREATE TABLE Unified_Members (
    Unified_ID INT IDENTITY(1,1) PRIMARY KEY,
    Member_ID NVARCHAR(100),
    Full_Name NVARCHAR(200),
    Address NVARCHAR(500),
    City NVARCHAR(100),
    State_Province NVARCHAR(50),
    Country NVARCHAR(100),
    Zip_Code NVARCHAR(20),
    Dues_Amount DECIMAL(10,2),
    Membership_End_Date DATE,
    Member_Type NVARCHAR(50),
    Source_System NVARCHAR(20)
);
GO

-- 7.2 إضافة بيانات GLA إلى الجدول الموحد
INSERT INTO Unified_Members (
    Member_ID, Full_Name, Address, City,
    State_Province, Country, Zip_Code,
    Dues_Amount, Membership_End_Date, Member_Type, Source_System
)
SELECT 
    Member_ID,
    First_Name + ' ' + Last_Name AS Full_Name,
    Street + ' ' + ISNULL(Apt_Unit, '') AS Address,
    City,
    State_Province,
    Country,
    Zip_Code,
    Dues_Amount,
    Membership_End_Date,
    Member_Type,
    'GLA' AS Source_System
FROM GLA_Members;
GO

-- 7.3 إضافة بيانات ABC إلى الجدول الموحد
INSERT INTO Unified_Members (
    Member_ID, Full_Name, Address, City,
    State_Province, Country, Zip_Code,
    Dues_Amount, Membership_End_Date, Member_Type, Source_System
)
SELECT 
    Member_ID,
    First_Name + ' ' + Last_Name AS Full_Name,
    Address_1 + ' ' + ISNULL(Address_2, '') AS Address,
    NULL AS City,
    NULL AS State_Province,
    Address_4 AS Country,
    Address_5 AS Zip_Code,
    Dues_Amount,
    Membership_Valid_Through AS Membership_End_Date,
    Member_Type,
    'ABC' AS Source_System
FROM ABC_Members;
GO

-- ============================================================
-- الجزء 8: حذف الجداول المؤقتة
-- ============================================================

DROP TABLE IF EXISTS GLA_Staging;
DROP TABLE IF EXISTS ABC_Staging;
GO

-- ============================================================
-- الجزء 9: التقارير النهائية
-- ============================================================

-- 9.1 إحصائيات عامة من الجدول الموحد
SELECT 
    COUNT(*) AS Total_Members,
    SUM(Dues_Amount) AS Total_Revenue,
    AVG(Dues_Amount) AS Average_Dues,
    MIN(Dues_Amount) AS Min_Dues,
    MAX(Dues_Amount) AS Max_Dues
FROM Unified_Members;
GO

-- 9.2 توزيع الأعضاء حسب المصدر
SELECT 
    Source_System,
    COUNT(*) AS Member_Count,
    SUM(Dues_Amount) AS Total_Dues,
    AVG(Dues_Amount) AS Avg_Dues
FROM Unified_Members
GROUP BY Source_System;
GO

-- 9.3 توزيع الأعضاء حسب نوع العضوية
SELECT 
    Member_Type,
    COUNT(*) AS Member_Count,
    SUM(Dues_Amount) AS Total_Dues,
    AVG(Dues_Amount) AS Avg_Dues
FROM Unified_Members
GROUP BY Member_Type
ORDER BY Member_Count DESC;
GO

-- 9.4 توزيع الأعضاء حسب الدولة
SELECT 
    Country,
    COUNT(*) AS Member_Count,
    SUM(Dues_Amount) AS Total_Dues,
    AVG(Dues_Amount) AS Avg_Dues
FROM Unified_Members
GROUP BY Country
ORDER BY Member_Count DESC;
GO

-- 9.5 الأعضاء الذين تنتهي عضويتهم قريباً (خلال 30 يوماً)
SELECT 
    Full_Name,
    Country,
    Member_Type,
    Membership_End_Date,
    DATEDIFF(DAY, GETDATE(), Membership_End_Date) AS Days_Until_Expiry
FROM Unified_Members
WHERE Membership_End_Date > GETDATE()
  AND DATEDIFF(DAY, GETDATE(), Membership_End_Date) <= 30
ORDER BY Days_Until_Expiry;
GO

-- 9.6 إجمالي الإيرادات حسب السنة
SELECT 
    YEAR(Membership_End_Date) AS Year,
    COUNT(*) AS Member_Count,
    SUM(Dues_Amount) AS Total_Dues
FROM Unified_Members
WHERE Membership_End_Date IS NOT NULL
GROUP BY YEAR(Membership_End_Date)
ORDER BY Year DESC;
GO

-- 9.7 عرض جميع البيانات في الجدول الموحد
SELECT * FROM Unified_Members
ORDER BY Source_System, Member_ID;
GO

-- ============================================================
-- الجزء 10: إنشاء عرض (VIEW) للتقرير اليومي
-- ============================================================

CREATE VIEW vw_Membership_Report AS
SELECT 
    Full_Name,
    Country,
    Member_Type,
    Dues_Amount,
    Membership_End_Date,
    Source_System,
    CASE 
        WHEN Membership_End_Date < GETDATE() THEN 'منتهية'
        WHEN Membership_End_Date < DATEADD(MONTH, 3, GETDATE()) THEN 'تنتهي قريباً'
        ELSE 'نشطة'
    END AS Membership_Status
FROM Unified_Members;
GO

-- عرض التقرير
SELECT * FROM vw_Membership_Report
ORDER BY Membership_Status, Membership_End_Date;
GO

-- ============================================================
-- نهاية المشروع
-- ============================================================
PRINT '✅ تم الانتهاء من مشروع تنظيف ودمج البيانات بنجاح!';
GO