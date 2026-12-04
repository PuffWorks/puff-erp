-- Finance P0: additive and repeatable. No historical amounts or workflow statuses are rewritten.
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='receivables' AND column_name='currency'), 'SELECT 1', 'ALTER TABLE receivables ADD COLUMN currency VARCHAR(3) NOT NULL DEFAULT ''CNY''');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='payables' AND column_name='currency'), 'SELECT 1', 'ALTER TABLE payables ADD COLUMN currency VARCHAR(3) NOT NULL DEFAULT ''CNY''');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='receipts' AND column_name='currency'), 'SELECT 1', 'ALTER TABLE receipts ADD COLUMN currency VARCHAR(3) NOT NULL DEFAULT ''CNY''');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='payments' AND column_name='currency'), 'SELECT 1', 'ALTER TABLE payments ADD COLUMN currency VARCHAR(3) NOT NULL DEFAULT ''CNY''');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='receipts' AND column_name='workflow'), 'SELECT 1', 'ALTER TABLE receipts ADD COLUMN workflow VARCHAR(16) NOT NULL DEFAULT ''legacy''');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='receipts' AND column_name='owner_user_id'), 'SELECT 1', 'ALTER TABLE receipts ADD COLUMN owner_user_id BIGINT UNSIGNED NOT NULL DEFAULT 0');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='receipts' AND column_name='owner_org_id'), 'SELECT 1', 'ALTER TABLE receipts ADD COLUMN owner_org_id BIGINT UNSIGNED NOT NULL DEFAULT 0');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='receipts' AND column_name='approved_by'), 'SELECT 1', 'ALTER TABLE receipts ADD COLUMN approved_by BIGINT UNSIGNED NOT NULL DEFAULT 0');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='receipts' AND column_name='confirmed_by'), 'SELECT 1', 'ALTER TABLE receipts ADD COLUMN confirmed_by BIGINT UNSIGNED NOT NULL DEFAULT 0');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='receipts' AND column_name='approved_at'), 'SELECT 1', 'ALTER TABLE receipts ADD COLUMN approved_at DATETIME NULL');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='receipts' AND column_name='confirmed_at'), 'SELECT 1', 'ALTER TABLE receipts ADD COLUMN confirmed_at DATETIME NULL');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='payments' AND column_name='workflow'), 'SELECT 1', 'ALTER TABLE payments ADD COLUMN workflow VARCHAR(16) NOT NULL DEFAULT ''legacy''');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='payments' AND column_name='owner_user_id'), 'SELECT 1', 'ALTER TABLE payments ADD COLUMN owner_user_id BIGINT UNSIGNED NOT NULL DEFAULT 0');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='payments' AND column_name='owner_org_id'), 'SELECT 1', 'ALTER TABLE payments ADD COLUMN owner_org_id BIGINT UNSIGNED NOT NULL DEFAULT 0');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='payments' AND column_name='approved_by'), 'SELECT 1', 'ALTER TABLE payments ADD COLUMN approved_by BIGINT UNSIGNED NOT NULL DEFAULT 0');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='payments' AND column_name='confirmed_by'), 'SELECT 1', 'ALTER TABLE payments ADD COLUMN confirmed_by BIGINT UNSIGNED NOT NULL DEFAULT 0');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='payments' AND column_name='approved_at'), 'SELECT 1', 'ALTER TABLE payments ADD COLUMN approved_at DATETIME NULL');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='payments' AND column_name='confirmed_at'), 'SELECT 1', 'ALTER TABLE payments ADD COLUMN confirmed_at DATETIME NULL');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='finance_writeoffs' AND column_name='reversed_by'), 'SELECT 1', 'ALTER TABLE finance_writeoffs ADD COLUMN reversed_by BIGINT UNSIGNED NOT NULL DEFAULT 0');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='finance_writeoffs' AND column_name='reverse_reason'), 'SELECT 1', 'ALTER TABLE finance_writeoffs ADD COLUMN reverse_reason VARCHAR(500) NOT NULL DEFAULT ''''');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
ALTER TABLE receipts MODIFY COLUMN received_at DATETIME NULL DEFAULT NULL;
ALTER TABLE payments MODIFY COLUMN paid_at DATETIME NULL DEFAULT NULL;
CREATE TABLE IF NOT EXISTS finance_cash_operations (
 operation_key VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL PRIMARY KEY,
 payload_hash VARCHAR(64) NOT NULL, source_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 created_at DATETIME(3) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ROW_FORMAT=DYNAMIC;
CREATE TABLE IF NOT EXISTS finance_cash_transactions (
 transaction_key VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL PRIMARY KEY,
 kind VARCHAR(16) NOT NULL, source_id BIGINT UNSIGNED NOT NULL,
 created_at DATETIME(3) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ROW_FORMAT=DYNAMIC;
CREATE TABLE IF NOT EXISTS finance_cash_audits (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 kind VARCHAR(16) NOT NULL, source_id BIGINT UNSIGNED NOT NULL,
 action VARCHAR(32) NOT NULL, actor_id BIGINT UNSIGNED NOT NULL,
 remark VARCHAR(500) NOT NULL, created_at DATETIME(3) NULL,
 KEY idx_cash_audit(kind,source_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ROW_FORMAT=DYNAMIC;
-- Keep all legacy duplicates; reserve their normalized transaction numbers against future reuse.
INSERT IGNORE INTO finance_cash_transactions(transaction_key,kind,source_id,created_at)
SELECT SHA2(CONCAT('receipt:',normalized_no),256),'receipt',source_id,created_at
FROM (SELECT LOWER(TRIM(transaction_no)) AS normalized_no,MIN(id) AS source_id,MIN(created_at) AS created_at
FROM receipts WHERE TRIM(transaction_no)<>'' GROUP BY LOWER(TRIM(transaction_no))) legacy_transactions;
INSERT IGNORE INTO finance_cash_transactions(transaction_key,kind,source_id,created_at)
SELECT SHA2(CONCAT('payment:',normalized_no),256),'payment',source_id,created_at
FROM (SELECT LOWER(TRIM(transaction_no)) AS normalized_no,MIN(id) AS source_id,MIN(created_at) AS created_at
FROM payments WHERE TRIM(transaction_no)<>'' GROUP BY LOWER(TRIM(transaction_no))) legacy_transactions;
INSERT INTO permissions(code,name,permission_type,module,path,method,sort,status) VALUES
('finance:receipt:approve','收款审批','api','finance','/api/v1/finance/receipts/:id/approve','POST',1390,'active'),
('finance:receipt:confirm','收款实际确认','api','finance','/api/v1/finance/receipts/:id/confirm','POST',1390,'active'),
('finance:receipt:allocate','收款分配核销','api','finance','/api/v1/finance/receipts/:id/allocate','POST',1390,'active'),
('finance:receipt:attach','收款附件','api','finance','/api/v1/finance/receipts/:id/attach','POST',1390,'active'),
('finance:payment:approve','付款审批','api','finance','/api/v1/finance/payments/:id/approve','POST',1390,'active'),
('finance:payment:confirm','付款实际确认','api','finance','/api/v1/finance/payments/:id/confirm','POST',1390,'active'),
('finance:payment:allocate','付款分配核销','api','finance','/api/v1/finance/payments/:id/allocate','POST',1390,'active'),
('finance:payment:attach','付款附件','api','finance','/api/v1/finance/payments/:id/attach','POST',1390,'active')
ON DUPLICATE KEY UPDATE name=VALUES(name),path=VALUES(path),status=VALUES(status);
INSERT IGNORE INTO role_permissions(role_id,permission_id) SELECT r.id,p.id FROM roles r JOIN permissions p ON p.code IN ('finance:receipt:approve','finance:receipt:confirm','finance:receipt:allocate','finance:receipt:attach','finance:payment:approve','finance:payment:confirm','finance:payment:allocate','finance:payment:attach') WHERE r.code IN ('super_admin','admin','boss','finance');
