-- Transactional outbox. Triggers record state changes in the business transaction.
-- Install AFTER 095. No historical rows are backfilled or broadcast.
CREATE TABLE IF NOT EXISTS notification_changes (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, kind VARCHAR(64) NOT NULL,
 source_id BIGINT UNSIGNED NOT NULL, state VARCHAR(500) NOT NULL,
 processed_at DATETIME(3) NULL, reason VARCHAR(500) NOT NULL DEFAULT '',
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3), KEY idx_notification_change_queue(processed_at,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TRIGGER IF EXISTS notification_sales_insert;
DELIMITER $$
CREATE TRIGGER notification_sales_insert AFTER INSERT ON sales_orders FOR EACH ROW
BEGIN
 INSERT INTO notification_changes(kind,source_id,state) VALUES('sales',NEW.id,CONCAT_WS('|',NEW.status,NEW.shortage_status,NEW.outbound_status,NEW.invoice_status));
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS notification_sales_update;
DELIMITER $$
CREATE TRIGGER notification_sales_update AFTER UPDATE ON sales_orders FOR EACH ROW
BEGIN
 IF NOT (CONCAT_WS('|',OLD.status,OLD.shortage_status,OLD.outbound_status,OLD.invoice_status) <=> CONCAT_WS('|',NEW.status,NEW.shortage_status,NEW.outbound_status,NEW.invoice_status)) OR NOT (OLD.deleted_at <=> NEW.deleted_at) THEN
 INSERT INTO notification_changes(kind,source_id,state) VALUES('sales',NEW.id,CONCAT_WS('|',NEW.status,NEW.shortage_status,NEW.outbound_status,NEW.invoice_status));
 END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS notification_shipment_insert;
DELIMITER $$
CREATE TRIGGER notification_shipment_insert AFTER INSERT ON inventory_outbound_orders FOR EACH ROW
BEGIN
 INSERT INTO notification_changes(kind,source_id,state) VALUES('shipment',NEW.id,CONCAT_WS('|',NEW.status));
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS notification_shipment_update;
DELIMITER $$
CREATE TRIGGER notification_shipment_update AFTER UPDATE ON inventory_outbound_orders FOR EACH ROW
BEGIN
 IF NOT (CONCAT_WS('|',OLD.status) <=> CONCAT_WS('|',NEW.status)) OR NOT (OLD.deleted_at <=> NEW.deleted_at) THEN
 INSERT INTO notification_changes(kind,source_id,state) VALUES('shipment',NEW.id,CONCAT_WS('|',NEW.status));
 END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS notification_invoice_insert;
DELIMITER $$
CREATE TRIGGER notification_invoice_insert AFTER INSERT ON finance_invoices FOR EACH ROW
BEGIN
 INSERT INTO notification_changes(kind,source_id,state) VALUES('invoice',NEW.id,CONCAT_WS('|',NEW.status));
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS notification_invoice_update;
DELIMITER $$
CREATE TRIGGER notification_invoice_update AFTER UPDATE ON finance_invoices FOR EACH ROW
BEGIN
 IF NOT (CONCAT_WS('|',OLD.status) <=> CONCAT_WS('|',NEW.status)) OR NOT (OLD.deleted_at <=> NEW.deleted_at) THEN
 INSERT INTO notification_changes(kind,source_id,state) VALUES('invoice',NEW.id,CONCAT_WS('|',NEW.status));
 END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS notification_payment_insert;
DELIMITER $$
CREATE TRIGGER notification_payment_insert AFTER INSERT ON payments FOR EACH ROW
BEGIN
 INSERT INTO notification_changes(kind,source_id,state) VALUES('payment',NEW.id,CONCAT_WS('|',NEW.status));
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS notification_payment_update;
DELIMITER $$
CREATE TRIGGER notification_payment_update AFTER UPDATE ON payments FOR EACH ROW
BEGIN
 IF NOT (CONCAT_WS('|',OLD.status) <=> CONCAT_WS('|',NEW.status)) OR NOT (OLD.deleted_at <=> NEW.deleted_at) THEN
 INSERT INTO notification_changes(kind,source_id,state) VALUES('payment',NEW.id,CONCAT_WS('|',NEW.status));
 END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS notification_reconciliation_insert;
DELIMITER $$
CREATE TRIGGER notification_reconciliation_insert AFTER INSERT ON finance_reconciliation_sheets FOR EACH ROW
BEGIN
 INSERT INTO notification_changes(kind,source_id,state) VALUES('reconciliation',NEW.id,CONCAT_WS('|',NEW.status));
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS notification_reconciliation_update;
DELIMITER $$
CREATE TRIGGER notification_reconciliation_update AFTER UPDATE ON finance_reconciliation_sheets FOR EACH ROW
BEGIN
 IF NOT (CONCAT_WS('|',OLD.status) <=> CONCAT_WS('|',NEW.status)) OR NOT (OLD.deleted_at <=> NEW.deleted_at) THEN
 INSERT INTO notification_changes(kind,source_id,state) VALUES('reconciliation',NEW.id,CONCAT_WS('|',NEW.status));
 END IF;
END$$
DELIMITER ;
