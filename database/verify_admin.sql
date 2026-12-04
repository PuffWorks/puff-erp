-- ============================================================================
-- verify_admin.sql
-- PUFF·AIM·ERP 数据库管理员账号自检与密码快速重置脚本
-- 使用方法：
--   mysql -u root -p hardware_erp_mvp < verify_admin.sql
-- ============================================================================

-- 1. 查看管理员账号状态
SELECT 
    '=== 1. 用户基本信息 ===' AS check_step;
SELECT 
    id,
    username,
    display_name,
    status,
    IF(password_hash = '$2a$10$yOcqosM6UTLC1GWy0lM/9.R742LAQkGzK26MSI3ICK/QRXhzZ3y36', 'MATCH_ADMIN123 (可用)', 'MODIFIED_OR_CUSTOM') AS password_check,
    deleted_at,
    created_at,
    updated_at
FROM users
WHERE username = 'admin';

-- 2. 查看绑定的角色
SELECT 
    '=== 2. 用户绑定角色 ===' AS check_step;
SELECT 
    u.username,
    r.id AS role_id,
    r.code AS role_code,
    r.name AS role_name,
    r.data_scope,
    r.status AS role_status
FROM users u
JOIN user_roles ur ON ur.user_id = u.id
JOIN roles r ON r.id = ur.role_id
WHERE u.username = 'admin';

-- 3. 查看权限覆盖率统计
SELECT 
    '=== 3. 权限与菜单覆盖率统计 ===' AS check_step;
SELECT 
    (SELECT COUNT(*) FROM menus) AS total_system_menus,
    (SELECT COUNT(*) FROM role_menus WHERE role_id = 1) AS admin_granted_menus,
    (SELECT COUNT(*) FROM permissions) AS total_system_permissions,
    (SELECT COUNT(*) FROM role_permissions WHERE role_id = 1) AS admin_granted_permissions;

-- 4. 如需重置管理员账号为默认状态 (admin / admin123)，请取消下方注释并执行：
/*
UPDATE users
SET password_hash = '$2a$10$yOcqosM6UTLC1GWy0lM/9.R742LAQkGzK26MSI3ICK/QRXhzZ3y36',
    status = 'active',
    deleted_at = NULL
WHERE username = 'admin';

INSERT IGNORE INTO user_roles (user_id, role_id) VALUES (1, 1);
INSERT IGNORE INTO role_menus (role_id, menu_id) SELECT 1, id FROM menus;
INSERT IGNORE INTO role_permissions (role_id, permission_id) SELECT 1, id FROM permissions;
*/
