-- Finance review corrections: additive, repeatable, no live balance rewrites.
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='finance_reconciliation_sheets' AND column_name='previous_id'), 'SELECT 1', 'ALTER TABLE finance_reconciliation_sheets ADD COLUMN previous_id BIGINT UNSIGNED NOT NULL DEFAULT 0');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='finance_reconciliation_sheets' AND column_name='version'), 'SELECT 1', 'ALTER TABLE finance_reconciliation_sheets ADD COLUMN version INT NOT NULL DEFAULT 1');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
INSERT INTO permissions(code,name,permission_type,module,path,method,sort,status) VALUES
('finance:period:adjust','跨期调整申请','api','finance','/api/v1/finance/period-adjustments','POST',1425,'active'),
('finance:period:approve','跨期调整审批','api','finance','/api/v1/finance/period-adjustments/:id/approve','POST',1426,'active')
ON DUPLICATE KEY UPDATE name=VALUES(name),path=VALUES(path),status=VALUES(status);
INSERT IGNORE INTO role_permissions(role_id,permission_id)
SELECT r.id,p.id FROM roles r JOIN permissions p ON p.code IN ('finance:period:adjust','finance:period:approve') WHERE r.code IN ('super_admin','admin','boss','finance');
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='finance_bank_statements' AND column_name='active_match_id'), 'SELECT 1', 'ALTER TABLE finance_bank_statements ADD COLUMN active_match_id BIGINT UNSIGNED GENERATED ALWAYS AS (CASE WHEN status = ''matched'' AND deleted_at IS NULL AND matched_transaction_id > 0 THEN matched_transaction_id ELSE NULL END) STORED');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='finance_bank_statements' AND column_name='bank_flow_key'), 'SELECT 1', 'ALTER TABLE finance_bank_statements ADD COLUMN bank_flow_key VARCHAR(64) GENERATED ALWAYS AS (CASE WHEN TRIM(bank_flow_no) <> '''' THEN SHA2(CONCAT(account_id, '':'', LOWER(TRIM(bank_flow_no))),256) ELSE NULL END) STORED');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.statistics WHERE table_schema=DATABASE() AND table_name='finance_bank_statements' AND index_name='uk_finance_active_match'), 'SELECT 1', 'ALTER TABLE finance_bank_statements ADD UNIQUE KEY uk_finance_active_match (active_match_id)');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.statistics WHERE table_schema=DATABASE() AND table_name='finance_bank_statements' AND index_name='uk_finance_bank_flow'), 'SELECT 1', 'ALTER TABLE finance_bank_statements ADD UNIQUE KEY uk_finance_bank_flow (bank_flow_key)');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;
