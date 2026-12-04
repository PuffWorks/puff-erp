-- ============================================================================
-- 079_super_admin_all_permissions_sync.sql
-- PUFF·AIM·ERP 线上首次部署与权限收敛保证
-- 作用：
-- 1. 确保超级管理员 (admin / super_admin) 存在且处于激活可用状态
-- 2. 确保默认密码哈希为 admin123 ($2a$10$yOcqosM6UTLC1GWy0lM/9.R742LAQkGzK26MSI3ICK/QRXhzZ3y36)
-- 3. 确保超管用户与超管角色正确关联
-- 4. 确保超管角色拥有当前系统全部已注册菜单 (100%覆盖)
-- 5. 确保超管角色拥有当前系统全部已注册操作与API权限 (100%覆盖，含075销售中心、076采购中心、077采购退货、078安全水印等)
-- 本脚本具备完全幂等性，可安全重复执行。
-- ============================================================================

-- 1. 确保用户 admin 存在、启用且未软删除
INSERT INTO users (id, username, password_hash, display_name, status, created_at, updated_at)
VALUES (1, 'admin', '$2a$10$yOcqosM6UTLC1GWy0lM/9.R742LAQkGzK26MSI3ICK/QRXhzZ3y36', '系统管理员', 'active', NOW(), NOW())
ON DUPLICATE KEY UPDATE
    password_hash = VALUES(password_hash),
    display_name = VALUES(display_name),
    status = 'active',
    deleted_at = NULL;

-- 2. 确保角色 super_admin 存在、启用且具备全局数据范围
INSERT INTO roles (id, code, name, data_scope, status, remark)
VALUES (1, 'super_admin', '超级管理员', 'all', 'active', '拥有全部菜单、按钮、接口、数据和字段权限')
ON DUPLICATE KEY UPDATE
    name = VALUES(name),
    data_scope = 'all',
    status = 'active',
    deleted_at = NULL;

-- 3. 确保用户 1 拥有角色 1 (super_admin)
INSERT IGNORE INTO user_roles (user_id, role_id)
VALUES (1, 1);

-- 4. 确保角色 1 (super_admin) 拥有所有菜单
INSERT IGNORE INTO role_menus (role_id, menu_id)
SELECT 1, id FROM menus;

-- 5. 确保角色 1 (super_admin) 拥有所有系统权限
INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT 1, id FROM permissions;

-- ============================================================================
-- 验证与状态摘要查询（可在导入时直观输出）
-- ============================================================================
SELECT 
    u.id AS admin_user_id,
    u.username,
    u.status AS user_status,
    r.code AS role_code,
    r.name AS role_name,
    (SELECT COUNT(*) FROM role_menus rm WHERE rm.role_id = r.id) AS granted_menus_count,
    (SELECT COUNT(*) FROM menus) AS total_menus_count,
    (SELECT COUNT(*) FROM role_permissions rp WHERE rp.role_id = r.id) AS granted_permissions_count,
    (SELECT COUNT(*) FROM permissions) AS total_permissions_count
FROM users u
JOIN user_roles ur ON ur.user_id = u.id
JOIN roles r ON r.id = ur.role_id
WHERE u.username = 'admin';
