-- Run once on an existing CoffeeShop database after 01 and 02.
-- No DROP TABLE or data deletion. MySQL 8.0.13 compatible.
DELIMITER $$
CREATE TABLE SchemaUpdates (Name varchar(100) PRIMARY KEY, AppliedAt datetime(6) NOT NULL) ENGINE=InnoDB$$
CREATE TABLE Areas (Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, Name varchar(100) NOT NULL, IsActive tinyint(1) NOT NULL DEFAULT 1) ENGINE=InnoDB$$
ALTER TABLE CafeTables ADD AreaId int NULL, ADD CONSTRAINT FK_Tables_Area FOREIGN KEY(AreaId) REFERENCES Areas(Id) ON DELETE RESTRICT$$
ALTER TABLE Products ADD RequiresPreparation tinyint(1) NOT NULL DEFAULT 1$$
ALTER TABLE Orders ADD ProformaPrintedAt datetime(6) NULL$$
ALTER TABLE OrderItems ADD StockDeducted tinyint(1) NOT NULL DEFAULT 0,
 ADD SentAt datetime(6) NULL, ADD StartedAt datetime(6) NULL, ADD CompletedAt datetime(6) NULL, ADD DeliveredAt datetime(6) NULL,
 ADD PreparedById varchar(255) NULL, ADD DeliveredById varchar(255) NULL,
 ADD CONSTRAINT FK_Items_Preparer FOREIGN KEY(PreparedById) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT,
 ADD CONSTRAINT FK_Items_Deliverer FOREIGN KEY(DeliveredById) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT,
 ALTER PreparationStatus SET DEFAULT 'Draft'$$
CREATE TABLE CashShifts (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, Code varchar(30) NOT NULL UNIQUE, UserId varchar(255) NOT NULL,
 Status varchar(10) NOT NULL DEFAULT 'Open', OpenedAt datetime(6) NOT NULL, OpeningCash decimal(18,0) NOT NULL,
 ClosedAt datetime(6), ExpectedCash decimal(18,0), CountedCash decimal(18,0), Difference decimal(18,0), Version bigint NOT NULL DEFAULT 1,
 OpenUserId varchar(255) GENERATED ALWAYS AS (CASE WHEN Status='Open' THEN UserId ELSE NULL END) STORED,
 UNIQUE KEY UX_Shift_OpenUser(OpenUserId), FOREIGN KEY(UserId) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT
) ENGINE=InnoDB$$
ALTER TABLE Payments ADD ShiftId int NULL, ADD CONSTRAINT FK_Payments_Shift FOREIGN KEY(ShiftId) REFERENCES CashShifts(Id) ON DELETE RESTRICT$$
CREATE TABLE CashMovements (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, ShiftId int NOT NULL, Type varchar(5) NOT NULL, Amount decimal(18,0) NOT NULL,
 Reason varchar(500) NOT NULL, CreatedAt datetime(6) NOT NULL, CreatedById varchar(255) NOT NULL,
 FOREIGN KEY(ShiftId) REFERENCES CashShifts(Id) ON DELETE RESTRICT,
 FOREIGN KEY(CreatedById) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT
) ENGINE=InnoDB$$
CREATE TABLE Ingredients (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, Name varchar(100) NOT NULL, Unit varchar(20) NOT NULL,
 StockQuantity decimal(18,3) NOT NULL DEFAULT 0, ReorderLevel decimal(18,3) NOT NULL DEFAULT 0,
 IsActive tinyint(1) NOT NULL DEFAULT 1, Version bigint NOT NULL DEFAULT 1
) ENGINE=InnoDB$$
CREATE TABLE RecipeLines (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, ProductId int NOT NULL, IngredientId int NOT NULL, Quantity decimal(18,3) NOT NULL,
 UNIQUE KEY UX_Recipe_Ingredient(ProductId,IngredientId),
 FOREIGN KEY(ProductId) REFERENCES Products(Id) ON DELETE RESTRICT,
 FOREIGN KEY(IngredientId) REFERENCES Ingredients(Id) ON DELETE RESTRICT
) ENGINE=InnoDB$$
CREATE TABLE GoodsReceipts (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, Code varchar(30) NOT NULL UNIQUE, Status varchar(10) NOT NULL DEFAULT 'Draft', Note varchar(500),
 CreatedAt datetime(6) NOT NULL, CreatedById varchar(255) NOT NULL, ConfirmedAt datetime(6), ConfirmedById varchar(255), Version bigint NOT NULL DEFAULT 1,
 FOREIGN KEY(CreatedById) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT,
 FOREIGN KEY(ConfirmedById) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT
) ENGINE=InnoDB$$
CREATE TABLE GoodsReceiptItems (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, GoodsReceiptId int NOT NULL, IngredientId int NOT NULL, Quantity decimal(18,3) NOT NULL, UnitCost decimal(18,0) NOT NULL DEFAULT 0,
 UNIQUE KEY UX_Receipt_Ingredient(GoodsReceiptId,IngredientId),
 FOREIGN KEY(GoodsReceiptId) REFERENCES GoodsReceipts(Id) ON DELETE RESTRICT,
 FOREIGN KEY(IngredientId) REFERENCES Ingredients(Id) ON DELETE RESTRICT
) ENGINE=InnoDB$$
CREATE TABLE Stocktakes (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, Code varchar(30) NOT NULL UNIQUE, Status varchar(10) NOT NULL DEFAULT 'Draft', Note varchar(500),
 CreatedAt datetime(6) NOT NULL, CreatedById varchar(255) NOT NULL, ConfirmedAt datetime(6), ConfirmedById varchar(255), Version bigint NOT NULL DEFAULT 1,
 FOREIGN KEY(CreatedById) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT,
 FOREIGN KEY(ConfirmedById) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT
) ENGINE=InnoDB$$
CREATE TABLE StocktakeItems (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, StocktakeId int NOT NULL, IngredientId int NOT NULL,
 ExpectedQuantity decimal(18,3) NOT NULL, CountedQuantity decimal(18,3) NOT NULL, IngredientVersion bigint NOT NULL,
 UNIQUE KEY UX_Stocktake_Ingredient(StocktakeId,IngredientId),
 FOREIGN KEY(StocktakeId) REFERENCES Stocktakes(Id) ON DELETE RESTRICT,
 FOREIGN KEY(IngredientId) REFERENCES Ingredients(Id) ON DELETE RESTRICT
) ENGINE=InnoDB$$
CREATE TABLE StockMovements (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, IngredientId int NOT NULL, DeltaQuantity decimal(18,3) NOT NULL, BalanceAfter decimal(18,3) NOT NULL,
 Type varchar(20) NOT NULL, ReferenceCode varchar(30) NOT NULL, CreatedAt datetime(6) NOT NULL, CreatedById varchar(255) NOT NULL,
 KEY IX_Movements_Ingredient_Date(IngredientId,CreatedAt),
 FOREIGN KEY(IngredientId) REFERENCES Ingredients(Id) ON DELETE RESTRICT,
 FOREIGN KEY(CreatedById) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT
) ENGINE=InnoDB$$
CREATE TABLE ShopSettings (Id int NOT NULL PRIMARY KEY, BankName varchar(100) NOT NULL DEFAULT '', AccountNumber varchar(50) NOT NULL DEFAULT '', AccountName varchar(100) NOT NULL DEFAULT '', QrImagePath varchar(255)) ENGINE=InnoDB$$
DROP TRIGGER IF EXISTS trg_item_insert_validate$$
DROP TRIGGER IF EXISTS trg_item_update_validate$$
CREATE TRIGGER trg_item_insert_validate BEFORE INSERT ON OrderItems
FOR EACH ROW BEGIN IF NEW.Quantity NOT BETWEEN 1 AND 99 OR NEW.UnitPriceSnapshot<=0 OR NEW.PreparationStatus NOT IN ('Draft','Pending','Preparing','Done','Delivered') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='ORDER_ITEM_INVALID'; END IF; END$$
CREATE TRIGGER trg_item_update_validate BEFORE UPDATE ON OrderItems
FOR EACH ROW BEGIN IF NEW.Quantity NOT BETWEEN 1 AND 99 OR NEW.UnitPriceSnapshot<=0 OR NEW.PreparationStatus NOT IN ('Draft','Pending','Preparing','Done','Delivered') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='ORDER_ITEM_INVALID'; END IF; END$$
CREATE TRIGGER trg_ingredient_insert_validate BEFORE INSERT ON Ingredients
FOR EACH ROW BEGIN IF NEW.StockQuantity<0 OR NEW.ReorderLevel<0 OR NEW.Version<1 OR CHAR_LENGTH(TRIM(NEW.Name))=0 OR CHAR_LENGTH(TRIM(NEW.Unit))=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='INGREDIENT_INVALID'; END IF; END$$
CREATE TRIGGER trg_ingredient_update_validate BEFORE UPDATE ON Ingredients
FOR EACH ROW BEGIN IF NEW.StockQuantity<0 OR NEW.ReorderLevel<0 OR NEW.Version<1 OR CHAR_LENGTH(TRIM(NEW.Name))=0 OR CHAR_LENGTH(TRIM(NEW.Unit))=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='INGREDIENT_INVALID'; END IF; END$$
CREATE TRIGGER trg_recipe_insert_validate BEFORE INSERT ON RecipeLines
FOR EACH ROW BEGIN IF NEW.Quantity<=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RECIPE_INVALID'; END IF; END$$
CREATE TRIGGER trg_recipe_update_validate BEFORE UPDATE ON RecipeLines
FOR EACH ROW BEGIN IF NEW.Quantity<=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RECIPE_INVALID'; END IF; END$$
CREATE TRIGGER trg_receipt_line_insert_validate BEFORE INSERT ON GoodsReceiptItems
FOR EACH ROW BEGIN IF NEW.Quantity<=0 OR NEW.UnitCost<0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RECEIPT_LINE_INVALID'; END IF; END$$
CREATE TRIGGER trg_receipt_line_update_validate BEFORE UPDATE ON GoodsReceiptItems
FOR EACH ROW BEGIN IF NEW.Quantity<=0 OR NEW.UnitCost<0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RECEIPT_LINE_INVALID'; END IF; END$$
CREATE TRIGGER trg_stocktake_line_insert_validate BEFORE INSERT ON StocktakeItems
FOR EACH ROW BEGIN IF NEW.ExpectedQuantity<0 OR NEW.CountedQuantity<0 OR NEW.IngredientVersion<1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='STOCKTAKE_LINE_INVALID'; END IF; END$$
CREATE TRIGGER trg_stocktake_line_update_validate BEFORE UPDATE ON StocktakeItems
FOR EACH ROW BEGIN IF NEW.ExpectedQuantity<0 OR NEW.CountedQuantity<0 OR NEW.IngredientVersion<1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='STOCKTAKE_LINE_INVALID'; END IF; END$$
CREATE TRIGGER trg_receipt_insert_validate BEFORE INSERT ON GoodsReceipts
FOR EACH ROW BEGIN IF NEW.Status NOT IN ('Draft','Confirmed') OR NEW.Version<1 OR (NEW.Status='Confirmed' AND (NEW.ConfirmedAt IS NULL OR NEW.ConfirmedById IS NULL)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RECEIPT_INVALID'; END IF; END$$
CREATE TRIGGER trg_receipt_update_validate BEFORE UPDATE ON GoodsReceipts
FOR EACH ROW BEGIN IF NEW.Status NOT IN ('Draft','Confirmed') OR NEW.Version<1 OR (NEW.Status='Confirmed' AND (NEW.ConfirmedAt IS NULL OR NEW.ConfirmedById IS NULL)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RECEIPT_INVALID'; END IF; END$$
CREATE TRIGGER trg_stocktake_insert_validate BEFORE INSERT ON Stocktakes
FOR EACH ROW BEGIN IF NEW.Status NOT IN ('Draft','Confirmed') OR NEW.Version<1 OR (NEW.Status='Confirmed' AND (NEW.ConfirmedAt IS NULL OR NEW.ConfirmedById IS NULL)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='STOCKTAKE_INVALID'; END IF; END$$
CREATE TRIGGER trg_stocktake_update_validate BEFORE UPDATE ON Stocktakes
FOR EACH ROW BEGIN IF NEW.Status NOT IN ('Draft','Confirmed') OR NEW.Version<1 OR (NEW.Status='Confirmed' AND (NEW.ConfirmedAt IS NULL OR NEW.ConfirmedById IS NULL)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='STOCKTAKE_INVALID'; END IF; END$$
CREATE TRIGGER trg_shift_insert_validate BEFORE INSERT ON CashShifts
FOR EACH ROW BEGIN IF NEW.OpeningCash<0 OR NEW.Version<1 OR NEW.Status NOT IN ('Open','Closed') OR (NEW.Status='Closed' AND (NEW.ClosedAt IS NULL OR NEW.ExpectedCash IS NULL OR NEW.CountedCash IS NULL OR NEW.Difference IS NULL OR NEW.CountedCash<0 OR NEW.Difference<>NEW.CountedCash-NEW.ExpectedCash)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='SHIFT_INVALID'; END IF; END$$
CREATE TRIGGER trg_shift_update_validate BEFORE UPDATE ON CashShifts
FOR EACH ROW BEGIN IF NEW.OpeningCash<0 OR NEW.Version<1 OR NEW.Status NOT IN ('Open','Closed') OR (NEW.Status='Closed' AND (NEW.ClosedAt IS NULL OR NEW.ExpectedCash IS NULL OR NEW.CountedCash IS NULL OR NEW.Difference IS NULL OR NEW.CountedCash<0 OR NEW.Difference<>NEW.CountedCash-NEW.ExpectedCash)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='SHIFT_INVALID'; END IF; END$$
CREATE TRIGGER trg_cash_movement_insert_validate BEFORE INSERT ON CashMovements
FOR EACH ROW BEGIN IF NEW.Type NOT IN ('In','Out') OR NEW.Amount<=0 OR CHAR_LENGTH(TRIM(NEW.Reason))=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='CASH_MOVEMENT_INVALID'; END IF; END$$
CREATE TRIGGER trg_cash_movement_update_validate BEFORE UPDATE ON CashMovements
FOR EACH ROW BEGIN IF NEW.Type NOT IN ('In','Out') OR NEW.Amount<=0 OR CHAR_LENGTH(TRIM(NEW.Reason))=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='CASH_MOVEMENT_INVALID'; END IF; END$$
CREATE TRIGGER trg_stock_movement_insert_validate BEFORE INSERT ON StockMovements
FOR EACH ROW BEGIN IF NEW.BalanceAfter<0 OR NEW.Type NOT IN ('Receipt','Sale','Stocktake') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='STOCK_MOVEMENT_INVALID'; END IF; END$$
CREATE TRIGGER trg_stock_movement_update_validate BEFORE UPDATE ON StockMovements
FOR EACH ROW BEGIN IF NEW.BalanceAfter<0 OR NEW.Type NOT IN ('Receipt','Sale','Stocktake') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='STOCK_MOVEMENT_INVALID'; END IF; END$$

-- Existing pending/done items predate inventory accounting; preserve their history.
UPDATE OrderItems SET SentAt=CreatedAt, StockDeducted=1 WHERE PreparationStatus IN ('Pending','Done')$$
UPDATE OrderItems SET PreparationStatus='Delivered',CompletedAt=CreatedAt,DeliveredAt=CreatedAt WHERE PreparationStatus='Done'$$
UPDATE Orders SET Version=Version+1 WHERE Status='Open'$$
INSERT INTO Areas(Name) VALUES('Tầng trệt')$$
UPDATE CafeTables SET AreaId=(SELECT MIN(Id) FROM Areas) WHERE AreaId IS NULL$$
INSERT INTO AspNetRoles(Id,Name,NormalizedName,ConcurrencyStamp) VALUES
 ('role-cashier','Cashier','CASHIER',UUID()),('role-server','Server','SERVER',UUID()),('role-barista','Barista','BARISTA',UUID())$$
INSERT INTO Categories(Name) VALUES('Món thêm')$$
INSERT INTO Products(CategoryId,Name,Price,RequiresPreparation) SELECT Id,'Sữa đặc',5000,0 FROM Categories WHERE Name='Món thêm' LIMIT 1$$
INSERT INTO Products(CategoryId,Name,Price,RequiresPreparation) SELECT Id,'Trân châu',10000,0 FROM Categories WHERE Name='Món thêm' LIMIT 1$$
INSERT INTO Products(CategoryId,Name,Price,RequiresPreparation) SELECT Id,'Khăn lạnh',2000,0 FROM Categories WHERE Name='Món thêm' LIMIT 1$$
INSERT INTO ShopSettings(Id) VALUES(1)$$
INSERT INTO SchemaUpdates(Name,AppliedAt) VALUES('RegisteredFeaturesV1',UTC_TIMESTAMP(6))$$
DELIMITER ;
