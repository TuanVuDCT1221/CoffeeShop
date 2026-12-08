-- Additive upgrade. Historical inventory records remain intact.
DELIMITER $$
ALTER TABLE Ingredients ADD IsTracked tinyint(1) NOT NULL DEFAULT 1$$
ALTER TABLE Orders ADD MergedIntoOrderId int NULL, ADD CONSTRAINT FK_Orders_MergedInto FOREIGN KEY(MergedIntoOrderId) REFERENCES Orders(Id) ON DELETE RESTRICT$$
ALTER TABLE OrderItems ADD CancelledAt datetime(6) NULL, ADD CancelledById varchar(255) NULL,
 ADD CancelReason varchar(500) NULL, ADD CancelledFromStatus varchar(10) NULL, ADD StockReturned tinyint(1) NOT NULL DEFAULT 0,
 ADD CONSTRAINT FK_Items_CancelledBy FOREIGN KEY(CancelledById) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT$$
CREATE TABLE OrderItemStocks (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, OrderItemId int NOT NULL, IngredientId int NOT NULL, Quantity decimal(18,3) NOT NULL,
 UNIQUE KEY UX_ItemStock_Ingredient(OrderItemId,IngredientId),
 FOREIGN KEY(OrderItemId) REFERENCES OrderItems(Id) ON DELETE RESTRICT,
 FOREIGN KEY(IngredientId) REFERENCES Ingredients(Id) ON DELETE RESTRICT
) ENGINE=InnoDB$$
CREATE TABLE CancellationCodes (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, OrderId int NOT NULL, OrderItemId int NOT NULL, ItemQuantity int NOT NULL,
 CodeHash varchar(64) NOT NULL UNIQUE, CreatedById varchar(255) NOT NULL, CreatedAt datetime(6) NOT NULL,
 ExpiresAt datetime(6) NOT NULL, UsedAt datetime(6) NULL, UsedById varchar(255) NULL,
 FOREIGN KEY(OrderId) REFERENCES Orders(Id) ON DELETE RESTRICT,
 FOREIGN KEY(OrderItemId) REFERENCES OrderItems(Id) ON DELETE RESTRICT,
 FOREIGN KEY(CreatedById) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT,
 FOREIGN KEY(UsedById) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT
) ENGINE=InnoDB$$
CREATE TABLE OrderOperations (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, SourceOrderId int NOT NULL, TargetOrderId int NOT NULL,
 Type varchar(10) NOT NULL, SourceTableName varchar(50) NOT NULL, TargetTableName varchar(50) NOT NULL,
 DetailsJson text NOT NULL, CreatedAt datetime(6) NOT NULL, CreatedById varchar(255) NOT NULL,
 FOREIGN KEY(SourceOrderId) REFERENCES Orders(Id) ON DELETE RESTRICT,
 FOREIGN KEY(TargetOrderId) REFERENCES Orders(Id) ON DELETE RESTRICT,
 FOREIGN KEY(CreatedById) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT
) ENGINE=InnoDB$$
DROP TRIGGER IF EXISTS trg_order_insert_validate$$
DROP TRIGGER IF EXISTS trg_order_update_validate$$
CREATE TRIGGER trg_order_insert_validate BEFORE INSERT ON Orders FOR EACH ROW BEGIN
 IF NEW.OrderType NOT IN ('DineIn','Takeaway') OR NEW.Status NOT IN ('Open','Paid','Cancelled','Merged') OR NEW.Version<=0
 OR (NEW.OrderType='DineIn' AND NEW.TableId IS NULL) OR (NEW.OrderType='Takeaway' AND NEW.TableId IS NOT NULL)
 OR (NEW.Status='Cancelled' AND (NEW.CancelledAt IS NULL OR NEW.CancelledById IS NULL OR NEW.CancelReason IS NULL OR CHAR_LENGTH(TRIM(NEW.CancelReason))=0))
 OR (NEW.Status<>'Cancelled' AND (NEW.CancelledAt IS NOT NULL OR NEW.CancelledById IS NOT NULL OR NEW.CancelReason IS NOT NULL))
 OR (NEW.Status='Merged' AND NEW.MergedIntoOrderId IS NULL) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='ORDER_INVALID'; END IF; END$$
CREATE TRIGGER trg_order_update_validate BEFORE UPDATE ON Orders FOR EACH ROW BEGIN
 IF NEW.OrderType NOT IN ('DineIn','Takeaway') OR NEW.Status NOT IN ('Open','Paid','Cancelled','Merged') OR NEW.Version<=0
 OR (NEW.OrderType='DineIn' AND NEW.TableId IS NULL) OR (NEW.OrderType='Takeaway' AND NEW.TableId IS NOT NULL)
 OR (NEW.Status='Cancelled' AND (NEW.CancelledAt IS NULL OR NEW.CancelledById IS NULL OR NEW.CancelReason IS NULL OR CHAR_LENGTH(TRIM(NEW.CancelReason))=0))
 OR (NEW.Status<>'Cancelled' AND (NEW.CancelledAt IS NOT NULL OR NEW.CancelledById IS NOT NULL OR NEW.CancelReason IS NOT NULL))
 OR (NEW.Status='Merged' AND NEW.MergedIntoOrderId IS NULL) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='ORDER_INVALID'; END IF; END$$
DROP TRIGGER IF EXISTS trg_item_insert_validate$$
DROP TRIGGER IF EXISTS trg_item_update_validate$$
CREATE TRIGGER trg_item_insert_validate BEFORE INSERT ON OrderItems FOR EACH ROW BEGIN
 IF NEW.Quantity NOT BETWEEN 1 AND 99 OR NEW.UnitPriceSnapshot<=0 OR NEW.PreparationStatus NOT IN ('Draft','Pending','Preparing','Done','Delivered','Cancelled')
 OR (NEW.PreparationStatus='Cancelled' AND (NEW.CancelledAt IS NULL OR NEW.CancelledById IS NULL OR NEW.CancelReason IS NULL OR CHAR_LENGTH(TRIM(NEW.CancelReason))=0))
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='ORDER_ITEM_INVALID'; END IF; END$$
CREATE TRIGGER trg_item_update_validate BEFORE UPDATE ON OrderItems FOR EACH ROW BEGIN
 IF NEW.Quantity NOT BETWEEN 1 AND 99 OR NEW.UnitPriceSnapshot<=0 OR NEW.PreparationStatus NOT IN ('Draft','Pending','Preparing','Done','Delivered','Cancelled')
 OR (NEW.PreparationStatus='Cancelled' AND (NEW.CancelledAt IS NULL OR NEW.CancelledById IS NULL OR NEW.CancelReason IS NULL OR CHAR_LENGTH(TRIM(NEW.CancelReason))=0))
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='ORDER_ITEM_INVALID'; END IF; END$$
CREATE TRIGGER trg_item_stock_insert_validate BEFORE INSERT ON OrderItemStocks FOR EACH ROW BEGIN
 IF NEW.Quantity<=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='ITEM_STOCK_INVALID'; END IF; END$$
CREATE TRIGGER trg_item_stock_update_validate BEFORE UPDATE ON OrderItemStocks FOR EACH ROW BEGIN
 IF NEW.Quantity<=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='ITEM_STOCK_INVALID'; END IF; END$$
DROP TRIGGER IF EXISTS trg_stock_movement_insert_validate$$
DROP TRIGGER IF EXISTS trg_stock_movement_update_validate$$
CREATE TRIGGER trg_stock_movement_insert_validate BEFORE INSERT ON StockMovements FOR EACH ROW BEGIN
 IF NEW.BalanceAfter<0 OR NEW.Type NOT IN ('Receipt','Sale','Stocktake','Return') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='STOCK_MOVEMENT_INVALID'; END IF; END$$
CREATE TRIGGER trg_stock_movement_update_validate BEFORE UPDATE ON StockMovements FOR EACH ROW BEGIN
 IF NEW.BalanceAfter<0 OR NEW.Type NOT IN ('Receipt','Sale','Stocktake','Return') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='STOCK_MOVEMENT_INVALID'; END IF; END$$
DELETE r FROM RecipeLines r JOIN Ingredients i ON i.Id=r.IngredientId WHERE i.Name IN ('Đá viên','Nước lọc pha chế')$$
UPDATE Ingredients SET IsTracked=0,IsActive=0,Version=Version+1 WHERE Name IN ('Đá viên','Nước lọc pha chế')$$
INSERT INTO SchemaUpdates(Name,AppliedAt) VALUES('OrderChangesV1',UTC_TIMESTAMP(6))$$
DELIMITER ;
