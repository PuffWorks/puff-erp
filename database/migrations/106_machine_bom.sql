-- Sales configuration BOM V1A. Additive migration; never run all.sql against an existing database.
-- No hardware compatibility data is invented by this migration.

CREATE TABLE IF NOT EXISTS machine_platforms (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 platform_code VARCHAR(64) NOT NULL DEFAULT '',
 platform_name VARCHAR(128) NOT NULL DEFAULT '',
 brand_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 base_sku_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 included_slots_json JSON NULL,
 version INT NOT NULL DEFAULT 1,
 constraints_json JSON NULL,
 status VARCHAR(32) NOT NULL DEFAULT 'active',
 remark VARCHAR(500) NOT NULL DEFAULT '',
 created_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
 updated_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 deleted_at DATETIME(3) NULL,
 UNIQUE KEY uk_machine_platform_code(platform_code),
 KEY idx_machine_platform_deleted(deleted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS machine_platform_slots (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 platform_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 slot_code VARCHAR(32) NOT NULL DEFAULT '',
 slot_name VARCHAR(64) NOT NULL DEFAULT '',
 required TINYINT(1) NOT NULL DEFAULT 0,
 min_qty DECIMAL(18,4) NOT NULL DEFAULT 0,
 max_qty DECIMAL(18,4) NOT NULL DEFAULT 0,
 qty_rule_json JSON NULL,
 sort INT NOT NULL DEFAULT 0,
 status VARCHAR(32) NOT NULL DEFAULT 'active',
 UNIQUE KEY uk_machine_slot(platform_id,slot_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS machine_slot_options (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 slot_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 sku_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 is_default TINYINT(1) NOT NULL DEFAULT 0,
 default_qty DECIMAL(18,4) NOT NULL DEFAULT 1,
 attrs_json JSON NULL,
 evidence_ref VARCHAR(500) NOT NULL DEFAULT '',
 status VARCHAR(32) NOT NULL DEFAULT 'active',
 UNIQUE KEY uk_machine_option(slot_id,sku_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS bom_templates (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 template_code VARCHAR(64) NOT NULL DEFAULT '',
 template_name VARCHAR(128) NOT NULL DEFAULT '',
 platform_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 platform_version INT NOT NULL DEFAULT 1,
 version INT NOT NULL DEFAULT 1,
 config_json JSON NOT NULL,
 status VARCHAR(32) NOT NULL DEFAULT 'active',
 created_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
 updated_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 UNIQUE KEY uk_bom_template_code(template_code),
 KEY idx_bom_template_platform(platform_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS sales_order_configs (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 document_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 config_key VARCHAR(64) NOT NULL DEFAULT '',
 platform_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 platform_version INT NOT NULL DEFAULT 1,
 machine_qty DECIMAL(18,4) NOT NULL DEFAULT 1,
 price_mode VARCHAR(16) NOT NULL DEFAULT 'sum',
 total_amount DECIMAL(18,4) NOT NULL DEFAULT 0,
 total_cost DECIMAL(18,4) NOT NULL DEFAULT 0,
 snapshot_json JSON NOT NULL,
 validation_digest VARCHAR(64) NOT NULL DEFAULT '',
 sort INT NOT NULL DEFAULT 0,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 UNIQUE KEY uk_document_config(document_id,config_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS quotation_configs (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 document_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 config_key VARCHAR(64) NOT NULL DEFAULT '',
 platform_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 platform_version INT NOT NULL DEFAULT 1,
 machine_qty DECIMAL(18,4) NOT NULL DEFAULT 1,
 price_mode VARCHAR(16) NOT NULL DEFAULT 'sum',
 total_amount DECIMAL(18,4) NOT NULL DEFAULT 0,
 total_cost DECIMAL(18,4) NOT NULL DEFAULT 0,
 snapshot_json JSON NOT NULL,
 validation_digest VARCHAR(64) NOT NULL DEFAULT '',
 sort INT NOT NULL DEFAULT 0,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 UNIQUE KEY uk_document_config(document_id,config_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS bom_override_approvals (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 business_type VARCHAR(32) NOT NULL DEFAULT '',
 business_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 business_version INT NOT NULL DEFAULT 1,
 config_key VARCHAR(64) NOT NULL DEFAULT '',
 config_digest VARCHAR(64) NOT NULL DEFAULT '',
 reason VARCHAR(500) NOT NULL DEFAULT '',
 approver_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 KEY idx_bom_override(business_type,business_id,business_version,config_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ROW_FORMAT=DYNAMIC;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='sales_orders' AND column_name='order_type'),'SELECT 1','ALTER TABLE sales_orders ADD COLUMN order_type VARCHAR(16) NOT NULL DEFAULT ''parts''');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='quotations' AND column_name='order_type'),'SELECT 1','ALTER TABLE quotations ADD COLUMN order_type VARCHAR(16) NOT NULL DEFAULT ''parts''');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='sales_order_items' AND column_name='line_type'),'SELECT 1','ALTER TABLE sales_order_items ADD COLUMN line_type VARCHAR(32) NOT NULL DEFAULT ''part''');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='sales_order_items' AND column_name='config_id'),'SELECT 1','ALTER TABLE sales_order_items ADD COLUMN config_id BIGINT UNSIGNED NOT NULL DEFAULT 0');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='sales_order_items' AND column_name='config_key'),'SELECT 1','ALTER TABLE sales_order_items ADD COLUMN config_key VARCHAR(64) NOT NULL DEFAULT ''''');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='sales_order_items' AND column_name='row_key'),'SELECT 1','ALTER TABLE sales_order_items ADD COLUMN row_key VARCHAR(64) NOT NULL DEFAULT ''''');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='sales_order_items' AND column_name='slot_code'),'SELECT 1','ALTER TABLE sales_order_items ADD COLUMN slot_code VARCHAR(32) NOT NULL DEFAULT ''''');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='sales_order_items' AND column_name='qty_per_machine'),'SELECT 1','ALTER TABLE sales_order_items ADD COLUMN qty_per_machine DECIMAL(18,4) NOT NULL DEFAULT 0');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='sales_order_items' AND column_name='source'),'SELECT 1','ALTER TABLE sales_order_items ADD COLUMN source VARCHAR(32) NOT NULL DEFAULT ''manual''');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='sales_order_items' AND column_name='pricing_basis'),'SELECT 1','ALTER TABLE sales_order_items ADD COLUMN pricing_basis VARCHAR(16) NOT NULL DEFAULT ''unit''');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='sales_order_items' AND column_name='reference_unit_price'),'SELECT 1','ALTER TABLE sales_order_items ADD COLUMN reference_unit_price DECIMAL(18,4) NOT NULL DEFAULT 0');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='sales_order_items' AND column_name='rounding_adjustment'),'SELECT 1','ALTER TABLE sales_order_items ADD COLUMN rounding_adjustment DECIMAL(18,4) NOT NULL DEFAULT 0');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;
UPDATE sales_order_items SET row_key=CONCAT('legacy-',id) WHERE row_key='';
SET @bom_ddl=IF(EXISTS(SELECT 1 FROM information_schema.statistics WHERE table_schema=DATABASE() AND table_name='sales_order_items' AND index_name='idx_bom_config'),'SELECT 1','ALTER TABLE sales_order_items ADD INDEX idx_bom_config (sales_order_id,config_id)');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;
SET @bom_ddl=IF(EXISTS(SELECT 1 FROM information_schema.statistics WHERE table_schema=DATABASE() AND table_name='sales_order_items' AND index_name='uk_bom_row_key'),'SELECT 1','ALTER TABLE sales_order_items ADD UNIQUE INDEX uk_bom_row_key (sales_order_id,row_key)');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='quotation_items' AND column_name='line_type'),'SELECT 1','ALTER TABLE quotation_items ADD COLUMN line_type VARCHAR(32) NOT NULL DEFAULT ''part''');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='quotation_items' AND column_name='config_id'),'SELECT 1','ALTER TABLE quotation_items ADD COLUMN config_id BIGINT UNSIGNED NOT NULL DEFAULT 0');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='quotation_items' AND column_name='config_key'),'SELECT 1','ALTER TABLE quotation_items ADD COLUMN config_key VARCHAR(64) NOT NULL DEFAULT ''''');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='quotation_items' AND column_name='row_key'),'SELECT 1','ALTER TABLE quotation_items ADD COLUMN row_key VARCHAR(64) NOT NULL DEFAULT ''''');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='quotation_items' AND column_name='slot_code'),'SELECT 1','ALTER TABLE quotation_items ADD COLUMN slot_code VARCHAR(32) NOT NULL DEFAULT ''''');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='quotation_items' AND column_name='qty_per_machine'),'SELECT 1','ALTER TABLE quotation_items ADD COLUMN qty_per_machine DECIMAL(18,4) NOT NULL DEFAULT 0');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='quotation_items' AND column_name='source'),'SELECT 1','ALTER TABLE quotation_items ADD COLUMN source VARCHAR(32) NOT NULL DEFAULT ''manual''');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='quotation_items' AND column_name='pricing_basis'),'SELECT 1','ALTER TABLE quotation_items ADD COLUMN pricing_basis VARCHAR(16) NOT NULL DEFAULT ''unit''');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='quotation_items' AND column_name='reference_unit_price'),'SELECT 1','ALTER TABLE quotation_items ADD COLUMN reference_unit_price DECIMAL(18,4) NOT NULL DEFAULT 0');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

SET @bom_ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='quotation_items' AND column_name='rounding_adjustment'),'SELECT 1','ALTER TABLE quotation_items ADD COLUMN rounding_adjustment DECIMAL(18,4) NOT NULL DEFAULT 0');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;
UPDATE quotation_items SET row_key=CONCAT('legacy-',id) WHERE row_key='';
SET @bom_ddl=IF(EXISTS(SELECT 1 FROM information_schema.statistics WHERE table_schema=DATABASE() AND table_name='quotation_items' AND index_name='idx_bom_config'),'SELECT 1','ALTER TABLE quotation_items ADD INDEX idx_bom_config (quotation_id,config_id)');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;
SET @bom_ddl=IF(EXISTS(SELECT 1 FROM information_schema.statistics WHERE table_schema=DATABASE() AND table_name='quotation_items' AND index_name='uk_bom_row_key'),'SELECT 1','ALTER TABLE quotation_items ADD UNIQUE INDEX uk_bom_row_key (quotation_id,row_key)');
PREPARE bom_stmt FROM @bom_ddl; EXECUTE bom_stmt; DEALLOCATE PREPARE bom_stmt;

INSERT IGNORE INTO permissions(parent_id,code,name,permission_type,module,path,method,sort,status) VALUES
(0,'bom:platform:view','查看整机平台','button','product','','',1100,'active'),
(0,'bom:platform:manage','维护整机平台白名单','button','product','','',1101,'active'),
(0,'bom:template:manage','维护整机模板','button','product','','',1102,'active'),
(0,'bom:override','主管兼容授权','button','product','','',1103,'active'),
(0,'bom:uniformPrice','整机统一报价','button','product','','',1104,'active');
INSERT IGNORE INTO role_permissions(role_id,permission_id) SELECT r.id,p.id FROM roles r CROSS JOIN permissions p WHERE r.code IN ('admin','super_admin') AND p.code IN ('bom:platform:view','bom:platform:manage','bom:template:manage','bom:override','bom:uniformPrice');
INSERT INTO menus(parent_id,name,path,component,redirect,title,icon,sort) SELECT 0,'machineBOM','/machine-bom','LAYOUT','/machine-bom/index','整机配置','SetUp',19 WHERE NOT EXISTS(SELECT 1 FROM menus WHERE name='machineBOM');
INSERT INTO menus(parent_id,name,path,component,redirect,title,icon,sort) SELECT m.id,'machineBOMIndex','index','/product/machine-bom/index','','平台与模板','SetUp',1 FROM menus m WHERE m.name='machineBOM' AND NOT EXISTS(SELECT 1 FROM (SELECT name FROM menus) t WHERE t.name='machineBOMIndex');
INSERT IGNORE INTO role_menus(role_id,menu_id) SELECT r.id,m.id FROM roles r CROSS JOIN menus m WHERE r.code IN ('admin','super_admin') AND m.name IN ('machineBOM','machineBOMIndex');
