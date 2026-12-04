-- Run once after 090, with writes stopped and all legacy running instances drained.
-- Preflight (must return 0): SELECT COUNT(*) FROM approval_instances WHERE status='running';
-- Existing snapshots remain V1; legacy version 0 instances cannot continue approving.
ALTER TABLE approval_instances
 ADD COLUMN business_version INT NOT NULL DEFAULT 0,
 ADD COLUMN approval_snapshot_version INT NOT NULL DEFAULT 1,
 ADD COLUMN round INT NOT NULL DEFAULT 1;
ALTER TABLE approval_snapshots DROP INDEX uk_instance_snapshot,
 ADD COLUMN snapshot_version INT NOT NULL DEFAULT 1,
 ADD COLUMN business_version INT NOT NULL DEFAULT 0,
 ADD UNIQUE KEY uk_instance_snapshot_version(instance_id,snapshot_version);
ALTER TABLE approval_tasks DROP INDEX uk_instance_node_user,
 ADD COLUMN round INT NOT NULL DEFAULT 1,
 ADD UNIQUE KEY uk_instance_round_node_user(instance_id,round,node_index,assignee_id);
ALTER TABLE approval_flow_nodes
 ADD COLUMN recalculate_on_change TINYINT(1) NOT NULL DEFAULT 0,
 ADD COLUMN restart_on_change TINYINT(1) NOT NULL DEFAULT 0;
ALTER TABLE sales_orders
 ADD COLUMN business_version INT NOT NULL DEFAULT 1,
 ADD COLUMN approval_credit_days INT NULL;
CREATE TABLE IF NOT EXISTS approval_field_changes (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 instance_id BIGINT UNSIGNED NOT NULL, task_id BIGINT UNSIGNED NOT NULL,
 actor_id BIGINT UNSIGNED NOT NULL, snapshot_version INT NOT NULL,
 business_version INT NOT NULL, before_json LONGTEXT NOT NULL,
 after_json LONGTEXT NOT NULL, request_json LONGTEXT NOT NULL,
 reason VARCHAR(1000) NOT NULL, request_key VARCHAR(100) COLLATE utf8mb4_bin NOT NULL,
 restarted TINYINT(1) NOT NULL, created_at DATETIME(3) NOT NULL,
 UNIQUE KEY uk_instance_change_request(instance_id,request_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
