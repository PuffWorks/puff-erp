-- ============================================================================
-- 094_readonly_account_role.sql
-- PUFF·AIM·ERP 全局只读角色与只读账号部署脚本
-- 作用：
-- 1. 新增/确保角色【只读账号】(code: readonly_account) 存在，启用且具备全局数据范围 (data_scope: 'all')
-- 2. 赋予该角色当前系统全部已注册菜单 (100%覆盖，保证可查阅全部业务模块)
-- 3. 赋予该角色系统全部查询、读取与查看权限 (198项只读API/字段/按钮权限，严禁新增/修改/删除/审核/作废等写权限)
-- 4. 确保开箱即用的只读测试用户 readonly (姓名: 只读账号, 默认密码: admin123) 存在并绑定该角色
-- 本脚本具备完全幂等性，可安全重复执行。
-- ============================================================================

-- 1. 确保角色【只读账号】存在、激活且具备全局数据范围 ('all')
INSERT INTO roles (code, name, data_scope, status, remark)
VALUES ('readonly_account', '只读账号', 'all', 'active', '全局只读角色：仅允许查询与查看全部业务数据，严禁任何新增、修改、删除、审核等写操作')
ON DUPLICATE KEY UPDATE
    name = VALUES(name),
    data_scope = 'all',
    status = 'active',
    remark = VALUES(remark),
    deleted_at = NULL;

SET @readonly_role_id = (SELECT id FROM roles WHERE code = 'readonly_account' LIMIT 1);

-- 2. 确保角色拥有系统所有菜单 (118个菜单)，使用户可访问系统全部模块与页面
INSERT IGNORE INTO role_menus (role_id, menu_id)
SELECT @readonly_role_id, id FROM menus;

-- 3. 清理并同步全量只读权限（严格排除所有写操作、审批流动作与受控导出）
DELETE FROM role_permissions WHERE role_id = @readonly_role_id;

INSERT INTO role_permissions (role_id, permission_id)
SELECT @readonly_role_id, p.id
FROM permissions p
WHERE p.status = 'active'
  AND LOWER(p.code) NOT LIKE '%export%'
  AND p.name NOT LIKE '%导出%'
  AND (p.method NOT IN ('POST', 'PUT', 'DELETE', 'PATCH') OR p.method IS NULL OR p.method = '')
  AND LOWER(p.code) NOT REGEXP ':(create|add|update|edit|delete|remove|audit|approve|reject|cancel|submit|confirm|enable|disable|reset|assign|close|convert|complete|process|allocate|transfer|reconcile|import|upload|void|archive|fulfill|checkin|checkout|freeze|unfreeze|decide|adjust|writeoff|follow|setdefault|changestatus|updatecost|updatecode|assignrole|resetpassword|assignowner|handle|resolve|finish|send|receive|apply|createticket)$'
  AND LOWER(p.code) NOT REGEXP ':(import|upload|create|update|delete):'
  AND p.code NOT IN ('system:approval:manage', 'purchase:return:attachment', 'inventory:returnAdjust:attachment')
  AND p.name NOT REGEXP '(新增|创建|编辑|修改|删除|启用|停用|禁用|重置|分配|审核|审批|驳回|反审核|取消|作废|提交|确认|关闭|转销售|完成|处理|核销|反冲|导入|上传|解冻|冻结|调拨|履约|归档|设为默认|指定|跟进|维护|管理|出库确认|申请|寄出|收回|解决|追加|变更|开始履约)';

-- 4. 确保开箱即用的只读测试账号 readonly 存在，初始密码 admin123
INSERT INTO users (username, password_hash, display_name, status, created_at, updated_at)
VALUES ('readonly', '$2a$10$yOcqosM6UTLC1GWy0lM/9.R742LAQkGzK26MSI3ICK/QRXhzZ3y36', '只读账号', 'active', NOW(), NOW())
ON DUPLICATE KEY UPDATE
    display_name = VALUES(display_name),
    status = 'active',
    deleted_at = NULL;

SET @readonly_user_id = (SELECT id FROM users WHERE username = 'readonly' LIMIT 1);

-- 5. 确保 readonly 用户绑定 readonly_account 角色
INSERT IGNORE INTO user_roles (user_id, role_id)
VALUES (@readonly_user_id, @readonly_role_id);

-- ============================================================================
-- 状态与权限校验输出
-- ============================================================================
SELECT 
    r.id AS role_id,
    r.code AS role_code,
    r.name AS role_name,
    r.data_scope,
    (SELECT COUNT(*) FROM role_menus rm WHERE rm.role_id = r.id) AS granted_menus_count,
    (SELECT COUNT(*) FROM menus) AS total_menus_count,
    (SELECT COUNT(*) FROM role_permissions rp WHERE rp.role_id = r.id) AS granted_readonly_permissions_count,
    (SELECT COUNT(*) FROM role_permissions rp JOIN permissions p ON p.id = rp.permission_id 
     WHERE rp.role_id = r.id AND (p.method IN ('POST', 'PUT', 'DELETE', 'PATCH') OR LOWER(p.code) REGEXP ':(create|update|delete|audit)')) AS write_permissions_count
FROM roles r
WHERE r.code = 'readonly_account';
