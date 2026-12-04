-- Additive migration. Apply before deploying the watermark frontend.
CREATE TABLE IF NOT EXISTS security_watermark_policy (
 id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
 enabled BOOLEAN NOT NULL DEFAULT TRUE,
 phone_mode VARCHAR(16) NOT NULL DEFAULT 'masked',
 light_alpha DOUBLE NOT NULL DEFAULT 0.085,
 dark_alpha DOUBLE NOT NULL DEFAULT 0.065,
 version BIGINT UNSIGNED NOT NULL DEFAULT 1,
 updated_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
 updated_at DATETIME(3) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;
INSERT IGNORE INTO security_watermark_policy (id, updated_at) VALUES (1, UTC_TIMESTAMP(3));

CREATE TABLE IF NOT EXISTS security_watermark_grants (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 trace_code VARCHAR(48) NOT NULL,
 session_ref CHAR(64) NOT NULL,
 subject_user_id BIGINT UNSIGNED NOT NULL,
 operator_user_id BIGINT UNSIGNED NOT NULL,
 organization_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 impersonation_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 canonical_payload TEXT NOT NULL,
 signature VARCHAR(128) NOT NULL,
 key_id VARCHAR(64) NOT NULL,
 policy_version BIGINT UNSIGNED NOT NULL,
 purpose VARCHAR(16) NOT NULL DEFAULT 'screen',
 business_type VARCHAR(64) NOT NULL DEFAULT '',
 business_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 artifact_sha256 CHAR(64) NOT NULL DEFAULT '',
 source_ip VARCHAR(64) NOT NULL DEFAULT '',
 user_agent VARCHAR(500) NOT NULL DEFAULT '',
 issued_at DATETIME(3) NOT NULL,
 expires_at DATETIME(3) NOT NULL,
 revoked_at DATETIME(3) NULL,
 created_at DATETIME(3) NOT NULL,
 UNIQUE KEY uk_watermark_trace (trace_code),
 KEY idx_watermark_session (session_ref),
 KEY idx_watermark_user_time (subject_user_id, issued_at),
 KEY idx_watermark_created (created_at),
 KEY idx_watermark_impersonation (impersonation_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;
CREATE TABLE IF NOT EXISTS security_watermark_revocations (
 session_ref CHAR(64) NOT NULL PRIMARY KEY,
 expires_at DATETIME(3) NOT NULL,
 created_at DATETIME(3) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;
CREATE TABLE IF NOT EXISTS security_watermark_events (
 id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
 operator_user_id BIGINT UNSIGNED NOT NULL,
 subject_user_id BIGINT UNSIGNED NOT NULL,
 trace_code VARCHAR(48) NOT NULL DEFAULT '',
 event_type VARCHAR(32) NOT NULL,
 detail TEXT NOT NULL,
 created_at DATETIME(3) NOT NULL,
 KEY idx_watermark_events_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;
INSERT INTO permissions (parent_id, code, name, permission_type, module, path, method, sort, status)
SELECT 0, 'system:watermark:trace', '水印追踪查询', 'button', 'system', '/api/v1/system/watermark-traces/:trace_code', 'GET', 990, 'active'
WHERE NOT EXISTS (SELECT 1 FROM permissions WHERE code='system:watermark:trace');
INSERT INTO permissions (parent_id, code, name, permission_type, module, path, method, sort, status)
SELECT 0, 'system:watermark:config', '水印策略配置', 'button', 'system', '/api/v1/system/watermark-policy', 'PUT', 991, 'active'
WHERE NOT EXISTS (SELECT 1 FROM permissions WHERE code='system:watermark:config');
INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r JOIN permissions p ON p.code IN ('system:watermark:trace','system:watermark:config')
WHERE r.code='super_admin';
