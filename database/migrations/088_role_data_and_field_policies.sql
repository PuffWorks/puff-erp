CREATE TABLE IF NOT EXISTS role_data_scope_orgs (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
 role_id BIGINT UNSIGNED NOT NULL,
 organization_id BIGINT UNSIGNED NOT NULL,
 include_children TINYINT(1) NOT NULL DEFAULT 0,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 PRIMARY KEY (id),
 UNIQUE KEY uk_role_scope_org (role_id, organization_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS role_field_policies (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
 role_id BIGINT UNSIGNED NOT NULL,
 module_code VARCHAR(64) NOT NULL,
 field_code VARCHAR(128) NOT NULL,
 scene VARCHAR(16) NOT NULL,
 access_level VARCHAR(16) NOT NULL,
 PRIMARY KEY (id),
 UNIQUE KEY uk_role_field_scene (role_id, module_code, field_code(64), scene)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO permissions (parent_id,code,name,permission_type,module,path,method,sort,status)
SELECT 0,'contract:export','合同受控导出','button','contract','/api/v1/contracts/export','GET',990,'active'
WHERE NOT EXISTS (SELECT 1 FROM permissions WHERE code='contract:export');
-- No automatic grants: administrators must explicitly assign export permission.
