-- MySQL 8.0.13 accepts but does not enforce CHECK constraints.
-- Run once after 01_create_coffee_shop.sql; additive triggers only, no DROP.
DELIMITER $$
USE coffee_shop$$
CREATE TRIGGER trg_category_insert_validate BEFORE INSERT ON Categories
FOR EACH ROW
BEGIN
    IF CHAR_LENGTH(TRIM(NEW.Name)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CATEGORY_NAME_INVALID';
    END IF;
END$$

CREATE TRIGGER trg_category_update_validate BEFORE UPDATE ON Categories
FOR EACH ROW
BEGIN
    IF CHAR_LENGTH(TRIM(NEW.Name)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CATEGORY_NAME_INVALID';
    END IF;
END$$

CREATE TRIGGER trg_product_insert_validate BEFORE INSERT ON Products
FOR EACH ROW
BEGIN
    IF NEW.Price <= 0 OR CHAR_LENGTH(TRIM(NEW.Name)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PRODUCT_INVALID';
    END IF;
END$$

CREATE TRIGGER trg_product_update_validate BEFORE UPDATE ON Products
FOR EACH ROW
BEGIN
    IF NEW.Price <= 0 OR CHAR_LENGTH(TRIM(NEW.Name)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PRODUCT_INVALID';
    END IF;
END$$

CREATE TRIGGER trg_table_insert_validate BEFORE INSERT ON CafeTables
FOR EACH ROW
BEGIN
    IF CHAR_LENGTH(TRIM(NEW.Name)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TABLE_NAME_INVALID';
    END IF;
END$$

CREATE TRIGGER trg_table_update_validate BEFORE UPDATE ON CafeTables
FOR EACH ROW
BEGIN
    IF CHAR_LENGTH(TRIM(NEW.Name)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'TABLE_NAME_INVALID';
    END IF;
END$$

CREATE TRIGGER trg_order_insert_validate BEFORE INSERT ON Orders
FOR EACH ROW
BEGIN
    IF NEW.OrderType NOT IN ('DineIn','Takeaway') OR NEW.Status NOT IN ('Open','Paid','Cancelled') OR NEW.Version <= 0
      OR (NEW.OrderType='DineIn' AND NEW.TableId IS NULL)
      OR (NEW.OrderType='Takeaway' AND NEW.TableId IS NOT NULL)
      OR (NEW.Status='Cancelled' AND (NEW.CancelledAt IS NULL OR NEW.CancelledById IS NULL OR NEW.CancelReason IS NULL OR CHAR_LENGTH(TRIM(NEW.CancelReason))=0))
      OR (NEW.Status IN ('Open','Paid') AND (NEW.CancelledAt IS NOT NULL OR NEW.CancelledById IS NOT NULL OR NEW.CancelReason IS NOT NULL)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ORDER_INVALID';
    END IF;
END$$

CREATE TRIGGER trg_order_update_validate BEFORE UPDATE ON Orders
FOR EACH ROW
BEGIN
    IF NEW.OrderType NOT IN ('DineIn','Takeaway') OR NEW.Status NOT IN ('Open','Paid','Cancelled') OR NEW.Version <= 0
      OR (NEW.OrderType='DineIn' AND NEW.TableId IS NULL)
      OR (NEW.OrderType='Takeaway' AND NEW.TableId IS NOT NULL)
      OR (NEW.Status='Cancelled' AND (NEW.CancelledAt IS NULL OR NEW.CancelledById IS NULL OR NEW.CancelReason IS NULL OR CHAR_LENGTH(TRIM(NEW.CancelReason))=0))
      OR (NEW.Status IN ('Open','Paid') AND (NEW.CancelledAt IS NOT NULL OR NEW.CancelledById IS NOT NULL OR NEW.CancelReason IS NOT NULL)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ORDER_INVALID';
    END IF;
END$$

CREATE TRIGGER trg_item_insert_validate BEFORE INSERT ON OrderItems
FOR EACH ROW
BEGIN
    IF NEW.Quantity NOT BETWEEN 1 AND 99 OR NEW.UnitPriceSnapshot <= 0 OR NEW.PreparationStatus NOT IN ('Pending','Done') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ORDER_ITEM_INVALID';
    END IF;
END$$

CREATE TRIGGER trg_item_update_validate BEFORE UPDATE ON OrderItems
FOR EACH ROW
BEGIN
    IF NEW.Quantity NOT BETWEEN 1 AND 99 OR NEW.UnitPriceSnapshot <= 0 OR NEW.PreparationStatus NOT IN ('Pending','Done') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ORDER_ITEM_INVALID';
    END IF;
END$$

CREATE TRIGGER trg_payment_insert_validate BEFORE INSERT ON Payments
FOR EACH ROW
BEGIN
    IF NEW.Amount <= 0 OR NEW.Method NOT IN ('Cash','BankTransfer')
      OR (NEW.Method='Cash' AND (NEW.CashReceived IS NULL OR NEW.ChangeAmount IS NULL OR NEW.CashReceived < NEW.Amount OR NEW.ChangeAmount <> NEW.CashReceived-NEW.Amount))
      OR (NEW.Method='BankTransfer' AND (NEW.CashReceived IS NOT NULL OR NEW.ChangeAmount IS NOT NULL)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PAYMENT_INVALID';
    END IF;
END$$

CREATE TRIGGER trg_payment_update_validate BEFORE UPDATE ON Payments
FOR EACH ROW
BEGIN
    IF NEW.Amount <= 0 OR NEW.Method NOT IN ('Cash','BankTransfer')
      OR (NEW.Method='Cash' AND (NEW.CashReceived IS NULL OR NEW.ChangeAmount IS NULL OR NEW.CashReceived < NEW.Amount OR NEW.ChangeAmount <> NEW.CashReceived-NEW.Amount))
      OR (NEW.Method='BankTransfer' AND (NEW.CashReceived IS NOT NULL OR NEW.ChangeAmount IS NOT NULL)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PAYMENT_INVALID';
    END IF;
END$$

DELIMITER ;
