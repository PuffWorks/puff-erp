-- Plan compliance: additive schema, no historical broadcasts.
DROP PROCEDURE IF EXISTS notification_plan_columns;
DELIMITER $$
CREATE PROCEDURE notification_plan_columns()
BEGIN
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_events' AND column_name='confirm_due_at') THEN
  ALTER TABLE notification_events ADD COLUMN confirm_due_at DATETIME(3) NULL;
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_events' AND column_name='confirm_reminder_minutes') THEN
  ALTER TABLE notification_events ADD COLUMN confirm_reminder_minutes INT NOT NULL DEFAULT 0;
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_events' AND column_name='priority') THEN
  ALTER TABLE notification_events ADD COLUMN priority VARCHAR(16) NOT NULL DEFAULT 'normal';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_deliveries' AND column_name='recipient_reasons') THEN
  ALTER TABLE notification_deliveries ADD COLUMN recipient_reasons TEXT NULL;
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_bindings' AND column_name='validation_status') THEN
  ALTER TABLE notification_bindings ADD COLUMN validation_status VARCHAR(32) NOT NULL DEFAULT 'pending';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_bindings' AND column_name='validation_detail') THEN
  ALTER TABLE notification_bindings ADD COLUMN validation_detail VARCHAR(500) NOT NULL DEFAULT '';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_bindings' AND column_name='checked_at') THEN
  ALTER TABLE notification_bindings ADD COLUMN checked_at DATETIME(3) NULL;
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_rules' AND column_name='priority') THEN
  ALTER TABLE notification_rules ADD COLUMN priority VARCHAR(16) NOT NULL DEFAULT 'normal';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_rules' AND column_name='scope_kind') THEN
  ALTER TABLE notification_rules ADD COLUMN scope_kind VARCHAR(16) NOT NULL DEFAULT 'all';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_rules' AND column_name='scope_ids') THEN
  ALTER TABLE notification_rules ADD COLUMN scope_ids JSON NULL;
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_rules' AND column_name='receiver_mode') THEN
  ALTER TABLE notification_rules ADD COLUMN receiver_mode VARCHAR(16) NOT NULL DEFAULT 'business';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_rules' AND column_name='extra_user_ids') THEN
  ALTER TABLE notification_rules ADD COLUMN extra_user_ids JSON NULL;
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_monitors' AND column_name='enable_mode') THEN
  ALTER TABLE notification_monitors ADD COLUMN enable_mode VARCHAR(16) NOT NULL DEFAULT 'explicit';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_alerts' AND column_name='assignee_id') THEN
  ALTER TABLE notification_alerts ADD COLUMN assignee_id BIGINT UNSIGNED NOT NULL DEFAULT 0;
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_alerts' AND column_name='process_state') THEN
  ALTER TABLE notification_alerts ADD COLUMN process_state VARCHAR(16) NOT NULL DEFAULT 'pending';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_alerts' AND column_name='expected_restock_at') THEN
  ALTER TABLE notification_alerts ADD COLUMN expected_restock_at DATETIME(3) NULL;
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_alerts' AND column_name='related_kind') THEN
  ALTER TABLE notification_alerts ADD COLUMN related_kind VARCHAR(32) NOT NULL DEFAULT '';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_alerts' AND column_name='related_id') THEN
  ALTER TABLE notification_alerts ADD COLUMN related_id BIGINT UNSIGNED NOT NULL DEFAULT 0;
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_alerts' AND column_name='process_version') THEN
  ALTER TABLE notification_alerts ADD COLUMN process_version BIGINT UNSIGNED NOT NULL DEFAULT 1;
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_alerts' AND column_name='observed_at') THEN
  ALTER TABLE notification_alerts ADD COLUMN observed_at DATETIME(3) NULL;
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_alerts' AND column_name='transit_known') THEN
  ALTER TABLE notification_alerts ADD COLUMN transit_known TINYINT NOT NULL DEFAULT 0;
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_changes' AND column_name='previous_state') THEN
 ALTER TABLE notification_changes ADD COLUMN previous_state VARCHAR(500) NOT NULL DEFAULT '';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_deliveries' AND column_name='merge_key') THEN
 ALTER TABLE notification_deliveries ADD COLUMN merge_key VARCHAR(190) NULL, ADD UNIQUE KEY uk_notification_merged_result(recipient_id,merge_key);
 END IF;
END$$
DELIMITER ;
CALL notification_plan_columns();
DROP PROCEDURE notification_plan_columns;
CREATE TABLE IF NOT EXISTS notification_sku_defaults (sku_id BIGINT UNSIGNED PRIMARY KEY, enabled TINYINT NOT NULL DEFAULT 1, threshold DECIMAL(18,4) NULL, owner_id BIGINT UNSIGNED NOT NULL DEFAULT 0, replenishment_target DECIMAL(18,4) NULL, version BIGINT UNSIGNED NOT NULL DEFAULT 1, updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT IGNORE INTO permissions(parent_id,code,name,permission_type,module,path,method,sort,status) VALUES(0,'notification:channel','渠道配置','button','notification','','',998,'active');
INSERT IGNORE INTO permissions(parent_id,code,name,permission_type,module,path,method,sort,status) VALUES(0,'notification:binding','员工绑定维护','button','notification','','',998,'active');
INSERT IGNORE INTO permissions(parent_id,code,name,permission_type,module,path,method,sort,status) VALUES(0,'notification:rule','规则与负责人配置','button','notification','','',998,'active');
INSERT IGNORE INTO permissions(parent_id,code,name,permission_type,module,path,method,sort,status) VALUES(0,'notification:inventory','库存监控维护','button','notification','','',998,'active');
INSERT IGNORE INTO permissions(parent_id,code,name,permission_type,module,path,method,sort,status) VALUES(0,'notification:cc','抄送与主管升级配置','button','notification','','',998,'active');
INSERT IGNORE INTO permissions(parent_id,code,name,permission_type,module,path,method,sort,status) VALUES(0,'notification:send_bulk','员工群发','button','notification','','',998,'active');
INSERT IGNORE INTO permissions(parent_id,code,name,permission_type,module,path,method,sort,status) VALUES(0,'notification:logs','全局发送日志查看','button','notification','','',998,'active');
INSERT IGNORE INTO permissions(parent_id,code,name,permission_type,module,path,method,sort,status) VALUES(0,'notification:operations','运行与归档管理','button','notification','','',998,'active');
CREATE TABLE IF NOT EXISTS notification_permission_migrations (code VARCHAR(64) PRIMARY KEY, applied_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT IGNORE INTO role_permissions(role_id,permission_id) SELECT rp.role_id,p.id FROM role_permissions rp JOIN permissions old ON old.id=rp.permission_id CROSS JOIN permissions p WHERE NOT EXISTS(SELECT 1 FROM notification_permission_migrations WHERE code='102_actions') AND ((old.code='notification:manage' AND p.code IN ('notification:channel','notification:binding','notification:rule','notification:inventory','notification:cc','notification:logs','notification:operations')) OR (old.code='notification:send' AND p.code='notification:send_bulk'));
INSERT IGNORE INTO notification_permission_migrations(code) VALUES('102_actions');

DROP TRIGGER IF EXISTS notification_sales_update;
DELIMITER $$
CREATE TRIGGER notification_sales_update AFTER UPDATE ON sales_orders FOR EACH ROW
BEGIN
 IF NOT (CONCAT_WS('|',OLD.status,OLD.shortage_status,OLD.outbound_status,OLD.invoice_status) <=> CONCAT_WS('|',NEW.status,NEW.shortage_status,NEW.outbound_status,NEW.invoice_status)) OR NOT (OLD.deleted_at <=> NEW.deleted_at) THEN
 INSERT INTO notification_changes(kind,source_id,state,previous_state) VALUES('sales',NEW.id,CONCAT_WS('|',NEW.status,NEW.shortage_status,NEW.outbound_status,NEW.invoice_status),CONCAT_WS('|',OLD.status,OLD.shortage_status,OLD.outbound_status,OLD.invoice_status));
 END IF;
END$$
DELIMITER ;
