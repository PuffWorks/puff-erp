-- P1 注意项整改：合同审批任务与自动到期提醒
-- 1. contract_approval_tasks 支持“待我审批”按明确任务分配筛选。
-- 2. 自动到期提醒由后端 cron 注册实现，本迁移仅补齐存量待审批合同任务。

CREATE TABLE IF NOT EXISTS contract_approval_tasks (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    contract_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    contract_no VARCHAR(64) NOT NULL DEFAULT '',
    assignee_user_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    status VARCHAR(32) NOT NULL DEFAULT 'pending',
    handled_at DATETIME NULL,
    handled_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
    audit_result VARCHAR(50) NOT NULL DEFAULT '',
    audit_comment VARCHAR(1000) NOT NULL DEFAULT '',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_contract_approval_task_contract (contract_id),
    KEY idx_contract_approval_task_assignee_status (assignee_user_id, status),
    KEY idx_contract_approval_task_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='合同审批任务表' ROW_FORMAT=DYNAMIC;

INSERT INTO contract_approval_tasks (
    contract_id,
    contract_no,
    assignee_user_id,
    status,
    created_at,
    updated_at
)
SELECT
    c.id,
    c.contract_no,
    u.id,
    'pending',
    NOW(),
    NOW()
FROM contracts c
JOIN users u ON u.status = 'active' AND u.deleted_at IS NULL
JOIN user_roles ur ON ur.user_id = u.id
JOIN role_permissions rp ON rp.role_id = ur.role_id
JOIN permissions p ON p.id = rp.permission_id AND p.code = 'contract:audit'
WHERE c.deleted_at IS NULL
  AND c.status = 'pending_approval'
  AND NOT EXISTS (
      SELECT 1
      FROM contract_approval_tasks cat
      WHERE cat.contract_id = c.id
        AND cat.assignee_user_id = u.id
        AND cat.status = 'pending'
  );
