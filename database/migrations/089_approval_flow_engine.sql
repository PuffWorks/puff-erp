-- Phase 3: additive schema only. Existing business approval remains unchanged.
-- Published versions, nodes, conditions and snapshots are append-only through the engine.
CREATE TABLE IF NOT EXISTS approval_flow_definitions (
id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
business_type VARCHAR(64) NOT NULL, name VARCHAR(200) NOT NULL,
organization_id BIGINT UNSIGNED NOT NULL DEFAULT 0, enabled TINYINT(1) NOT NULL DEFAULT 0,
current_version_id BIGINT UNSIGNED NOT NULL DEFAULT 0, created_by BIGINT UNSIGNED NOT NULL,
created_at DATETIME(3) NOT NULL, updated_at DATETIME(3) NOT NULL,
KEY idx_flow_business_org (business_type,organization_id,enabled)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS approval_flow_versions (
id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
definition_id BIGINT UNSIGNED NOT NULL, number INT NOT NULL,
spec_json LONGTEXT NOT NULL, digest CHAR(64) NOT NULL, published_by BIGINT UNSIGNED NOT NULL,
created_at DATETIME(3) NOT NULL, UNIQUE KEY uk_flow_version (definition_id,number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS approval_flow_nodes (
id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
version_id BIGINT UNSIGNED NOT NULL, node_key VARCHAR(64) NOT NULL, position INT NOT NULL,
name VARCHAR(200) NOT NULL, mode VARCHAR(16) NOT NULL, ratio INT NOT NULL DEFAULT 0,
auto_result VARCHAR(16) NOT NULL DEFAULT '',
UNIQUE KEY uk_version_node (version_id,node_key), UNIQUE KEY uk_version_position(version_id,position)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS approval_node_approvers (
id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
node_id BIGINT UNSIGNED NOT NULL, position INT NOT NULL, rule_json LONGTEXT NOT NULL,
UNIQUE KEY uk_node_approver_rule(node_id,position)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS approval_node_conditions (
id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
node_id BIGINT UNSIGNED NOT NULL, expression_json LONGTEXT NOT NULL, UNIQUE KEY uk_node_condition(node_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS approval_node_field_policies (
id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
node_id BIGINT UNSIGNED NOT NULL, field_code VARCHAR(64) NOT NULL, access_level VARCHAR(16) NOT NULL,
UNIQUE KEY uk_node_field(node_id,field_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS approval_instances (
id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
definition_id BIGINT UNSIGNED NOT NULL, version_id BIGINT UNSIGNED NOT NULL,
business_type VARCHAR(64) NOT NULL, business_id BIGINT UNSIGNED NOT NULL,
revision VARCHAR(64) COLLATE utf8mb4_bin NOT NULL, applicant_id BIGINT UNSIGNED NOT NULL,
status VARCHAR(16) NOT NULL, current_node INT NOT NULL DEFAULT 0,
plan_json LONGTEXT NOT NULL, created_at DATETIME(3) NOT NULL, updated_at DATETIME(3) NOT NULL,
UNIQUE KEY uk_document_revision(business_type,business_id,revision),
KEY idx_instance_applicant(applicant_id,status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS approval_tasks (
id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
instance_id BIGINT UNSIGNED NOT NULL, node_index INT NOT NULL, position INT NOT NULL,
assignee_id BIGINT UNSIGNED NOT NULL, actor_json LONGTEXT NOT NULL, status VARCHAR(32) NOT NULL,
created_at DATETIME(3) NOT NULL, updated_at DATETIME(3) NOT NULL,
UNIQUE KEY uk_instance_node_user(instance_id,node_index,assignee_id),
KEY idx_task_inbox(assignee_id,status), KEY idx_task_instance(instance_id,node_index,status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS approval_actions (
id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
instance_id BIGINT UNSIGNED NOT NULL, task_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
actor_id BIGINT UNSIGNED NOT NULL DEFAULT 0, kind VARCHAR(32) NOT NULL,
comment VARCHAR(1000) NOT NULL DEFAULT '', request_key VARCHAR(128) COLLATE utf8mb4_bin NOT NULL,
created_at DATETIME(3) NOT NULL, UNIQUE KEY uk_instance_request(instance_id,request_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO permissions(parent_id,code,name,permission_type,module,path,method,sort,status)
SELECT 0,'system:approval:manage','审批流程定义管理','button','system','','',991,'active'
WHERE NOT EXISTS(SELECT 1 FROM permissions WHERE code='system:approval:manage');
INSERT INTO permissions(parent_id,code,name,permission_type,module,path,method,sort,status)
SELECT 0,'approval:task:decide','通用审批任务处理','button','approval','','',992,'active'
WHERE NOT EXISTS(SELECT 1 FROM permissions WHERE code='approval:task:decide');
-- No automatic role grants. Delegation execution is not enabled by this migration.

CREATE TABLE IF NOT EXISTS approval_snapshots (
id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
instance_id BIGINT UNSIGNED NOT NULL, document_json LONGTEXT NOT NULL,
digest CHAR(64) NOT NULL, created_at DATETIME(3) NOT NULL,
UNIQUE KEY uk_instance_snapshot(instance_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS approval_delegations (
id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
principal_id BIGINT UNSIGNED NOT NULL, delegate_id BIGINT UNSIGNED NOT NULL,
business_type VARCHAR(64) NOT NULL, starts_at DATETIME(3) NOT NULL, ends_at DATETIME(3) NOT NULL,
enabled TINYINT(1) NOT NULL DEFAULT 0, reason VARCHAR(1000) NOT NULL,
created_by BIGINT UNSIGNED NOT NULL, created_at DATETIME(3) NOT NULL,
KEY idx_delegation_principal(principal_id,business_type,enabled)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
