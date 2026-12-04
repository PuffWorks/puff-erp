-- Optional replenishment target and explicit supervisor escalation. No default broadcasts.
DROP PROCEDURE IF EXISTS notification_add_stock_options;
DELIMITER $$
CREATE PROCEDURE notification_add_stock_options()
BEGIN
 IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_monitors' AND column_name='escalation_user_id') THEN
  ALTER TABLE notification_monitors ADD COLUMN escalation_user_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
   ADD COLUMN escalation_hours INT NOT NULL DEFAULT 0,
   ADD COLUMN replenishment_target DECIMAL(18,4) NULL;
 END IF;
END$$
DELIMITER ;
CALL notification_add_stock_options();
DROP PROCEDURE notification_add_stock_options;
INSERT IGNORE INTO notification_rules(code,name) VALUES('inventory.escalated','库存持续不足升级');
