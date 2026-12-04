DELIMITER $$

DROP PROCEDURE IF EXISTS add_column_if_missing$$
DROP PROCEDURE IF EXISTS add_index_if_missing$$

CREATE PROCEDURE add_column_if_missing(
    IN p_table_name VARCHAR(64),
    IN p_column_name VARCHAR(64),
    IN p_column_definition TEXT,
    IN p_after_column VARCHAR(64)
)
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = p_table_name
          AND COLUMN_NAME = p_column_name
    ) THEN
        SET @ddl = CONCAT(
            'ALTER TABLE `', p_table_name, '` ADD COLUMN `', p_column_name, '` ',
            p_column_definition,
            CASE WHEN p_after_column IS NULL OR p_after_column = '' THEN '' ELSE CONCAT(' AFTER `', p_after_column, '`') END
        );
        PREPARE stmt FROM @ddl;
        EXECUTE stmt;
        DEALLOCATE PREPARE stmt;
    END IF;
END$$

CREATE PROCEDURE add_index_if_missing(
    IN p_table_name VARCHAR(64),
    IN p_index_name VARCHAR(64),
    IN p_columns TEXT
)
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.STATISTICS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = p_table_name
          AND INDEX_NAME = p_index_name
    ) THEN
        SET @ddl = CONCAT('ALTER TABLE `', p_table_name, '` ADD INDEX `', p_index_name, '` (', p_columns, ')');
        PREPARE stmt FROM @ddl;
        EXECUTE stmt;
        DEALLOCATE PREPARE stmt;
    END IF;
END$$

DELIMITER ;

CALL add_column_if_missing('contract_templates', 'business_type', 'VARCHAR(50) NOT NULL DEFAULT '''' COMMENT ''适用业务''', 'template_type');
CALL add_column_if_missing('contract_templates', 'effective_date', 'DATE NULL COMMENT ''生效日期''', 'is_default');
CALL add_column_if_missing('contract_templates', 'expire_date', 'DATE NULL COMMENT ''失效日期''', 'effective_date');
CALL add_index_if_missing('contract_templates', 'idx_contract_templates_business_type', '`business_type`');

CALL add_column_if_missing('contracts', 'business_type', 'VARCHAR(50) NOT NULL DEFAULT '''' COMMENT ''业务类型''', 'contract_type');
CALL add_column_if_missing('contracts', 'customer_name', 'VARCHAR(200) NOT NULL DEFAULT '''' COMMENT ''客户名称快照''', 'customer_id');
CALL add_column_if_missing('contracts', 'supplier_name', 'VARCHAR(200) NOT NULL DEFAULT '''' COMMENT ''供应商名称快照''', 'supplier_id');
CALL add_column_if_missing('contracts', 'project_name', 'VARCHAR(200) NOT NULL DEFAULT '''' COMMENT ''项目名称快照''', 'project_id');
CALL add_column_if_missing('contracts', 'quotation_no', 'VARCHAR(64) NOT NULL DEFAULT '''' COMMENT ''报价单号快照''', 'quotation_id');
CALL add_column_if_missing('contracts', 'sales_order_no', 'VARCHAR(64) NOT NULL DEFAULT '''' COMMENT ''销售订单号快照''', 'sales_order_id');
CALL add_column_if_missing('contracts', 'purchase_order_no', 'VARCHAR(64) NOT NULL DEFAULT '''' COMMENT ''采购订单号快照''', 'purchase_order_id');
CALL add_column_if_missing('contracts', 'parent_contract_id', 'BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT ''原合同ID''', 'purchase_order_no');
CALL add_column_if_missing('contracts', 'parent_contract_no', 'VARCHAR(64) NOT NULL DEFAULT '''' COMMENT ''原合同编号''', 'parent_contract_id');
CALL add_column_if_missing('contracts', 'currency', 'VARCHAR(20) NOT NULL DEFAULT ''CNY'' COMMENT ''币种''', 'contract_amount');
CALL add_column_if_missing('contracts', 'payment_status', 'VARCHAR(30) NOT NULL DEFAULT ''unpaid'' COMMENT ''收付款状态 unpaid/partial/paid''', 'currency');
CALL add_column_if_missing('contracts', 'fulfillment_status', 'VARCHAR(30) NOT NULL DEFAULT ''not_started'' COMMENT ''履约状态''', 'payment_status');
CALL add_column_if_missing('contracts', 'sign_status', 'VARCHAR(30) NOT NULL DEFAULT ''unsigned'' COMMENT ''签署状态''', 'fulfillment_status');
CALL add_column_if_missing('contracts', 'expire_status', 'VARCHAR(30) NOT NULL DEFAULT ''none'' COMMENT ''到期状态''', 'end_date');
CALL add_column_if_missing('contracts', 'archive_status', 'VARCHAR(30) NOT NULL DEFAULT ''unarchived'' COMMENT ''归档状态''', 'status');
CALL add_column_if_missing('contracts', 'archive_time', 'DATETIME NULL COMMENT ''归档时间''', 'archive_status');
CALL add_index_if_missing('contracts', 'idx_contracts_business_type', '`business_type`');
CALL add_index_if_missing('contracts', 'idx_contracts_payment_status', '`payment_status`');
CALL add_index_if_missing('contracts', 'idx_contracts_expire_status', '`expire_status`');
CALL add_index_if_missing('contracts', 'idx_contracts_archive_status', '`archive_status`');
CALL add_index_if_missing('contracts', 'idx_contracts_parent_contract_id', '`parent_contract_id`');

CALL add_column_if_missing('contract_files', 'contract_no', 'VARCHAR(64) NOT NULL DEFAULT '''' COMMENT ''合同编号快照''', 'contract_id');
CALL add_column_if_missing('contract_files', 'file_ext', 'VARCHAR(30) NOT NULL DEFAULT '''' COMMENT ''文件扩展名''', 'file_type');
CALL add_column_if_missing('contract_files', 'attachment_type', 'VARCHAR(50) NOT NULL DEFAULT ''draft'' COMMENT ''附件类型''', 'file_version');
CALL add_column_if_missing('contract_files', 'is_sealed', 'TINYINT(1) NOT NULL DEFAULT 0 COMMENT ''是否盖章版''', 'attachment_type');
CALL add_column_if_missing('contract_files', 'is_archived', 'TINYINT(1) NOT NULL DEFAULT 0 COMMENT ''是否归档版''', 'is_sealed');
CALL add_column_if_missing('contract_files', 'is_final', 'TINYINT(1) NOT NULL DEFAULT 0 COMMENT ''是否最终版''', 'is_archived');
CALL add_column_if_missing('contract_files', 'is_sensitive', 'TINYINT(1) NOT NULL DEFAULT 0 COMMENT ''是否敏感附件''', 'is_final');
CALL add_column_if_missing('contract_files', 'created_at', 'DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP', 'remark');
CALL add_column_if_missing('contract_files', 'updated_at', 'DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP', 'created_at');
CALL add_column_if_missing('contract_files', 'deleted_at', 'DATETIME NULL', 'updated_at');
CALL add_index_if_missing('contract_files', 'idx_contract_files_contract_no', '`contract_no`');
CALL add_index_if_missing('contract_files', 'idx_contract_files_attachment_type', '`attachment_type`');
CALL add_index_if_missing('contract_files', 'idx_contract_files_deleted_at', '`deleted_at`');

CREATE TABLE IF NOT EXISTS contract_fulfillment_logs (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    contract_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    contract_no VARCHAR(64) NOT NULL DEFAULT '',
    action VARCHAR(64) NOT NULL DEFAULT '',
    content VARCHAR(1000) NOT NULL DEFAULT '',
    related_biz_type VARCHAR(64) NOT NULL DEFAULT '',
    related_biz_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    related_biz_no VARCHAR(64) NOT NULL DEFAULT '',
    operator_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    operator_name VARCHAR(100) NOT NULL DEFAULT '',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY idx_contract_fulfillment_contract (contract_id),
    KEY idx_contract_fulfillment_contract_no (contract_no),
    KEY idx_contract_fulfillment_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS contract_audit_logs (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    contract_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    contract_no VARCHAR(64) NOT NULL DEFAULT '',
    audit_node VARCHAR(100) NOT NULL DEFAULT '',
    audit_user_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    audit_user_name VARCHAR(100) NOT NULL DEFAULT '',
    audit_action VARCHAR(50) NOT NULL DEFAULT '',
    audit_comment VARCHAR(1000) NOT NULL DEFAULT '',
    audit_result VARCHAR(50) NOT NULL DEFAULT '',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY idx_contract_audit_contract (contract_id),
    KEY idx_contract_audit_contract_no (contract_no),
    KEY idx_contract_audit_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS contract_archive_logs (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    contract_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    contract_no VARCHAR(64) NOT NULL DEFAULT '',
    archive_status VARCHAR(50) NOT NULL DEFAULT '',
    archive_user_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    archive_user_name VARCHAR(100) NOT NULL DEFAULT '',
    archive_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    remark VARCHAR(500) NOT NULL DEFAULT '',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY idx_contract_archive_contract (contract_id),
    KEY idx_contract_archive_contract_no (contract_no),
    KEY idx_contract_archive_time (archive_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

UPDATE contracts
SET sign_status = CASE
        WHEN status IN ('signed', 'active', 'completed') THEN 'signed'
        ELSE sign_status
    END,
    fulfillment_status = CASE
        WHEN status = 'active' THEN 'active'
        WHEN status = 'completed' THEN 'completed'
        ELSE fulfillment_status
    END,
    archive_status = CASE
        WHEN archive_status = '' THEN 'unarchived'
        ELSE archive_status
    END;

UPDATE contract_files cf
JOIN contracts c ON c.id = cf.contract_id
SET cf.contract_no = c.contract_no
WHERE cf.contract_no = '';

INSERT INTO menus (id, parent_id, name, path, component, redirect, title, icon, sort) VALUES
(221, 17, 'contractExpire', 'expire', '/contract/expire/index', '', '合同到期提醒', 'Clock', 4)
ON DUPLICATE KEY UPDATE
parent_id = VALUES(parent_id),
name = VALUES(name),
path = VALUES(path),
component = VALUES(component),
redirect = VALUES(redirect),
title = VALUES(title),
icon = VALUES(icon),
sort = VALUES(sort);

INSERT IGNORE INTO role_menus (role_id, menu_id)
SELECT r.id, 221
FROM roles r
WHERE r.code IN ('super_admin', 'admin', 'boss');

INSERT INTO permissions (code, name, permission_type, module, path, method, sort, status) VALUES
('contract:submit', '提交合同审批', 'button', 'contract', '', '', 601, 'active'),
('contract:audit', '合同审批', 'button', 'contract', '', '', 602, 'active'),
('contract:fulfill', '合同开始履约', 'button', 'contract', '', '', 603, 'active'),
('contract:void', '合同作废', 'button', 'contract', '', '', 604, 'active'),
('contract:archive', '合同归档', 'button', 'contract', '', '', 605, 'active'),
('contract:attachment:list', '合同附件列表', 'button', 'contract', '', '', 611, 'active'),
('contract:attachment:view', '合同附件查看', 'button', 'contract', '', '', 612, 'active'),
('contract:attachment:upload', '合同附件上传', 'button', 'contract', '', '', 613, 'active'),
('contract:attachment:download', '合同附件下载', 'button', 'contract', '', '', 614, 'active'),
('contract:attachment:delete', '合同附件删除', 'button', 'contract', '', '', 615, 'active'),
('contract:expire:list', '合同到期提醒', 'button', 'contract', '', '', 621, 'active'),
('contract:template:upload', '上传合同模板', 'button', 'contract', '', '', 631, 'active'),
('contract:template:view', '查看合同模板', 'button', 'contract', '', '', 632, 'active'),
('contract:template:setDefault', '设置默认合同模板', 'button', 'contract', '', '', 633, 'active'),
('contract:template:enable', '启用合同模板', 'button', 'contract', '', '', 634, 'active'),
('contract:template:disable', '禁用合同模板', 'button', 'contract', '', '', 635, 'active')
ON DUPLICATE KEY UPDATE
name = VALUES(name),
permission_type = VALUES(permission_type),
module = VALUES(module),
path = VALUES(path),
method = VALUES(method),
sort = VALUES(sort),
status = VALUES(status);

INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
JOIN permissions p ON p.code IN (
    'contract:submit',
    'contract:audit',
    'contract:fulfill',
    'contract:void',
    'contract:archive',
    'contract:attachment:list',
    'contract:attachment:view',
    'contract:attachment:upload',
    'contract:attachment:download',
    'contract:attachment:delete',
    'contract:expire:list',
    'contract:template:upload',
    'contract:template:view',
    'contract:template:setDefault',
    'contract:template:enable',
    'contract:template:disable'
)
WHERE r.code IN ('super_admin', 'admin', 'boss');

DROP PROCEDURE IF EXISTS add_index_if_missing;
DROP PROCEDURE IF EXISTS add_column_if_missing;
