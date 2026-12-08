-- CoffeeShop: complete schema and public classroom demo data.
-- Fresh installation only. Do not import over an existing database.
-- Accounts and stock were generated in an isolated database, not exported from the shop.
-- See README.md for demo logins and local application configuration.
CREATE DATABASE coffee_shop CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE coffee_shop;
SET NAMES utf8mb4;
SET time_zone = '+00:00';


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
 SET NAMES utf8mb4 ;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `Areas` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `Name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

INSERT INTO `Areas` (`Id`, `Name`, `IsActive`) VALUES (1,'Tầng trệt',1),(2,'Tầng 1',1),(3,'Sân vườn',1),(4,'Ban công',1);
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `AspNetRoleClaims` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `RoleId` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ClaimType` longtext COLLATE utf8mb4_unicode_ci,
  `ClaimValue` longtext COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`Id`),
  KEY `RoleId` (`RoleId`),
  CONSTRAINT `aspnetroleclaims_ibfk_1` FOREIGN KEY (`RoleId`) REFERENCES `AspNetRoles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `AspNetRoles` (
  `Id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Name` varchar(256) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `NormalizedName` varchar(256) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ConcurrencyStamp` longtext COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `RoleNameIndex` (`NormalizedName`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

INSERT INTO `AspNetRoles` (`Id`, `Name`, `NormalizedName`, `ConcurrencyStamp`) VALUES ('role-admin','Admin','ADMIN','71779870-f2eb-11f1-b668-089798bd08a1'),('role-barista','Barista','BARISTA','73539ab6-f2eb-11f1-b668-089798bd08a1'),('role-cashier','Cashier','CASHIER','735366de-f2eb-11f1-b668-089798bd08a1'),('role-server','Server','SERVER','73539732-f2eb-11f1-b668-089798bd08a1'),('role-staff','Staff','STAFF','7177a61a-f2eb-11f1-b668-089798bd08a1');
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `AspNetUserClaims` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `UserId` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ClaimType` longtext COLLATE utf8mb4_unicode_ci,
  `ClaimValue` longtext COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`Id`),
  KEY `UserId` (`UserId`),
  CONSTRAINT `aspnetuserclaims_ibfk_1` FOREIGN KEY (`UserId`) REFERENCES `AspNetUsers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `AspNetUserLogins` (
  `LoginProvider` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ProviderKey` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ProviderDisplayName` longtext COLLATE utf8mb4_unicode_ci,
  `UserId` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`LoginProvider`,`ProviderKey`),
  KEY `UserId` (`UserId`),
  CONSTRAINT `aspnetuserlogins_ibfk_1` FOREIGN KEY (`UserId`) REFERENCES `AspNetUsers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `AspNetUserRoles` (
  `UserId` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `RoleId` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`UserId`,`RoleId`),
  KEY `RoleId` (`RoleId`),
  CONSTRAINT `aspnetuserroles_ibfk_1` FOREIGN KEY (`UserId`) REFERENCES `AspNetUsers` (`id`) ON DELETE CASCADE,
  CONSTRAINT `aspnetuserroles_ibfk_2` FOREIGN KEY (`RoleId`) REFERENCES `AspNetRoles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

INSERT INTO `AspNetUserRoles` (`UserId`, `RoleId`) VALUES ('04d9e39a-e4f9-49b7-bd6c-b19870cdaf0e','role-barista'),('6f3db0fc-bb41-4b13-907f-8db517e7d3dd','role-cashier'),('76824034-61a7-4615-8406-07a28f96bc40','role-admin'),('b79c6a9b-8c3a-40f2-bc75-c2b7c581f5bf','role-server'),('cf21bc0c-587a-40b0-84c2-e4f746a46674','role-staff');
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `AspNetUsers` (
  `Id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `UserName` varchar(256) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `NormalizedUserName` varchar(256) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `Email` varchar(256) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `NormalizedEmail` varchar(256) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `EmailConfirmed` tinyint(1) NOT NULL DEFAULT '0',
  `PasswordHash` longtext COLLATE utf8mb4_unicode_ci,
  `SecurityStamp` longtext COLLATE utf8mb4_unicode_ci,
  `ConcurrencyStamp` longtext COLLATE utf8mb4_unicode_ci,
  `PhoneNumber` longtext COLLATE utf8mb4_unicode_ci,
  `PhoneNumberConfirmed` tinyint(1) NOT NULL DEFAULT '0',
  `TwoFactorEnabled` tinyint(1) NOT NULL DEFAULT '0',
  `LockoutEnd` datetime(6) DEFAULT NULL,
  `LockoutEnabled` tinyint(1) NOT NULL DEFAULT '1',
  `AccessFailedCount` int(11) NOT NULL DEFAULT '0',
  `FullName` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`Id`),
  UNIQUE KEY `UserNameIndex` (`NormalizedUserName`),
  KEY `EmailIndex` (`NormalizedEmail`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

INSERT INTO `AspNetUsers` (`Id`, `UserName`, `NormalizedUserName`, `Email`, `NormalizedEmail`, `EmailConfirmed`, `PasswordHash`, `SecurityStamp`, `ConcurrencyStamp`, `PhoneNumber`, `PhoneNumberConfirmed`, `TwoFactorEnabled`, `LockoutEnd`, `LockoutEnabled`, `AccessFailedCount`, `FullName`, `IsActive`) VALUES ('04d9e39a-e4f9-49b7-bd6c-b19870cdaf0e','barista','BARISTA',NULL,NULL,0,'AQAAAAIAAYagAAAAELYBdb4b1/N57reDRSeuqF6lUQLmoJTjXR0CiNrBcpZ2EC4nRCJ4X75Krs/y/Av+GA==','MZ62ZVRAVXW7BT4NH2UIKHFVE4BOZ2EI','bfa267fb-e073-4409-830d-029dfda077c1',NULL,0,0,NULL,1,0,'Nhân viên pha chế',1),('6f3db0fc-bb41-4b13-907f-8db517e7d3dd','cashier','CASHIER',NULL,NULL,0,'AQAAAAIAAYagAAAAEL2w1QSRlhq8Vj/O6GBY8hLLFayNILmhYqxESLBeZgNzELOiTTooCW7a1jB18LvkKw==','JNHPDRSZN7KSLAGHZ2XU2P3VTUGDCX55','db2867d8-a211-4626-aaf4-b4a7dc4f372f',NULL,0,0,NULL,1,0,'Thu ngân',1),('76824034-61a7-4615-8406-07a28f96bc40','admin','ADMIN',NULL,NULL,0,'AQAAAAIAAYagAAAAEMhyd7DYh9Ek9PWuojrQGR5z0wBWaTXaRQp4ig8sH02NyS2HWz3eY86j+iCdiQkbSQ==','5V7KI4YNZFFGDEXWTT6PMDXPSDL2PQKV','ccccdcf8-8205-4ef4-85f9-352e245c3274',NULL,0,0,NULL,1,0,'Quản lý quán',1),('b79c6a9b-8c3a-40f2-bc75-c2b7c581f5bf','server','SERVER',NULL,NULL,0,'AQAAAAIAAYagAAAAELG8YYpvmqAkxJHVOZq/wcXIVZcYpgju/agMZLDdpqAFT6DWXVgkMNrDtbmbuSykmQ==','LHPTWAJNZIKQOJCVF6BL3K45ICVJSDGY','e0cf63be-a708-4947-aa51-5ece3d6522c0',NULL,0,0,NULL,1,0,'Phục vụ',1),('cf21bc0c-587a-40b0-84c2-e4f746a46674','staff','STAFF',NULL,NULL,0,'AQAAAAIAAYagAAAAEJgx1pNEDoPNkxqEBXz1L8bKdRmUpRWF23gdjKJiHiNqJoA9J2xpYKweRwWUvXooHQ==','SW4JZNBXO5VYR4TPIBSY6YRU3OHPJLQH','1081e002-00ce-485c-bb25-7c425a70af0e',NULL,0,0,NULL,1,0,'Nhân viên',1);
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `AspNetUserTokens` (
  `UserId` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `LoginProvider` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Value` longtext COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`UserId`,`LoginProvider`,`Name`),
  CONSTRAINT `aspnetusertokens_ibfk_1` FOREIGN KEY (`UserId`) REFERENCES `AspNetUsers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `CafeTables` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `Code` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  `AreaId` int(11) DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `UX_Tables_Code` (`Code`),
  KEY `FK_Tables_Area` (`AreaId`),
  CONSTRAINT `FK_Tables_Area` FOREIGN KEY (`AreaId`) REFERENCES `Areas` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=29 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

INSERT INTO `CafeTables` (`Id`, `Code`, `Name`, `IsActive`, `AreaId`) VALUES (1,'B01','Bàn 1',1,1),(2,'B02','Bàn 2',1,1),(3,'B03','Bàn 3',1,1),(4,'B04','Bàn 4',1,1),(5,'B05','Bàn 5',1,1),(6,'B06','Bàn 6',1,1),(7,'B07','Bàn 7',1,1),(8,'B08','Bàn 8',1,1),(9,'B09','Bàn 9',1,1),(10,'B10','Bàn 10',1,1),(11,'T1-01','Tầng 1 · Bàn 1',1,2),(12,'T1-02','Tầng 1 · Bàn 2',1,2),(13,'T1-03','Tầng 1 · Bàn 3',1,2),(14,'T1-04','Tầng 1 · Bàn 4',1,2),(15,'T1-05','Tầng 1 · Bàn 5',1,2),(16,'T1-06','Tầng 1 · Bàn 6',1,2),(17,'T1-07','Tầng 1 · Bàn 7',1,2),(18,'T1-08','Tầng 1 · Bàn 8',1,2),(19,'SV-01','Sân vườn · Bàn 1',1,3),(20,'SV-02','Sân vườn · Bàn 2',1,3),(21,'SV-03','Sân vườn · Bàn 3',1,3),(22,'SV-04','Sân vườn · Bàn 4',1,3),(23,'SV-05','Sân vườn · Bàn 5',1,3),(24,'SV-06','Sân vườn · Bàn 6',1,3),(25,'BC-01','Ban công · Bàn 1',1,4),(26,'BC-02','Ban công · Bàn 2',1,4),(27,'BC-03','Ban công · Bàn 3',1,4),(28,'BC-04','Ban công · Bàn 4',1,4);
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_table_insert_validate` BEFORE INSERT ON `CafeTables` FOR EACH ROW BEGIN
    IF CHAR_LENGTH(TRIM(NEW.Name)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TABLE_NAME_INVALID';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_table_update_validate` BEFORE UPDATE ON `CafeTables` FOR EACH ROW BEGIN
    IF CHAR_LENGTH(TRIM(NEW.Name)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TABLE_NAME_INVALID';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `CancellationRequestItems` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `CancellationRequestId` int(11) NOT NULL,
  `OrderItemId` int(11) NOT NULL,
  `ProductName` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Quantity` int(11) NOT NULL,
  `UnitPrice` decimal(18,0) NOT NULL,
  `PreparationStatus` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `IsPending` tinyint(1) NOT NULL DEFAULT '1',
  `StockReturned` tinyint(1) NOT NULL DEFAULT '0',
  `PendingItemId` int(11) GENERATED ALWAYS AS ((case when (`IsPending` = 1) then `OrderItemId` else NULL end)) STORED,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `UX_Cancel_PendingItem` (`PendingItemId`),
  KEY `CancellationRequestId` (`CancellationRequestId`),
  KEY `OrderItemId` (`OrderItemId`),
  CONSTRAINT `cancellationrequestitems_ibfk_1` FOREIGN KEY (`CancellationRequestId`) REFERENCES `CancellationRequests` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `cancellationrequestitems_ibfk_2` FOREIGN KEY (`OrderItemId`) REFERENCES `OrderItems` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `CancellationRequests` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `Code` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `OrderId` int(11) NOT NULL,
  `OrderCode` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `TableName` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Type` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Status` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Pending',
  `Reason` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `RequestedById` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `RequestedByName` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `ReviewedById` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ReviewedByName` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ReviewedAt` datetime(6) DEFAULT NULL,
  `ReviewReason` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `Version` bigint(20) NOT NULL DEFAULT '1',
  PRIMARY KEY (`Id`),
  UNIQUE KEY `Code` (`Code`),
  KEY `OrderId` (`OrderId`),
  KEY `RequestedById` (`RequestedById`),
  KEY `ReviewedById` (`ReviewedById`),
  CONSTRAINT `cancellationrequests_ibfk_1` FOREIGN KEY (`OrderId`) REFERENCES `Orders` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `cancellationrequests_ibfk_2` FOREIGN KEY (`RequestedById`) REFERENCES `AspNetUsers` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `cancellationrequests_ibfk_3` FOREIGN KEY (`ReviewedById`) REFERENCES `AspNetUsers` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_cancel_request_insert` BEFORE INSERT ON `CancellationRequests` FOR EACH ROW BEGIN
 IF NEW.Type NOT IN ('Items','Order') OR NEW.Status<>'Pending' OR CHAR_LENGTH(TRIM(NEW.Reason))=0 OR NEW.Version<1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='CANCELLATION_REQUEST_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_cancel_request_update` BEFORE UPDATE ON `CancellationRequests` FOR EACH ROW BEGIN
 IF NEW.Type NOT IN ('Items','Order') OR NEW.Status NOT IN ('Pending','Approved','Rejected') OR CHAR_LENGTH(TRIM(NEW.Reason))=0 OR NEW.Version<1
 OR (NEW.Status<>'Pending' AND (NEW.ReviewedAt IS NULL OR NEW.ReviewedById IS NULL OR NEW.ReviewReason IS NULL OR CHAR_LENGTH(TRIM(NEW.ReviewReason))=0))
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='CANCELLATION_REQUEST_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `CashMovements` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `ShiftId` int(11) NOT NULL,
  `Type` varchar(5) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Amount` decimal(18,0) NOT NULL,
  `Reason` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `CreatedById` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `ShiftId` (`ShiftId`),
  KEY `CreatedById` (`CreatedById`),
  CONSTRAINT `cashmovements_ibfk_1` FOREIGN KEY (`ShiftId`) REFERENCES `CashShifts` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `cashmovements_ibfk_2` FOREIGN KEY (`CreatedById`) REFERENCES `AspNetUsers` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_cash_movement_insert_validate` BEFORE INSERT ON `CashMovements` FOR EACH ROW BEGIN IF NEW.Type NOT IN ('In','Out') OR NEW.Amount<=0 OR CHAR_LENGTH(TRIM(NEW.Reason))=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='CASH_MOVEMENT_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_cash_movement_update_validate` BEFORE UPDATE ON `CashMovements` FOR EACH ROW BEGIN IF NEW.Type NOT IN ('In','Out') OR NEW.Amount<=0 OR CHAR_LENGTH(TRIM(NEW.Reason))=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='CASH_MOVEMENT_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `CashShifts` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `Code` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `UserId` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Status` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Open',
  `OpenedAt` datetime(6) NOT NULL,
  `OpeningCash` decimal(18,0) NOT NULL,
  `ClosedAt` datetime(6) DEFAULT NULL,
  `ExpectedCash` decimal(18,0) DEFAULT NULL,
  `CountedCash` decimal(18,0) DEFAULT NULL,
  `Difference` decimal(18,0) DEFAULT NULL,
  `Version` bigint(20) NOT NULL DEFAULT '1',
  `OpenUserId` varchar(255) COLLATE utf8mb4_unicode_ci GENERATED ALWAYS AS ((case when (`Status` = _utf8mb4'Open') then `UserId` else NULL end)) STORED,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `Code` (`Code`),
  UNIQUE KEY `UX_Shift_OpenUser` (`OpenUserId`),
  KEY `UserId` (`UserId`),
  CONSTRAINT `cashshifts_ibfk_1` FOREIGN KEY (`UserId`) REFERENCES `AspNetUsers` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_shift_insert_validate` BEFORE INSERT ON `CashShifts` FOR EACH ROW BEGIN IF NEW.OpeningCash<0 OR NEW.Version<1 OR NEW.Status NOT IN ('Open','Closed') OR (NEW.Status='Closed' AND (NEW.ClosedAt IS NULL OR NEW.ExpectedCash IS NULL OR NEW.CountedCash IS NULL OR NEW.Difference IS NULL OR NEW.CountedCash<0 OR NEW.Difference<>NEW.CountedCash-NEW.ExpectedCash)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='SHIFT_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_shift_update_validate` BEFORE UPDATE ON `CashShifts` FOR EACH ROW BEGIN IF NEW.OpeningCash<0 OR NEW.Version<1 OR NEW.Status NOT IN ('Open','Closed') OR (NEW.Status='Closed' AND (NEW.ClosedAt IS NULL OR NEW.ExpectedCash IS NULL OR NEW.CountedCash IS NULL OR NEW.Difference IS NULL OR NEW.CountedCash<0 OR NEW.Difference<>NEW.CountedCash-NEW.ExpectedCash)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='SHIFT_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `Categories` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `Name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

INSERT INTO `Categories` (`Id`, `Name`, `IsActive`) VALUES (1,'Cà phê',1),(2,'Trà',1),(3,'Đá xay',1),(4,'Nước trái cây',1),(5,'Món thêm',1),(6,'Sinh tố / Sữa chua',1),(7,'Bánh ngọt',1),(8,'Đồ uống đóng chai',1);
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_category_insert_validate` BEFORE INSERT ON `Categories` FOR EACH ROW BEGIN
    IF CHAR_LENGTH(TRIM(NEW.Name)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CATEGORY_NAME_INVALID';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_category_update_validate` BEFORE UPDATE ON `Categories` FOR EACH ROW BEGIN
    IF CHAR_LENGTH(TRIM(NEW.Name)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CATEGORY_NAME_INVALID';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `GoodsReceiptItems` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `GoodsReceiptId` int(11) NOT NULL,
  `IngredientId` int(11) NOT NULL,
  `Quantity` decimal(18,3) NOT NULL,
  `UnitCost` decimal(18,0) NOT NULL DEFAULT '0',
  PRIMARY KEY (`Id`),
  UNIQUE KEY `UX_Receipt_Ingredient` (`GoodsReceiptId`,`IngredientId`),
  KEY `IngredientId` (`IngredientId`),
  CONSTRAINT `goodsreceiptitems_ibfk_1` FOREIGN KEY (`GoodsReceiptId`) REFERENCES `GoodsReceipts` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `goodsreceiptitems_ibfk_2` FOREIGN KEY (`IngredientId`) REFERENCES `Ingredients` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

INSERT INTO `GoodsReceiptItems` (`Id`, `GoodsReceiptId`, `IngredientId`, `Quantity`, `UnitCost`) VALUES (1,1,1,10000.000,250),(2,1,2,10000.000,50),(3,1,3,20000.000,35),(4,1,4,10000.000,25),(5,1,5,3000.000,200),(6,1,6,3000.000,200),(7,1,7,5000.000,100),(8,1,8,5000.000,80),(9,1,9,5000.000,100),(10,1,10,5000.000,80),(11,1,11,10000.000,30),(12,1,12,5000.000,100),(13,1,13,2000.000,500),(14,1,14,3000.000,250),(15,1,15,5000.000,120),(16,1,16,20000.000,35),(17,1,17,20000.000,15),(18,1,18,5000.000,40),(19,1,19,500.000,1000),(20,1,20,3000.000,100),(21,1,21,3000.000,100),(22,1,22,3000.000,150),(23,1,23,15000.000,45),(24,1,24,15000.000,20),(25,1,25,10000.000,70),(26,1,26,10000.000,20),(27,1,27,10000.000,35),(28,1,28,200.000,6000),(29,1,29,100.000,15000),(30,1,30,100.000,25000),(31,1,31,200.000,4000),(32,1,32,200.000,7000),(33,1,33,5000.000,35);
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_receipt_line_insert_validate` BEFORE INSERT ON `GoodsReceiptItems` FOR EACH ROW BEGIN IF NEW.Quantity<=0 OR NEW.UnitCost<0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RECEIPT_LINE_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_receipt_line_update_validate` BEFORE UPDATE ON `GoodsReceiptItems` FOR EACH ROW BEGIN IF NEW.Quantity<=0 OR NEW.UnitCost<0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RECEIPT_LINE_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `GoodsReceipts` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `Code` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Status` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Draft',
  `Note` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `CreatedById` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ConfirmedAt` datetime(6) DEFAULT NULL,
  `ConfirmedById` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `Version` bigint(20) NOT NULL DEFAULT '1',
  PRIMARY KEY (`Id`),
  UNIQUE KEY `Code` (`Code`),
  KEY `CreatedById` (`CreatedById`),
  KEY `ConfirmedById` (`ConfirmedById`),
  CONSTRAINT `goodsreceipts_ibfk_1` FOREIGN KEY (`CreatedById`) REFERENCES `AspNetUsers` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `goodsreceipts_ibfk_2` FOREIGN KEY (`ConfirmedById`) REFERENCES `AspNetUsers` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

INSERT INTO `GoodsReceipts` (`Id`, `Code`, `Status`, `Note`, `CreatedAt`, `CreatedById`, `ConfirmedAt`, `ConfirmedById`, `Version`) VALUES (1,'NK-MAU-20261208','Confirmed','Nhập tồn ban đầu phục vụ đồ án; dữ liệu mẫu, không phải hóa đơn mua hàng thực tế.','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40',2);
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_receipt_insert_validate` BEFORE INSERT ON `GoodsReceipts` FOR EACH ROW BEGIN IF NEW.Status NOT IN ('Draft','Confirmed') OR NEW.Version<1 OR (NEW.Status='Confirmed' AND (NEW.ConfirmedAt IS NULL OR NEW.ConfirmedById IS NULL)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RECEIPT_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_receipt_update_validate` BEFORE UPDATE ON `GoodsReceipts` FOR EACH ROW BEGIN IF NEW.Status NOT IN ('Draft','Confirmed') OR NEW.Version<1 OR (NEW.Status='Confirmed' AND (NEW.ConfirmedAt IS NULL OR NEW.ConfirmedById IS NULL)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RECEIPT_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `Ingredients` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `Name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Unit` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `StockQuantity` decimal(18,3) NOT NULL DEFAULT '0.000',
  `ReorderLevel` decimal(18,3) NOT NULL DEFAULT '0.000',
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  `Version` bigint(20) NOT NULL DEFAULT '1',
  `IsTracked` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

INSERT INTO `Ingredients` (`Id`, `Name`, `Unit`, `StockQuantity`, `ReorderLevel`, `IsActive`, `Version`, `IsTracked`) VALUES (1,'Cà phê rang xay','g',10000.000,1000.000,1,2,1),(2,'Sữa đặc nguyên liệu','ml',10000.000,1000.000,1,2,1),(3,'Sữa tươi','ml',20000.000,2000.000,1,2,1),(4,'Đường cát','g',10000.000,1000.000,1,2,1),(5,'Trà đen','g',3000.000,300.000,1,2,1),(6,'Trà lài','g',3000.000,300.000,1,2,1),(7,'Đào ngâm','g',5000.000,500.000,1,2,1),(8,'Siro đào','ml',5000.000,500.000,1,2,1),(9,'Vải ngâm','g',5000.000,500.000,1,2,1),(10,'Siro vải','ml',5000.000,500.000,1,2,1),(11,'Chanh tươi','g',10000.000,1000.000,1,2,1),(12,'Bột kem béo','g',5000.000,500.000,1,2,1),(13,'Bột matcha','g',2000.000,200.000,1,2,1),(14,'Bột cacao','g',3000.000,300.000,1,2,1),(15,'Kem whipping','ml',5000.000,500.000,1,2,1),(16,'Cam tươi','g',20000.000,2000.000,1,2,1),(17,'Dưa hấu','g',20000.000,2000.000,1,2,1),(18,'Trân châu chín','g',5000.000,500.000,1,2,1),(19,'Khăn lạnh đóng gói','cái',500.000,50.000,1,2,1),(20,'Kem muối','ml',3000.000,300.000,1,2,1),(21,'Siro caramel','ml',3000.000,300.000,1,2,1),(22,'Mật ong','ml',3000.000,300.000,1,2,1),(23,'Táo tươi','g',15000.000,1500.000,1,2,1),(24,'Cà rốt','g',15000.000,1500.000,1,2,1),(25,'Dâu đông lạnh','g',10000.000,1000.000,1,2,1),(26,'Chuối','g',10000.000,1000.000,1,2,1),(27,'Xoài','g',10000.000,1000.000,1,2,1),(28,'Sữa chua hộp','hộp',200.000,20.000,1,2,1),(29,'Bánh croissant thành phẩm','cái',100.000,10.000,1,2,1),(30,'Bánh tiramisu thành phẩm','phần',100.000,10.000,1,2,1),(31,'Nước suối đóng chai','chai',200.000,20.000,1,2,1),(32,'Coca đóng lon','lon',200.000,20.000,1,2,1),(33,'Thạch cà phê','g',5000.000,500.000,1,2,1);
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_ingredient_insert_validate` BEFORE INSERT ON `Ingredients` FOR EACH ROW BEGIN IF NEW.StockQuantity<0 OR NEW.ReorderLevel<0 OR NEW.Version<1 OR CHAR_LENGTH(TRIM(NEW.Name))=0 OR CHAR_LENGTH(TRIM(NEW.Unit))=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='INGREDIENT_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_ingredient_update_validate` BEFORE UPDATE ON `Ingredients` FOR EACH ROW BEGIN IF NEW.StockQuantity<0 OR NEW.ReorderLevel<0 OR NEW.Version<1 OR CHAR_LENGTH(TRIM(NEW.Name))=0 OR CHAR_LENGTH(TRIM(NEW.Unit))=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='INGREDIENT_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `NotificationReads` (
  `NotificationId` int(11) NOT NULL,
  `UserId` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ReadAt` datetime(6) NOT NULL,
  PRIMARY KEY (`NotificationId`,`UserId`),
  KEY `UserId` (`UserId`),
  CONSTRAINT `notificationreads_ibfk_1` FOREIGN KEY (`NotificationId`) REFERENCES `OrderNotifications` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `notificationreads_ibfk_2` FOREIGN KEY (`UserId`) REFERENCES `AspNetUsers` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `OrderItems` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `OrderId` int(11) NOT NULL,
  `ProductId` int(11) NOT NULL,
  `ProductNameSnapshot` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `UnitPriceSnapshot` decimal(18,0) NOT NULL,
  `Quantity` int(11) NOT NULL,
  `Note` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `PreparationStatus` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Draft',
  `CreatedAt` datetime(6) NOT NULL,
  `StockDeducted` tinyint(1) NOT NULL DEFAULT '0',
  `SentAt` datetime(6) DEFAULT NULL,
  `StartedAt` datetime(6) DEFAULT NULL,
  `CompletedAt` datetime(6) DEFAULT NULL,
  `DeliveredAt` datetime(6) DEFAULT NULL,
  `PreparedById` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `DeliveredById` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `CancelledAt` datetime(6) DEFAULT NULL,
  `CancelledById` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `CancelReason` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `CancelledFromStatus` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `StockReturned` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`Id`),
  KEY `OrderId` (`OrderId`),
  KEY `ProductId` (`ProductId`),
  KEY `IX_Items_Preparation` (`PreparationStatus`,`OrderId`),
  KEY `FK_Items_Preparer` (`PreparedById`),
  KEY `FK_Items_Deliverer` (`DeliveredById`),
  KEY `FK_Items_CancelledBy` (`CancelledById`),
  CONSTRAINT `FK_Items_CancelledBy` FOREIGN KEY (`CancelledById`) REFERENCES `AspNetUsers` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Items_Deliverer` FOREIGN KEY (`DeliveredById`) REFERENCES `AspNetUsers` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `FK_Items_Preparer` FOREIGN KEY (`PreparedById`) REFERENCES `AspNetUsers` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `orderitems_ibfk_1` FOREIGN KEY (`OrderId`) REFERENCES `Orders` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `orderitems_ibfk_2` FOREIGN KEY (`ProductId`) REFERENCES `Products` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_item_insert_validate` BEFORE INSERT ON `OrderItems` FOR EACH ROW BEGIN
 IF NEW.Quantity NOT BETWEEN 1 AND 99 OR NEW.UnitPriceSnapshot<=0 OR NEW.PreparationStatus NOT IN ('Draft','Pending','Preparing','Done','Delivered','Cancelled')
 OR (NEW.PreparationStatus='Cancelled' AND (NEW.CancelledAt IS NULL OR NEW.CancelledById IS NULL OR NEW.CancelReason IS NULL OR CHAR_LENGTH(TRIM(NEW.CancelReason))=0))
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='ORDER_ITEM_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_item_update_validate` BEFORE UPDATE ON `OrderItems` FOR EACH ROW BEGIN
 IF NEW.Quantity NOT BETWEEN 1 AND 99 OR NEW.UnitPriceSnapshot<=0 OR NEW.PreparationStatus NOT IN ('Draft','Pending','Preparing','Done','Delivered','Cancelled')
 OR (NEW.PreparationStatus='Cancelled' AND (NEW.CancelledAt IS NULL OR NEW.CancelledById IS NULL OR NEW.CancelReason IS NULL OR CHAR_LENGTH(TRIM(NEW.CancelReason))=0))
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='ORDER_ITEM_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `OrderItemStocks` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `OrderItemId` int(11) NOT NULL,
  `IngredientId` int(11) NOT NULL,
  `Quantity` decimal(18,3) NOT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `UX_ItemStock_Ingredient` (`OrderItemId`,`IngredientId`),
  KEY `IngredientId` (`IngredientId`),
  CONSTRAINT `orderitemstocks_ibfk_1` FOREIGN KEY (`OrderItemId`) REFERENCES `OrderItems` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `orderitemstocks_ibfk_2` FOREIGN KEY (`IngredientId`) REFERENCES `Ingredients` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_item_stock_insert_validate` BEFORE INSERT ON `OrderItemStocks` FOR EACH ROW BEGIN
 IF NEW.Quantity<=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='ITEM_STOCK_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_item_stock_update_validate` BEFORE UPDATE ON `OrderItemStocks` FOR EACH ROW BEGIN
 IF NEW.Quantity<=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='ITEM_STOCK_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `OrderNotifications` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `CancellationRequestId` int(11) NOT NULL,
  `OrderId` int(11) NOT NULL,
  `Audience` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `RecipientUserId` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `Title` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Body` varchar(1200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `CancellationRequestId` (`CancellationRequestId`),
  KEY `OrderId` (`OrderId`),
  KEY `RecipientUserId` (`RecipientUserId`),
  CONSTRAINT `ordernotifications_ibfk_1` FOREIGN KEY (`CancellationRequestId`) REFERENCES `CancellationRequests` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `ordernotifications_ibfk_2` FOREIGN KEY (`OrderId`) REFERENCES `Orders` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `ordernotifications_ibfk_3` FOREIGN KEY (`RecipientUserId`) REFERENCES `AspNetUsers` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `OrderOperations` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `SourceOrderId` int(11) NOT NULL,
  `TargetOrderId` int(11) NOT NULL,
  `Type` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `SourceTableName` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `TargetTableName` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `DetailsJson` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `CreatedById` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `SourceOrderId` (`SourceOrderId`),
  KEY `TargetOrderId` (`TargetOrderId`),
  KEY `CreatedById` (`CreatedById`),
  CONSTRAINT `orderoperations_ibfk_1` FOREIGN KEY (`SourceOrderId`) REFERENCES `Orders` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `orderoperations_ibfk_2` FOREIGN KEY (`TargetOrderId`) REFERENCES `Orders` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `orderoperations_ibfk_3` FOREIGN KEY (`CreatedById`) REFERENCES `AspNetUsers` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `Orders` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `Code` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `OrderType` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `TableId` int(11) DEFAULT NULL,
  `Status` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Open',
  `CreatedById` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `CancelledAt` datetime(6) DEFAULT NULL,
  `CancelledById` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `CancelReason` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `Version` bigint(20) NOT NULL DEFAULT '1',
  `OpenTableId` int(11) GENERATED ALWAYS AS ((case when (`Status` = _utf8mb4'Open') then `TableId` else NULL end)) STORED,
  `ProformaPrintedAt` datetime(6) DEFAULT NULL,
  `MergedIntoOrderId` int(11) DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `UX_Orders_Code` (`Code`),
  UNIQUE KEY `UX_Orders_OpenTable` (`OpenTableId`),
  KEY `IX_Orders_Status_CreatedAt` (`Status`,`CreatedAt`),
  KEY `TableId` (`TableId`),
  KEY `CreatedById` (`CreatedById`),
  KEY `CancelledById` (`CancelledById`),
  KEY `FK_Orders_MergedInto` (`MergedIntoOrderId`),
  CONSTRAINT `FK_Orders_MergedInto` FOREIGN KEY (`MergedIntoOrderId`) REFERENCES `Orders` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`TableId`) REFERENCES `CafeTables` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `orders_ibfk_2` FOREIGN KEY (`CreatedById`) REFERENCES `AspNetUsers` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `orders_ibfk_3` FOREIGN KEY (`CancelledById`) REFERENCES `AspNetUsers` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_order_insert_validate` BEFORE INSERT ON `Orders` FOR EACH ROW BEGIN
 IF NEW.OrderType NOT IN ('DineIn','Takeaway') OR NEW.Status NOT IN ('Open','Paid','Cancelled','Merged') OR NEW.Version<=0
 OR (NEW.OrderType='DineIn' AND NEW.TableId IS NULL) OR (NEW.OrderType='Takeaway' AND NEW.TableId IS NOT NULL)
 OR (NEW.Status='Cancelled' AND (NEW.CancelledAt IS NULL OR NEW.CancelledById IS NULL OR NEW.CancelReason IS NULL OR CHAR_LENGTH(TRIM(NEW.CancelReason))=0))
 OR (NEW.Status<>'Cancelled' AND (NEW.CancelledAt IS NOT NULL OR NEW.CancelledById IS NOT NULL OR NEW.CancelReason IS NOT NULL))
 OR (NEW.Status='Merged' AND NEW.MergedIntoOrderId IS NULL) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='ORDER_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_order_update_validate` BEFORE UPDATE ON `Orders` FOR EACH ROW BEGIN
 IF NEW.OrderType NOT IN ('DineIn','Takeaway') OR NEW.Status NOT IN ('Open','Paid','Cancelled','Merged') OR NEW.Version<=0
 OR (NEW.OrderType='DineIn' AND NEW.TableId IS NULL) OR (NEW.OrderType='Takeaway' AND NEW.TableId IS NOT NULL)
 OR (NEW.Status='Cancelled' AND (NEW.CancelledAt IS NULL OR NEW.CancelledById IS NULL OR NEW.CancelReason IS NULL OR CHAR_LENGTH(TRIM(NEW.CancelReason))=0))
 OR (NEW.Status<>'Cancelled' AND (NEW.CancelledAt IS NOT NULL OR NEW.CancelledById IS NOT NULL OR NEW.CancelReason IS NOT NULL))
 OR (NEW.Status='Merged' AND NEW.MergedIntoOrderId IS NULL) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='ORDER_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `Payments` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `OrderId` int(11) NOT NULL,
  `Amount` decimal(18,0) NOT NULL,
  `Method` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `CashReceived` decimal(18,0) DEFAULT NULL,
  `ChangeAmount` decimal(18,0) DEFAULT NULL,
  `PaidById` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `PaidAt` datetime(6) NOT NULL,
  `ShiftId` int(11) DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `UX_Payments_Order` (`OrderId`),
  KEY `IX_Payments_PaidAt` (`PaidAt`),
  KEY `IX_Payments_Staff_Date` (`PaidById`,`PaidAt`),
  KEY `FK_Payments_Shift` (`ShiftId`),
  CONSTRAINT `FK_Payments_Shift` FOREIGN KEY (`ShiftId`) REFERENCES `CashShifts` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `payments_ibfk_1` FOREIGN KEY (`OrderId`) REFERENCES `Orders` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `payments_ibfk_2` FOREIGN KEY (`PaidById`) REFERENCES `AspNetUsers` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_payment_insert_validate` BEFORE INSERT ON `Payments` FOR EACH ROW BEGIN
    IF NEW.Amount <= 0 OR NEW.Method NOT IN ('Cash','BankTransfer')
      OR (NEW.Method='Cash' AND (NEW.CashReceived IS NULL OR NEW.ChangeAmount IS NULL OR NEW.CashReceived < NEW.Amount OR NEW.ChangeAmount <> NEW.CashReceived-NEW.Amount))
      OR (NEW.Method='BankTransfer' AND (NEW.CashReceived IS NOT NULL OR NEW.ChangeAmount IS NOT NULL)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PAYMENT_INVALID';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_payment_update_validate` BEFORE UPDATE ON `Payments` FOR EACH ROW BEGIN
    IF NEW.Amount <= 0 OR NEW.Method NOT IN ('Cash','BankTransfer')
      OR (NEW.Method='Cash' AND (NEW.CashReceived IS NULL OR NEW.ChangeAmount IS NULL OR NEW.CashReceived < NEW.Amount OR NEW.ChangeAmount <> NEW.CashReceived-NEW.Amount))
      OR (NEW.Method='BankTransfer' AND (NEW.CashReceived IS NOT NULL OR NEW.ChangeAmount IS NOT NULL)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PAYMENT_INVALID';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `Products` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `CategoryId` int(11) NOT NULL,
  `Name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Price` decimal(18,0) NOT NULL,
  `Description` varchar(1000) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `IsAvailable` tinyint(1) NOT NULL DEFAULT '1',
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  `RequiresPreparation` tinyint(1) NOT NULL DEFAULT '1',
  `ImagePath` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`Id`),
  KEY `CategoryId` (`CategoryId`),
  KEY `IX_Products_Name` (`Name`),
  CONSTRAINT `products_ibfk_1` FOREIGN KEY (`CategoryId`) REFERENCES `Categories` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=36 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

INSERT INTO `Products` (`Id`, `CategoryId`, `Name`, `Price`, `Description`, `IsAvailable`, `IsActive`, `RequiresPreparation`, `ImagePath`) VALUES (1,1,'Cà phê đen',25000,NULL,1,1,1,NULL),(2,1,'Cà phê sữa',30000,NULL,1,1,1,NULL),(3,1,'Bạc xỉu',32000,NULL,1,1,1,NULL),(4,1,'Americano',35000,NULL,1,1,1,NULL),(5,1,'Latte',45000,NULL,1,1,1,NULL),(6,2,'Trà đào',35000,NULL,1,1,1,NULL),(7,2,'Trà vải',35000,NULL,1,1,1,NULL),(8,2,'Trà chanh',25000,NULL,1,1,1,NULL),(9,2,'Trà sữa truyền thống',35000,NULL,1,1,1,NULL),(10,3,'Matcha đá xay',45000,NULL,1,1,1,NULL),(11,3,'Chocolate đá xay',45000,NULL,1,1,1,NULL),(12,3,'Cà phê đá xay',45000,NULL,1,1,1,NULL),(13,4,'Nước cam',35000,NULL,1,1,1,NULL),(14,4,'Nước chanh',25000,NULL,1,1,1,NULL),(15,4,'Nước ép dưa hấu',30000,NULL,1,1,1,NULL),(16,5,'Sữa đặc',5000,NULL,1,1,0,NULL),(17,5,'Trân châu',10000,NULL,1,1,0,NULL),(18,5,'Khăn lạnh',2000,NULL,1,1,0,NULL),(19,1,'Cà phê muối',35000,NULL,1,1,1,NULL),(20,1,'Cappuccino',45000,NULL,1,1,1,NULL),(21,1,'Caramel latte',49000,NULL,1,1,1,NULL),(22,2,'Trà chanh mật ong',35000,NULL,1,1,1,NULL),(23,3,'Dâu đá xay',45000,NULL,1,1,1,NULL),(24,4,'Nước ép táo',40000,NULL,1,1,1,NULL),(25,4,'Nước ép cà rốt',30000,NULL,1,1,1,NULL),(26,6,'Sinh tố xoài',40000,NULL,1,1,1,NULL),(27,6,'Sinh tố chuối',35000,NULL,1,1,1,NULL),(28,6,'Sữa chua dâu',40000,NULL,1,1,1,NULL),(29,6,'Sữa chua đánh đá',30000,NULL,1,1,1,NULL),(30,7,'Bánh croissant',30000,NULL,1,1,0,NULL),(31,7,'Bánh tiramisu',45000,NULL,1,1,0,NULL),(32,8,'Nước suối',10000,NULL,1,1,0,NULL),(33,8,'Coca-Cola',20000,NULL,1,1,0,NULL),(34,5,'Thạch cà phê thêm',10000,NULL,1,1,0,NULL),(35,5,'Kem muối thêm',10000,NULL,1,1,0,NULL);
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_product_insert_validate` BEFORE INSERT ON `Products` FOR EACH ROW BEGIN
    IF NEW.Price <= 0 OR CHAR_LENGTH(TRIM(NEW.Name)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PRODUCT_INVALID';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_product_update_validate` BEFORE UPDATE ON `Products` FOR EACH ROW BEGIN
    IF NEW.Price <= 0 OR CHAR_LENGTH(TRIM(NEW.Name)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PRODUCT_INVALID';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `RecipeLines` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `ProductId` int(11) NOT NULL,
  `IngredientId` int(11) NOT NULL,
  `Quantity` decimal(18,3) NOT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `UX_Recipe_Ingredient` (`ProductId`,`IngredientId`),
  KEY `IngredientId` (`IngredientId`),
  CONSTRAINT `recipelines_ibfk_1` FOREIGN KEY (`ProductId`) REFERENCES `Products` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `recipelines_ibfk_2` FOREIGN KEY (`IngredientId`) REFERENCES `Ingredients` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=82 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

INSERT INTO `RecipeLines` (`Id`, `ProductId`, `IngredientId`, `Quantity`) VALUES (1,1,1,20.000),(2,1,4,15.000),(3,2,1,20.000),(4,2,2,30.000),(5,3,1,10.000),(6,3,2,25.000),(7,3,3,100.000),(8,4,1,18.000),(9,5,1,18.000),(10,5,3,180.000),(11,6,5,8.000),(12,6,7,50.000),(13,6,8,25.000),(14,6,4,10.000),(15,7,6,8.000),(16,7,9,50.000),(17,7,10,25.000),(18,7,4,10.000),(19,8,6,8.000),(20,8,11,30.000),(21,8,4,25.000),(22,9,5,10.000),(23,9,12,30.000),(24,9,2,20.000),(25,9,4,15.000),(26,10,13,8.000),(27,10,3,100.000),(28,10,2,25.000),(29,10,15,30.000),(30,11,14,20.000),(31,11,3,100.000),(32,11,2,25.000),(33,11,15,30.000),(34,12,1,18.000),(35,12,3,80.000),(36,12,2,25.000),(37,12,15,30.000),(38,13,16,350.000),(39,13,4,15.000),(40,14,11,60.000),(41,14,4,30.000),(42,15,17,300.000),(43,16,2,20.000),(44,17,18,50.000),(45,18,19,1.000),(46,19,1,20.000),(47,19,2,25.000),(48,19,20,40.000),(49,20,1,18.000),(50,20,3,150.000),(51,20,14,2.000),(52,21,1,18.000),(53,21,3,150.000),(54,21,21,20.000),(55,22,6,8.000),(56,22,11,30.000),(57,22,22,25.000),(58,23,25,100.000),(59,23,3,100.000),(60,23,2,25.000),(61,23,15,30.000),(62,24,23,300.000),(63,25,24,300.000),(64,25,4,10.000),(65,26,27,180.000),(66,26,3,60.000),(67,26,2,30.000),(68,27,26,150.000),(69,27,3,100.000),(70,27,2,20.000),(71,28,28,1.000),(72,28,25,80.000),(73,28,2,20.000),(74,29,28,1.000),(75,29,2,25.000),(76,30,29,1.000),(77,31,30,1.000),(78,32,31,1.000),(79,33,32,1.000),(80,34,33,50.000),(81,35,20,30.000);
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_recipe_insert_validate` BEFORE INSERT ON `RecipeLines` FOR EACH ROW BEGIN IF NEW.Quantity<=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RECIPE_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_recipe_update_validate` BEFORE UPDATE ON `RecipeLines` FOR EACH ROW BEGIN IF NEW.Quantity<=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RECIPE_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `SchemaUpdates` (
  `Name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `AppliedAt` datetime(6) NOT NULL,
  PRIMARY KEY (`Name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

INSERT INTO `SchemaUpdates` (`Name`, `AppliedAt`) VALUES ('CompleteMenuDemoV1','2026-12-08 09:40:47.112605'),('KitchenCancellationsV1','2026-12-08 09:40:37.316374'),('OrderChangesV1','2026-12-08 09:40:37.100142'),('RegisteredFeaturesV1','2026-12-08 09:40:36.436510'),('RemoveLegacyCancellationCodesV1','2026-12-08 09:40:37.350987');
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `ShopSettings` (
  `Id` int(11) NOT NULL,
  `BankName` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `AccountNumber` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `AccountName` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `QrImagePath` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`Id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

INSERT INTO `ShopSettings` (`Id`, `BankName`, `AccountNumber`, `AccountName`, `QrImagePath`) VALUES (1,'','','',NULL);
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `StockMovements` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `IngredientId` int(11) NOT NULL,
  `DeltaQuantity` decimal(18,3) NOT NULL,
  `BalanceAfter` decimal(18,3) NOT NULL,
  `Type` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ReferenceCode` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `CreatedById` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`Id`),
  KEY `IX_Movements_Ingredient_Date` (`IngredientId`,`CreatedAt`),
  KEY `CreatedById` (`CreatedById`),
  CONSTRAINT `stockmovements_ibfk_1` FOREIGN KEY (`IngredientId`) REFERENCES `Ingredients` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `stockmovements_ibfk_2` FOREIGN KEY (`CreatedById`) REFERENCES `AspNetUsers` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

INSERT INTO `StockMovements` (`Id`, `IngredientId`, `DeltaQuantity`, `BalanceAfter`, `Type`, `ReferenceCode`, `CreatedAt`, `CreatedById`) VALUES (1,1,10000.000,10000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(2,2,10000.000,10000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(3,3,20000.000,20000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(4,4,10000.000,10000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(5,5,3000.000,3000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(6,6,3000.000,3000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(7,7,5000.000,5000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(8,8,5000.000,5000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(9,9,5000.000,5000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(10,10,5000.000,5000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(11,11,10000.000,10000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(12,12,5000.000,5000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(13,13,2000.000,2000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(14,14,3000.000,3000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(15,15,5000.000,5000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(16,16,20000.000,20000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(17,17,20000.000,20000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(18,18,5000.000,5000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(19,19,500.000,500.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(20,20,3000.000,3000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(21,21,3000.000,3000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(22,22,3000.000,3000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(23,23,15000.000,15000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(24,24,15000.000,15000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(25,25,10000.000,10000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(26,26,10000.000,10000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(27,27,10000.000,10000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(28,28,200.000,200.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(29,29,100.000,100.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(30,30,100.000,100.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(31,31,200.000,200.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(32,32,200.000,200.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40'),(33,33,5000.000,5000.000,'Receipt','NK-MAU-20261208','2026-12-08 09:40:47.112605','76824034-61a7-4615-8406-07a28f96bc40');
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_stock_movement_insert_validate` BEFORE INSERT ON `StockMovements` FOR EACH ROW BEGIN
 IF NEW.BalanceAfter<0 OR NEW.Type NOT IN ('Receipt','Sale','Stocktake','Return') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='STOCK_MOVEMENT_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_stock_movement_update_validate` BEFORE UPDATE ON `StockMovements` FOR EACH ROW BEGIN
 IF NEW.BalanceAfter<0 OR NEW.Type NOT IN ('Receipt','Sale','Stocktake','Return') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='STOCK_MOVEMENT_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `StocktakeItems` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `StocktakeId` int(11) NOT NULL,
  `IngredientId` int(11) NOT NULL,
  `ExpectedQuantity` decimal(18,3) NOT NULL,
  `CountedQuantity` decimal(18,3) NOT NULL,
  `IngredientVersion` bigint(20) NOT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `UX_Stocktake_Ingredient` (`StocktakeId`,`IngredientId`),
  KEY `IngredientId` (`IngredientId`),
  CONSTRAINT `stocktakeitems_ibfk_1` FOREIGN KEY (`StocktakeId`) REFERENCES `Stocktakes` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `stocktakeitems_ibfk_2` FOREIGN KEY (`IngredientId`) REFERENCES `Ingredients` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_stocktake_line_insert_validate` BEFORE INSERT ON `StocktakeItems` FOR EACH ROW BEGIN IF NEW.ExpectedQuantity<0 OR NEW.CountedQuantity<0 OR NEW.IngredientVersion<1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='STOCKTAKE_LINE_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_stocktake_line_update_validate` BEFORE UPDATE ON `StocktakeItems` FOR EACH ROW BEGIN IF NEW.ExpectedQuantity<0 OR NEW.CountedQuantity<0 OR NEW.IngredientVersion<1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='STOCKTAKE_LINE_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
 SET character_set_client = utf8mb4 ;
CREATE TABLE `Stocktakes` (
  `Id` int(11) NOT NULL AUTO_INCREMENT,
  `Code` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `Status` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Draft',
  `Note` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `CreatedAt` datetime(6) NOT NULL,
  `CreatedById` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ConfirmedAt` datetime(6) DEFAULT NULL,
  `ConfirmedById` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `Version` bigint(20) NOT NULL DEFAULT '1',
  PRIMARY KEY (`Id`),
  UNIQUE KEY `Code` (`Code`),
  KEY `CreatedById` (`CreatedById`),
  KEY `ConfirmedById` (`ConfirmedById`),
  CONSTRAINT `stocktakes_ibfk_1` FOREIGN KEY (`CreatedById`) REFERENCES `AspNetUsers` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `stocktakes_ibfk_2` FOREIGN KEY (`ConfirmedById`) REFERENCES `AspNetUsers` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_stocktake_insert_validate` BEFORE INSERT ON `Stocktakes` FOR EACH ROW BEGIN IF NEW.Status NOT IN ('Draft','Confirmed') OR NEW.Version<1 OR (NEW.Status='Confirmed' AND (NEW.ConfirmedAt IS NULL OR NEW.ConfirmedById IS NULL)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='STOCKTAKE_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_stocktake_update_validate` BEFORE UPDATE ON `Stocktakes` FOR EACH ROW BEGIN IF NEW.Status NOT IN ('Draft','Confirmed') OR NEW.Version<1 OR (NEW.Status='Confirmed' AND (NEW.ConfirmedAt IS NULL OR NEW.ConfirmedById IS NULL)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='STOCKTAKE_INVALID'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;
