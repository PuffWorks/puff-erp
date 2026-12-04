-- Finance P1: Bank Accounts, Cash Transactions, Bank Reconciliation, Return Closure, Period Locking & Snapshots
SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='receipts' AND column_name='account_id'), 'SELECT 1', 'ALTER TABLE receipts ADD COLUMN account_id BIGINT UNSIGNED NOT NULL DEFAULT 0');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;

SET @finance_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='payments' AND column_name='account_id'), 'SELECT 1', 'ALTER TABLE payments ADD COLUMN account_id BIGINT UNSIGNED NOT NULL DEFAULT 0');
PREPARE finance_stmt FROM @finance_ddl;
EXECUTE finance_stmt;
DEALLOCATE PREPARE finance_stmt;

-- 1. 资金账户表
CREATE TABLE IF NOT EXISTS finance_bank_accounts (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    account_no VARCHAR(64) NOT NULL UNIQUE COMMENT '内部账户编号',
    account_name VARCHAR(128) NOT NULL COMMENT '账户简称',
    account_type VARCHAR(32) NOT NULL DEFAULT 'bank' COMMENT 'bank/cash/alipay/wechat/other',
    bank_name VARCHAR(128) NOT NULL DEFAULT '' COMMENT '开户行全称',
    bank_account_no VARCHAR(128) NOT NULL DEFAULT '' COMMENT '账号/卡号',
    currency VARCHAR(3) NOT NULL DEFAULT 'CNY',
    initial_balance DECIMAL(18,4) NOT NULL DEFAULT 0 COMMENT '期初余额',
    current_balance DECIMAL(18,4) NOT NULL DEFAULT 0 COMMENT '当前账面余额',
    is_default BOOLEAN NOT NULL DEFAULT FALSE COMMENT '是否默认账户',
    status VARCHAR(32) NOT NULL DEFAULT 'active' COMMENT 'active/disabled',
    remark VARCHAR(500) NOT NULL DEFAULT '',
    created_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at DATETIME NULL,
    KEY idx_fba_status (status),
    KEY idx_fba_deleted (deleted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

-- 2. 资金日记账 (流水变动明细)
CREATE TABLE IF NOT EXISTS finance_account_transactions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    transaction_no VARCHAR(64) NOT NULL UNIQUE COMMENT '资金流水单号',
    account_id BIGINT UNSIGNED NOT NULL COMMENT '资金账户ID',
    direction VARCHAR(16) NOT NULL COMMENT 'inbound/outbound',
    amount DECIMAL(18,4) NOT NULL,
    balance_after DECIMAL(18,4) NOT NULL COMMENT '变动后账面余额',
    biz_type VARCHAR(32) NOT NULL COMMENT 'receipt/payment/transfer/refund/adjust',
    biz_id BIGINT UNSIGNED NOT NULL,
    biz_no VARCHAR(64) NOT NULL DEFAULT '',
    bank_transaction_no VARCHAR(100) NOT NULL DEFAULT '' COMMENT '银行回单流水号',
    transacted_at DATETIME NOT NULL COMMENT '交易实际时间',
    created_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY idx_fat_account_date (account_id, transacted_at),
    KEY idx_fat_biz (biz_type, biz_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

-- 3. 银行对账单导入明细表
CREATE TABLE IF NOT EXISTS finance_bank_statements (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    statement_no VARCHAR(64) NOT NULL UNIQUE COMMENT '对账流水号',
    account_id BIGINT UNSIGNED NOT NULL COMMENT '资金账户ID',
    transacted_at DATETIME NOT NULL COMMENT '交易时间',
    direction VARCHAR(16) NOT NULL COMMENT 'inbound/outbound',
    amount DECIMAL(18,4) NOT NULL,
    bank_flow_no VARCHAR(100) NOT NULL DEFAULT '' COMMENT '银行流水号',
    counterparty_name VARCHAR(128) NOT NULL DEFAULT '' COMMENT '对方户名',
    counterparty_account VARCHAR(128) NOT NULL DEFAULT '' COMMENT '对方账号',
    summary VARCHAR(255) NOT NULL DEFAULT '' COMMENT '摘要',
    status VARCHAR(32) NOT NULL DEFAULT 'unmatched' COMMENT 'unmatched/matched',
    matched_transaction_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    matched_at DATETIME NULL,
    matched_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
    created_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at DATETIME NULL,
    KEY idx_fbs_account_status (account_id, status),
    KEY idx_fbs_flow_no (bank_flow_no),
    KEY idx_fbs_date (transacted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

-- 4. 往来对账单版本化快照表
CREATE TABLE IF NOT EXISTS finance_reconciliation_sheets (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    sheet_no VARCHAR(64) NOT NULL UNIQUE COMMENT '对账单编号',
    counterparty_type VARCHAR(32) NOT NULL COMMENT 'customer/supplier',
    counterparty_id BIGINT UNSIGNED NOT NULL,
    counterparty_name VARCHAR(128) NOT NULL DEFAULT '',
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    opening_balance DECIMAL(18,4) NOT NULL DEFAULT 0,
    closing_balance DECIMAL(18,4) NOT NULL DEFAULT 0,
    total_increase DECIMAL(18,4) NOT NULL DEFAULT 0,
    total_decrease DECIMAL(18,4) NOT NULL DEFAULT 0,
    items_snapshot JSON NULL COMMENT '对账发生额明细不可篡改JSON快照',
    status VARCHAR(32) NOT NULL DEFAULT 'draft' COMMENT 'draft/sent/confirmed',
    attachment_file_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    confirmed_at DATETIME NULL,
    confirmed_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
    remark VARCHAR(500) NOT NULL DEFAULT '',
    created_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at DATETIME NULL,
    KEY idx_frs_party (counterparty_type, counterparty_id),
    KEY idx_frs_status (status),
    KEY idx_frs_date (start_date, end_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

-- 5. 会计期间表 (月结关账)
CREATE TABLE IF NOT EXISTS finance_accounting_periods (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    period_name VARCHAR(32) NOT NULL UNIQUE COMMENT '会计期间，如 2026-08',
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(32) NOT NULL DEFAULT 'open' COMMENT 'open/closed',
    closed_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
    closed_at DATETIME NULL,
    remark VARCHAR(500) NOT NULL DEFAULT '',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    KEY idx_fap_period (period_name),
    KEY idx_fap_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

-- 6. 跨期受控红字调整单表
CREATE TABLE IF NOT EXISTS finance_period_adjustments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    adjustment_no VARCHAR(64) NOT NULL UNIQUE COMMENT '调整单号',
    target_period VARCHAR(32) NOT NULL COMMENT '原受影响已关账期间',
    effective_period VARCHAR(32) NOT NULL COMMENT '当前生效未关账期间',
    counterparty_type VARCHAR(32) NOT NULL DEFAULT '' COMMENT 'customer/supplier',
    counterparty_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    counterparty_name VARCHAR(128) NOT NULL DEFAULT '',
    amount DECIMAL(18,4) NOT NULL DEFAULT 0,
    direction VARCHAR(16) NOT NULL COMMENT 'increase/decrease',
    reason VARCHAR(500) NOT NULL DEFAULT '',
    status VARCHAR(32) NOT NULL DEFAULT 'applied' COMMENT 'pending/approved/applied',
    created_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at DATETIME NULL,
    KEY idx_fpa_period (effective_period),
    KEY idx_fpa_party (counterparty_type, counterparty_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

-- 初始化默认银行账户（若无记录）
INSERT INTO finance_bank_accounts(id, account_no, account_name, account_type, bank_name, bank_account_no, currency, initial_balance, current_balance, is_default, status, remark)
SELECT 1, 'ACC-MAIN', '对公基本账户', 'bank', '中国工商银行深圳湾支行', '4000023019200012345', 'CNY', 0, 0, TRUE, 'active', '系统默认对公基本账户'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM finance_bank_accounts WHERE id=1);

-- 增量权限
INSERT INTO permissions(code,name,permission_type,module,path,method,sort,status) VALUES
('finance:account:list','资金账户查看','api','finance','/api/v1/finance/accounts','GET',1410,'active'),
('finance:account:manage','资金账户管理','api','finance','/api/v1/finance/accounts','POST',1411,'active'),
('finance:statement:list','银行对账单查看','api','finance','/api/v1/finance/statements','GET',1412,'active'),
('finance:statement:import','银行对账单导入','api','finance','/api/v1/finance/statements/import','POST',1413,'active'),
('finance:statement:match','银行流水匹配','api','finance','/api/v1/finance/statements/:id/match','POST',1414,'active'),
('finance:statement:reconciliation','银行调节表查看','api','finance','/api/v1/finance/statements/reconciliation','GET',1415,'active'),
('finance:reconciliation:sheet','往来对账快照管理','api','finance','/api/v1/finance/reconciliation-sheets','POST',1416,'active'),
('finance:period:list','会计期间查看','api','finance','/api/v1/finance/periods','GET',1417,'active'),
('finance:period:close','会计期间关账','api','finance','/api/v1/finance/periods/:name/close','POST',1418,'active'),
('finance:return:process','退货财务调整处理','api','finance','/api/v1/finance/return-adjustments/:id/process','POST',1419,'active')
ON DUPLICATE KEY UPDATE name=VALUES(name),path=VALUES(path),status=VALUES(status);

INSERT IGNORE INTO role_permissions(role_id,permission_id) 
SELECT r.id, p.id FROM roles r JOIN permissions p ON p.code IN (
    'finance:account:list','finance:account:manage','finance:statement:list',
    'finance:statement:import','finance:statement:match','finance:statement:reconciliation',
    'finance:reconciliation:sheet','finance:period:list','finance:period:close','finance:return:process'
) WHERE r.code IN ('super_admin','admin','boss','finance');

-- 7. 增量财务菜单
INSERT INTO menus(parent_id,name,path,component,redirect,title,icon,sort)
SELECT id,'financeAccounts','accounts','/finance/accounts/index','','资金账户','Wallet',11 FROM menus WHERE name='finance' AND NOT EXISTS(SELECT 1 FROM (SELECT name FROM menus) existing WHERE existing.name='financeAccounts');

INSERT INTO menus(parent_id,name,path,component,redirect,title,icon,sort)
SELECT id,'bankReconciliation','bank-reconciliation','/finance/bank-reconciliation/index','','银行对账','DocumentCopy',12 FROM menus WHERE name='finance' AND NOT EXISTS(SELECT 1 FROM (SELECT name FROM menus) existing WHERE existing.name='bankReconciliation');

INSERT INTO menus(parent_id,name,path,component,redirect,title,icon,sort)
SELECT id,'accountingPeriods','periods','/finance/periods/index','','会计期间','Calendar',13 FROM menus WHERE name='finance' AND NOT EXISTS(SELECT 1 FROM (SELECT name FROM menus) existing WHERE existing.name='accountingPeriods');

INSERT IGNORE INTO role_menus(role_id,menu_id)
SELECT r.id, m.id FROM roles r JOIN menus m ON m.name IN ('financeAccounts','bankReconciliation','accountingPeriods')
WHERE r.code IN ('super_admin','admin','boss','finance');
