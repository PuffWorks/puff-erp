-- BOM text recognition V1B: additive master data only. No business orders are generated.
CREATE TABLE IF NOT EXISTS bom_specifications (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 spec_key VARCHAR(64) NOT NULL, slot_code VARCHAR(32) NOT NULL, display_name VARCHAR(128) NOT NULL,
 normalized_attrs_json JSON NOT NULL, version INT NOT NULL DEFAULT 1, status VARCHAR(32) NOT NULL DEFAULT 'active',
 created_by BIGINT UNSIGNED NOT NULL DEFAULT 0,updated_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 UNIQUE KEY uk_bom_spec_key(spec_key),KEY idx_bom_spec_slot(slot_code,status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ROW_FORMAT=DYNAMIC;
CREATE TABLE IF NOT EXISTS bom_alias_dictionary (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 alias VARCHAR(128) NOT NULL,norm_alias VARCHAR(128) NOT NULL,slot_code VARCHAR(32) NOT NULL DEFAULT '',
 platform_id BIGINT UNSIGNED NOT NULL DEFAULT 0,target_type VARCHAR(32) NOT NULL,target_key VARCHAR(64) NOT NULL,
 version INT NOT NULL DEFAULT 1,status VARCHAR(32) NOT NULL DEFAULT 'active',
 created_by BIGINT UNSIGNED NOT NULL DEFAULT 0,updated_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 UNIQUE KEY uk_bom_alias_target(norm_alias,slot_code,platform_id,target_type,target_key),KEY idx_bom_alias(norm_alias,slot_code,status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ROW_FORMAT=DYNAMIC;
SET @bom_parse_ddl=IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='machine_slot_options' AND column_name='spec_key'),'SELECT 1','ALTER TABLE machine_slot_options ADD COLUMN spec_key VARCHAR(64) NOT NULL DEFAULT ''''');
PREPARE bom_parse_stmt FROM @bom_parse_ddl; EXECUTE bom_parse_stmt; DEALLOCATE PREPARE bom_parse_stmt;
SET @bom_parse_ddl=IF(EXISTS(SELECT 1 FROM information_schema.statistics WHERE table_schema=DATABASE() AND table_name='machine_slot_options' AND index_name='idx_bom_option_spec'),'SELECT 1','ALTER TABLE machine_slot_options ADD INDEX idx_bom_option_spec(spec_key)');
PREPARE bom_parse_stmt FROM @bom_parse_ddl; EXECUTE bom_parse_stmt; DEALLOCATE PREPARE bom_parse_stmt;
INSERT IGNORE INTO permissions(parent_id,code,name,permission_type,module,path,method,sort,status) VALUES
 (0,'bom:parse','配置文本识别与人工确认','button','product','','',1105,'active'),
 (0,'bom:alias:manage','维护BOM规格与别名词典','button','product','','',1106,'active');
INSERT IGNORE INTO role_permissions(role_id,permission_id)
 SELECT r.id,p.id FROM roles r CROSS JOIN permissions p WHERE r.code IN ('admin','super_admin') AND p.code IN ('bom:parse','bom:alias:manage');
