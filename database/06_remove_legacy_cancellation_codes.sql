-- The manager-code workflow was replaced by kitchen approval requests.
-- Back up an existing database before applying upgrades.
DELIMITER $$
DROP TABLE IF EXISTS CancellationCodes$$
INSERT INTO SchemaUpdates(Name,AppliedAt) VALUES('RemoveLegacyCancellationCodesV1',UTC_TIMESTAMP(6))$$
DELIMITER ;
