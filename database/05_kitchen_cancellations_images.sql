DELIMITER $$
ALTER TABLE Products ADD ImagePath varchar(255) NULL$$
CREATE TABLE CancellationRequests (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, Code varchar(30) NOT NULL UNIQUE, OrderId int NOT NULL,
 OrderCode varchar(30) NOT NULL, TableName varchar(50) NOT NULL, Type varchar(10) NOT NULL,
 Status varchar(10) NOT NULL DEFAULT 'Pending', Reason varchar(500) NOT NULL,
 RequestedById varchar(255) NOT NULL, RequestedByName varchar(100) NOT NULL, CreatedAt datetime(6) NOT NULL,
 ReviewedById varchar(255) NULL, ReviewedByName varchar(100) NULL, ReviewedAt datetime(6) NULL, ReviewReason varchar(500) NULL,
 Version bigint NOT NULL DEFAULT 1,
 FOREIGN KEY(OrderId) REFERENCES Orders(Id) ON DELETE RESTRICT,
 FOREIGN KEY(RequestedById) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT,
 FOREIGN KEY(ReviewedById) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT
) ENGINE=InnoDB$$
CREATE TABLE CancellationRequestItems (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, CancellationRequestId int NOT NULL, OrderItemId int NOT NULL,
 ProductName varchar(100) NOT NULL, Quantity int NOT NULL, UnitPrice decimal(18,0) NOT NULL, PreparationStatus varchar(10) NOT NULL,
 IsPending tinyint(1) NOT NULL DEFAULT 1, StockReturned tinyint(1) NOT NULL DEFAULT 0,
 PendingItemId int GENERATED ALWAYS AS(CASE WHEN IsPending=1 THEN OrderItemId ELSE NULL END) STORED,
 UNIQUE KEY UX_Cancel_PendingItem(PendingItemId),
 FOREIGN KEY(CancellationRequestId) REFERENCES CancellationRequests(Id) ON DELETE RESTRICT,
 FOREIGN KEY(OrderItemId) REFERENCES OrderItems(Id) ON DELETE RESTRICT
) ENGINE=InnoDB$$
CREATE TABLE OrderNotifications (
 Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, CancellationRequestId int NOT NULL, OrderId int NOT NULL,
 Audience varchar(20) NOT NULL, RecipientUserId varchar(255) NULL, Title varchar(150) NOT NULL, Body varchar(1200) NOT NULL,
 CreatedAt datetime(6) NOT NULL,
 FOREIGN KEY(CancellationRequestId) REFERENCES CancellationRequests(Id) ON DELETE RESTRICT,
 FOREIGN KEY(OrderId) REFERENCES Orders(Id) ON DELETE RESTRICT,
 FOREIGN KEY(RecipientUserId) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT
) ENGINE=InnoDB$$
CREATE TABLE NotificationReads (
 NotificationId int NOT NULL, UserId varchar(255) NOT NULL, ReadAt datetime(6) NOT NULL, PRIMARY KEY(NotificationId,UserId),
 FOREIGN KEY(NotificationId) REFERENCES OrderNotifications(Id) ON DELETE RESTRICT,
 FOREIGN KEY(UserId) REFERENCES AspNetUsers(Id) ON DELETE RESTRICT
) ENGINE=InnoDB$$
CREATE TRIGGER trg_cancel_request_insert BEFORE INSERT ON CancellationRequests FOR EACH ROW BEGIN
 IF NEW.Type NOT IN ('Items','Order') OR NEW.Status<>'Pending' OR CHAR_LENGTH(TRIM(NEW.Reason))=0 OR NEW.Version<1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='CANCELLATION_REQUEST_INVALID'; END IF; END$$
CREATE TRIGGER trg_cancel_request_update BEFORE UPDATE ON CancellationRequests FOR EACH ROW BEGIN
 IF NEW.Type NOT IN ('Items','Order') OR NEW.Status NOT IN ('Pending','Approved','Rejected') OR CHAR_LENGTH(TRIM(NEW.Reason))=0 OR NEW.Version<1
 OR (NEW.Status<>'Pending' AND (NEW.ReviewedAt IS NULL OR NEW.ReviewedById IS NULL OR NEW.ReviewReason IS NULL OR CHAR_LENGTH(TRIM(NEW.ReviewReason))=0))
 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='CANCELLATION_REQUEST_INVALID'; END IF; END$$
INSERT INTO SchemaUpdates(Name,AppliedAt) VALUES('KitchenCancellationsV1',UTC_TIMESTAMP(6))$$
DELIMITER ;
