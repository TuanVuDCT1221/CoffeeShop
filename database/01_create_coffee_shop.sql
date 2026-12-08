-- MySQL 8.0.13+; fresh database only. No DROP or overwrite.
-- Also run 02_mysql_8_0_13_validation.sql: CHECK is ignored before 8.0.16.
CREATE DATABASE coffee_shop CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE coffee_shop;
SET NAMES utf8mb4;
SET time_zone = '+00:00';

-- ASP.NET Core Identity default string keys; application generates password hashes.
CREATE TABLE AspNetRoles (
 Id varchar(255) NOT NULL PRIMARY KEY, Name varchar(256), NormalizedName varchar(256), ConcurrencyStamp longtext,
 UNIQUE KEY RoleNameIndex (NormalizedName)
) ENGINE=InnoDB;
CREATE TABLE AspNetUsers (
 Id varchar(255) NOT NULL PRIMARY KEY, UserName varchar(256), NormalizedUserName varchar(256),
 Email varchar(256), NormalizedEmail varchar(256), EmailConfirmed tinyint(1) NOT NULL DEFAULT 0,
 PasswordHash longtext, SecurityStamp longtext, ConcurrencyStamp longtext,
 PhoneNumber longtext, PhoneNumberConfirmed tinyint(1) NOT NULL DEFAULT 0,
 TwoFactorEnabled tinyint(1) NOT NULL DEFAULT 0, LockoutEnd datetime(6),
 LockoutEnabled tinyint(1) NOT NULL DEFAULT 1, AccessFailedCount int NOT NULL DEFAULT 0,
 FullName varchar(100) NOT NULL, IsActive tinyint(1) NOT NULL DEFAULT 1,
 UNIQUE KEY UserNameIndex (NormalizedUserName), KEY EmailIndex (NormalizedEmail)
) ENGINE=InnoDB;
CREATE TABLE AspNetRoleClaims (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, RoleId varchar(255) NOT NULL, ClaimType longtext, ClaimValue longtext,
 FOREIGN KEY (RoleId) REFERENCES AspNetRoles(Id) ON DELETE CASCADE
) ENGINE=InnoDB;
CREATE TABLE AspNetUserClaims (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, UserId varchar(255) NOT NULL, ClaimType longtext, ClaimValue longtext,
 FOREIGN KEY (UserId) REFERENCES AspNetUsers(Id) ON DELETE CASCADE
) ENGINE=InnoDB;
CREATE TABLE AspNetUserLogins (
 LoginProvider varchar(128) NOT NULL, ProviderKey varchar(128) NOT NULL, ProviderDisplayName longtext,
 UserId varchar(255) NOT NULL, PRIMARY KEY(LoginProvider,ProviderKey),
 FOREIGN KEY(UserId) REFERENCES AspNetUsers(Id) ON DELETE CASCADE
) ENGINE=InnoDB;
CREATE TABLE AspNetUserRoles (
 UserId varchar(255) NOT NULL, RoleId varchar(255) NOT NULL, PRIMARY KEY(UserId,RoleId),
 FOREIGN KEY(UserId) REFERENCES AspNetUsers(Id) ON DELETE CASCADE,
 FOREIGN KEY(RoleId) REFERENCES AspNetRoles(Id) ON DELETE CASCADE
) ENGINE=InnoDB;
CREATE TABLE AspNetUserTokens (
 UserId varchar(255) NOT NULL, LoginProvider varchar(128) NOT NULL, Name varchar(128) NOT NULL, Value longtext,
 PRIMARY KEY(UserId,LoginProvider,Name),
 FOREIGN KEY(UserId) REFERENCES AspNetUsers(Id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Categories (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, Name varchar(100) NOT NULL, IsActive tinyint(1) NOT NULL DEFAULT 1,
 CONSTRAINT CK_Category_Name CHECK (char_length(trim(Name)) > 0)
) ENGINE=InnoDB;
CREATE TABLE Products (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, CategoryId int NOT NULL,
 Name varchar(100) NOT NULL, Price decimal(18,0) NOT NULL, Description varchar(1000),
 IsAvailable tinyint(1) NOT NULL DEFAULT 1, IsActive tinyint(1) NOT NULL DEFAULT 1,
 FOREIGN KEY(CategoryId) REFERENCES Categories(Id) ON DELETE RESTRICT,
 CONSTRAINT CK_Product_Price CHECK (Price > 0),
 CONSTRAINT CK_Product_Name CHECK (char_length(trim(Name)) > 0), KEY IX_Products_Name(Name)
) ENGINE=InnoDB;
CREATE TABLE CafeTables (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, Code varchar(20) NOT NULL, Name varchar(50) NOT NULL,
 IsActive tinyint(1) NOT NULL DEFAULT 1, UNIQUE KEY UX_Tables_Code(Code),
 CONSTRAINT CK_Table_Name CHECK (char_length(trim(Name)) > 0)
) ENGINE=InnoDB;
CREATE TABLE Orders (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, Code varchar(30) NOT NULL,
 OrderType varchar(10) NOT NULL, TableId int NULL, Status varchar(10) NOT NULL DEFAULT 'Open',
 CreatedById varchar(255) NOT NULL, CreatedAt datetime(6) NOT NULL,
 CancelledAt datetime(6) NULL, CancelledById varchar(255) NULL, CancelReason varchar(500) NULL,
 Version bigint NOT NULL DEFAULT 1,
 OpenTableId int GENERATED ALWAYS AS (CASE WHEN Status = 'Open' THEN TableId ELSE NULL END) STORED,
 UNIQUE KEY UX_Orders_Code(Code), UNIQUE KEY UX_Orders_OpenTable(OpenTableId),
 KEY IX_Orders_Status_CreatedAt(Status,CreatedAt),
 FOREIGN KEY(TableId) REFERENCES CafeTables(Id) ON DELETE RESTRICT,
 FOREIGN KEY(CreatedById) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT,
 FOREIGN KEY(CancelledById) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT,
 CONSTRAINT CK_Order_Type CHECK (OrderType IN ('DineIn','Takeaway')),
 CONSTRAINT CK_Order_Table CHECK ((OrderType='DineIn' AND TableId IS NOT NULL) OR (OrderType='Takeaway' AND TableId IS NULL)),
 CONSTRAINT CK_Order_Status CHECK (Status IN ('Open','Paid','Cancelled')),
 CONSTRAINT CK_Order_Version CHECK (Version > 0),
 CONSTRAINT CK_Order_Cancel CHECK (
  (Status='Cancelled' AND CancelledAt IS NOT NULL AND CancelledById IS NOT NULL AND CancelReason IS NOT NULL AND char_length(trim(CancelReason))>0)
  OR (Status IN ('Open','Paid') AND CancelledAt IS NULL AND CancelledById IS NULL AND CancelReason IS NULL))
) ENGINE=InnoDB;
CREATE TABLE OrderItems (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, OrderId int NOT NULL, ProductId int NOT NULL,
 ProductNameSnapshot varchar(100) NOT NULL, UnitPriceSnapshot decimal(18,0) NOT NULL,
 Quantity int NOT NULL, Note varchar(200), PreparationStatus varchar(10) NOT NULL DEFAULT 'Pending',
 CreatedAt datetime(6) NOT NULL,
 FOREIGN KEY(OrderId) REFERENCES Orders(Id) ON DELETE RESTRICT,
 FOREIGN KEY(ProductId) REFERENCES Products(Id) ON DELETE RESTRICT,
 CONSTRAINT CK_Item_Quantity CHECK (Quantity BETWEEN 1 AND 99),
 CONSTRAINT CK_Item_Price CHECK (UnitPriceSnapshot > 0),
 CONSTRAINT CK_Item_Status CHECK (PreparationStatus IN ('Pending','Done')),
 KEY IX_Items_Preparation(PreparationStatus,OrderId)
) ENGINE=InnoDB;
CREATE TABLE Payments (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, OrderId int NOT NULL,
 Amount decimal(18,0) NOT NULL, Method varchar(15) NOT NULL,
 CashReceived decimal(18,0), ChangeAmount decimal(18,0),
 PaidById varchar(255) NOT NULL, PaidAt datetime(6) NOT NULL,
 UNIQUE KEY UX_Payments_Order(OrderId), KEY IX_Payments_PaidAt(PaidAt), KEY IX_Payments_Staff_Date(PaidById,PaidAt),
 FOREIGN KEY(OrderId) REFERENCES Orders(Id) ON DELETE RESTRICT,
 FOREIGN KEY(PaidById) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT,
 CONSTRAINT CK_Payment_Amount CHECK (Amount > 0),
 CONSTRAINT CK_Payment_Method CHECK (Method IN ('Cash','BankTransfer')),
 CONSTRAINT CK_Payment_Cash CHECK (
  (Method='Cash' AND CashReceived IS NOT NULL AND ChangeAmount IS NOT NULL AND CashReceived>=Amount AND ChangeAmount=CashReceived-Amount)
  OR (Method='BankTransfer' AND CashReceived IS NULL AND ChangeAmount IS NULL))
) ENGINE=InnoDB;

-- Static demonstration data, no fake sales and no default passwords.
START TRANSACTION;
INSERT INTO AspNetRoles(Id,Name,NormalizedName,ConcurrencyStamp) VALUES
 ('role-admin','Admin','ADMIN',UUID()),('role-staff','Staff','STAFF',UUID());
INSERT INTO Categories(Id,Name) VALUES (1,'Cà phê'),(2,'Trà'),(3,'Đá xay'),(4,'Nước trái cây');
INSERT INTO Products(CategoryId,Name,Price) VALUES
 (1,'Cà phê đen',25000),(1,'Cà phê sữa',30000),(1,'Bạc xỉu',32000),(1,'Americano',35000),(1,'Latte',45000),
 (2,'Trà đào',35000),(2,'Trà vải',35000),(2,'Trà chanh',25000),(2,'Trà sữa truyền thống',35000),
 (3,'Matcha đá xay',45000),(3,'Chocolate đá xay',45000),(3,'Cà phê đá xay',45000),
 (4,'Nước cam',35000),(4,'Nước chanh',25000),(4,'Nước ép dưa hấu',30000);
INSERT INTO CafeTables(Code,Name) VALUES
 ('B01','Bàn 1'),('B02','Bàn 2'),('B03','Bàn 3'),('B04','Bàn 4'),('B05','Bàn 5'),
 ('B06','Bàn 6'),('B07','Bàn 7'),('B08','Bàn 8'),('B09','Bàn 9'),('B10','Bàn 10');
COMMIT;

-- Reports should query Paid orders joined with Payments; dates stored in UTC.
SELECT 'coffee_shop created' AS Result,
 (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='coffee_shop' AND table_type='BASE TABLE') AS TableCount,
 (SELECT COUNT(*) FROM Products) AS ProductCount,
 (SELECT COUNT(*) FROM CafeTables) AS CafeTableCount;
