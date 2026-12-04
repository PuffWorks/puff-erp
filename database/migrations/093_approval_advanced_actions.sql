-- 093_approval_advanced_actions.sql
-- Supports withdraw, transfer, co-sign, copies and multi-module business versions.

CREATE TABLE IF NOT EXISTS approval_copies (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  instance_id BIGINT UNSIGNED NOT NULL,
  node_index INT NOT NULL DEFAULT 0,
  user_id BIGINT UNSIGNED NOT NULL,
  read_status TINYINT(1) NOT NULL DEFAULT 0,
  read_at DATETIME(3) NULL,
  created_at DATETIME(3) NOT NULL,
  KEY idx_copy_user (user_id, read_status),
  KEY idx_copy_instance (instance_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Multi-module business version support for generic approval flow
ALTER TABLE purchase_orders
  ADD COLUMN business_version INT NOT NULL DEFAULT 1;

ALTER TABLE quotations
  ADD COLUMN business_version INT NOT NULL DEFAULT 1;
