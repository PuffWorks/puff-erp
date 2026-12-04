-- Explicit business deadlines, recipient mappings, stable inventory recovery and operations.
DROP PROCEDURE IF EXISTS notification_completion_columns;
DELIMITER $$
CREATE PROCEDURE notification_completion_columns()
BEGIN
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_monitors' AND column_name='recovery_minutes') THEN
  ALTER TABLE notification_monitors ADD recovery_minutes INT NOT NULL DEFAULT 0, ADD recovery_threshold DECIMAL(18,4) NULL, ADD cc_user_ids JSON NULL;
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_alerts' AND column_name='recovery_since') THEN
  ALTER TABLE notification_alerts ADD recovery_since DATETIME(3) NULL;
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_alerts' AND column_name='recovery_observed_at') THEN
  ALTER TABLE notification_alerts ADD recovery_observed_at DATETIME(3) NULL;
 END IF;
END$$
DELIMITER ;
CALL notification_completion_columns();
DROP PROCEDURE notification_completion_columns;
CREATE TABLE IF NOT EXISTS notification_responsibilities (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, kind VARCHAR(32) NOT NULL, scope_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 user_ids JSON NOT NULL, enabled TINYINT NOT NULL DEFAULT 1, version BIGINT UNSIGNED NOT NULL DEFAULT 1,
 updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3), UNIQUE KEY uk_notification_responsibility(kind,scope_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS notification_deadlines (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, kind VARCHAR(32) NOT NULL, source_id BIGINT UNSIGNED NOT NULL,
 due_at DATETIME(3) NULL, enabled TINYINT NOT NULL DEFAULT 1, version BIGINT UNSIGNED NOT NULL DEFAULT 1,
 status VARCHAR(32) NOT NULL DEFAULT 'active', note VARCHAR(500) NOT NULL DEFAULT '', created_by BIGINT UNSIGNED NOT NULL,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3), updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 UNIQUE KEY uk_notification_deadline(kind,source_id), KEY idx_notification_deadline_due(status,due_at,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS notification_operations (
 id BIGINT UNSIGNED PRIMARY KEY, admin_user_ids JSON NULL, archive_days INT NOT NULL DEFAULT 180,
 archive_enabled TINYINT NOT NULL DEFAULT 0, updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT IGNORE INTO notification_operations(id) VALUES(1);
CREATE TABLE IF NOT EXISTS notification_issues (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, issue_key VARCHAR(190) NOT NULL, category VARCHAR(32) NOT NULL,
 source_id BIGINT UNSIGNED NOT NULL DEFAULT 0, reason VARCHAR(500) NOT NULL, status VARCHAR(32) NOT NULL DEFAULT 'open',
 notified_at DATETIME(3) NULL, created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3), updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 UNIQUE KEY uk_notification_issue(issue_key), KEY idx_notification_issue_status(status,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS notification_archives (
 event_id BIGINT UNSIGNED PRIMARY KEY, payload LONGTEXT NOT NULL, created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT IGNORE INTO notification_rules(code,name) VALUES('sales.due','订单交付临期'),('shipment.due','发货临期'),('invoice.due','开票临期'),('reconciliation.due','对账临期'),('approval.delegate','委托审批待办');
