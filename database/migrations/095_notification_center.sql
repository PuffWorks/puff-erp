-- Notification center. All external delivery and automatic rules start disabled.
-- Apply to the selected database after 094. Existing business data is not broadcast.
CREATE TABLE IF NOT EXISTS notification_settings (
 id BIGINT UNSIGNED PRIMARY KEY, corp_id VARCHAR(128) NOT NULL DEFAULT '', agent_id BIGINT NOT NULL DEFAULT 0,
 secret_cipher TEXT NOT NULL, base_url VARCHAR(500) NOT NULL DEFAULT '',
 sending_enabled TINYINT NOT NULL DEFAULT 0, manual_enabled TINYINT NOT NULL DEFAULT 1,
 detection_enabled TINYINT NOT NULL DEFAULT 0, dispatch_after DATETIME(3) NULL, updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT IGNORE INTO notification_settings(id,secret_cipher) VALUES(1,'');
CREATE TABLE IF NOT EXISTS notification_bindings (
 user_id BIGINT UNSIGNED PRIMARY KEY, corp_id VARCHAR(128) NOT NULL, member_id VARCHAR(128) COLLATE utf8mb4_unicode_ci NOT NULL,
 enabled TINYINT NOT NULL DEFAULT 1, version BIGINT UNSIGNED NOT NULL DEFAULT 1,
 updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3), UNIQUE KEY uk_notification_member(corp_id,member_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS notification_rules (
 code VARCHAR(64) PRIMARY KEY, name VARCHAR(128) NOT NULL, enabled TINYINT NOT NULL DEFAULT 0,
 version BIGINT UNSIGNED NOT NULL DEFAULT 1, enabled_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 repeat_minutes INT NOT NULL DEFAULT 0, advance_hours INT NOT NULL DEFAULT 24,
 updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT IGNORE INTO notification_rules(code,name) VALUES
 ('approval.pending','审批待办与转交'),('approval.result','审批结果与撤回'),('approval.overdue','审批超时'),
 ('inventory.low','库存不足'),('inventory.recovered','库存恢复'),
 ('sales.status','订单状态'),('shipment.status','发货状态'),('invoice.status','开票状态'),
 ('payment.status','付款状态'),('payable.due','应付到期'),('reconciliation.status','对账状态');
CREATE TABLE IF NOT EXISTS notification_events (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, event_key VARCHAR(190) COLLATE utf8mb4_bin NOT NULL,
 kind VARCHAR(64) NOT NULL, source_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 rule_code VARCHAR(64) NOT NULL DEFAULT '', rule_version BIGINT UNSIGNED NOT NULL DEFAULT 0,
 title VARCHAR(200) NOT NULL, content VARCHAR(1000) NOT NULL DEFAULT '', route_path VARCHAR(255) NOT NULL DEFAULT '',
 expected_state VARCHAR(500) NOT NULL DEFAULT '', request_hash VARCHAR(64) NOT NULL DEFAULT '',
 requires_confirm TINYINT NOT NULL DEFAULT 0, state VARCHAR(32) NOT NULL DEFAULT 'open',
 created_by BIGINT UNSIGNED NOT NULL DEFAULT 0, expires_at DATETIME(3) NOT NULL,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3), UNIQUE KEY uk_notification_event(event_key),
 KEY idx_notification_source(kind,source_id,state), KEY idx_notification_event_creator(created_by,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS notification_deliveries (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, event_id BIGINT UNSIGNED NOT NULL, recipient_id BIGINT UNSIGNED NOT NULL,
 message_id BIGINT UNSIGNED NOT NULL DEFAULT 0, member_id VARCHAR(128) NOT NULL DEFAULT '', binding_version BIGINT UNSIGNED NOT NULL DEFAULT 0,
 status VARCHAR(32) NOT NULL, reason VARCHAR(500) NOT NULL DEFAULT '', attempts INT NOT NULL DEFAULT 0,
 next_at DATETIME(3) NOT NULL, lease_token VARCHAR(64) NOT NULL DEFAULT '', lease_until DATETIME(3) NULL,
 confirmed_at DATETIME(3) NULL, created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 UNIQUE KEY uk_notification_delivery(event_id,recipient_id), KEY idx_notification_queue(status,next_at,id),
 KEY idx_notification_lease(status,lease_until), KEY idx_notification_inbox(recipient_id,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS notification_attempts (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, delivery_id BIGINT UNSIGNED NOT NULL, number INT NOT NULL,
 status VARCHAR(32) NOT NULL, code INT NOT NULL DEFAULT 0, detail VARCHAR(500) NOT NULL DEFAULT '',
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3), UNIQUE KEY uk_notification_attempt(delivery_id,number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS notification_monitors (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, warehouse_id BIGINT UNSIGNED NOT NULL, sku_id BIGINT UNSIGNED NOT NULL,
 enabled TINYINT NOT NULL DEFAULT 0, threshold DECIMAL(18,4) NULL, owner_id BIGINT UNSIGNED NOT NULL,
 warehouse_owner_id BIGINT UNSIGNED NOT NULL DEFAULT 0, repeat_minutes INT NOT NULL DEFAULT 1440,
 version BIGINT UNSIGNED NOT NULL DEFAULT 1, created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3), UNIQUE KEY uk_notification_monitor(warehouse_id,sku_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS notification_alerts (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, monitor_id BIGINT UNSIGNED NOT NULL, active_key BIGINT UNSIGNED NULL,
 status VARCHAR(32) NOT NULL, severity VARCHAR(32) NOT NULL, available DECIMAL(18,4) NOT NULL,
 threshold DECIMAL(18,4) NOT NULL, in_transit DECIMAL(18,4) NOT NULL DEFAULT 0, config_version BIGINT UNSIGNED NOT NULL,
 note VARCHAR(1000) NOT NULL DEFAULT '', resolution VARCHAR(128) NOT NULL DEFAULT '', reminder_no INT NOT NULL DEFAULT 0,
 last_reminded_at DATETIME(3) NULL, created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3), resolved_at DATETIME(3) NULL,
 UNIQUE KEY uk_notification_active(active_key), KEY idx_notification_monitor_history(monitor_id,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS notification_audits (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, actor_id BIGINT UNSIGNED NOT NULL DEFAULT 0, action VARCHAR(64) NOT NULL,
 object_id BIGINT UNSIGNED NOT NULL DEFAULT 0, detail VARCHAR(1000) NOT NULL DEFAULT '',
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3), KEY idx_notification_audit(object_id,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS notification_source_states (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, source_key VARCHAR(190) NOT NULL, fingerprint VARCHAR(500) NOT NULL,
 revision BIGINT UNSIGNED NOT NULL DEFAULT 0, updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 UNIQUE KEY uk_notification_source_state(source_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS notification_health (
 job VARCHAR(64) PRIMARY KEY, last_success_at DATETIME(3) NULL, last_error VARCHAR(500) NOT NULL DEFAULT '',
 updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Private deletion becomes hiding. Preserve all historical message facts.
DROP PROCEDURE IF EXISTS notification_add_hidden_at;
DELIMITER $$
CREATE PROCEDURE notification_add_hidden_at()
BEGIN
 IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='messages' AND column_name='hidden_at') THEN
  ALTER TABLE messages ADD COLUMN hidden_at DATETIME(3) NULL;
 END IF;
END$$
DELIMITER ;
CALL notification_add_hidden_at();
DROP PROCEDURE notification_add_hidden_at;

INSERT IGNORE INTO permissions(parent_id,code,name,permission_type,module,path,method,sort,status) VALUES
 (0,'notification:manage','通知中心管理','button','notification','','',995,'active'),
 (0,'notification:send','发送员工通知','button','notification','','',996,'active'),
 (0,'notification:retry','重试通知投递','button','notification','','',997,'active');
INSERT IGNORE INTO role_permissions(role_id,permission_id)
 SELECT r.id,p.id FROM roles r CROSS JOIN permissions p WHERE r.code IN ('admin','super_admin') AND p.code IN ('notification:manage','notification:send','notification:retry');
INSERT INTO menus(parent_id,name,path,component,redirect,title,icon,sort)
 SELECT 0,'notificationCenter','/notification-center','LAYOUT','/notification-center/index','通知与预警','Bell',6
 WHERE NOT EXISTS(SELECT 1 FROM menus WHERE name='notificationCenter');
INSERT INTO menus(parent_id,name,path,component,redirect,title,icon,sort)
 SELECT m.id,'notificationCenterIndex','index','/message/notification-center/index','','通知与预警','Bell',1 FROM menus m
 WHERE m.name='notificationCenter' AND NOT EXISTS(SELECT 1 FROM (SELECT name FROM menus) t WHERE t.name='notificationCenterIndex');
INSERT IGNORE INTO role_menus(role_id,menu_id)
 SELECT r.id,m.id FROM roles r CROSS JOIN menus m WHERE r.status='active' AND m.name IN ('notificationCenter','notificationCenterIndex');
