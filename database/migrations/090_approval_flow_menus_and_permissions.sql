-- ============================================================================
-- 090_approval_flow_menus_and_permissions.sql
-- Phase 3: 审批流程定义与审批中心菜单及权限闭环
-- ============================================================================

-- 1. 确保权限码存在并分配给角色
INSERT INTO permissions(parent_id, code, name, permission_type, module, path, method, sort, status)
SELECT 0, 'system:approval:manage', '审批流程定义管理', 'button', 'system', '', '', 991, 'active'
WHERE NOT EXISTS(SELECT 1 FROM permissions WHERE code='system:approval:manage');

INSERT INTO permissions(parent_id, code, name, permission_type, module, path, method, sort, status)
SELECT 0, 'approval:task:decide', '通用审批任务处理', 'button', 'approval', '', '', 992, 'active'
WHERE NOT EXISTS(SELECT 1 FROM permissions WHERE code='approval:task:decide');

INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r CROSS JOIN permissions p
WHERE r.code IN ('super_admin', 'admin', 'boss', 'sales', 'sales_leader', 'sales_director', 'sales_manager', 'purchase_manager', 'warehouse_manager', 'finance', 'purchase', 'warehouse', 'aftersales', 'jinxiaocun') 
  AND p.code = 'system:approval:manage';

INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r CROSS JOIN permissions p
WHERE r.code IN ('super_admin', 'admin', 'boss', 'sales', 'sales_leader', 'sales_director', 'sales_manager', 'purchase_manager', 'warehouse_manager', 'finance', 'purchase', 'warehouse', 'aftersales', 'jinxiaocun')
  AND p.code = 'approval:task:decide';

INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT 1, id FROM permissions WHERE code IN ('system:approval:manage', 'approval:task:decide');

-- 2. 系统管理下的【审批流程】菜单
INSERT INTO menus (parent_id, name, path, component, redirect, title, icon, sort)
SELECT m.id, 'approvalFlow', 'approval-flow', '/system/approval-flow/index', '', '审批流程', 'Operation', 90
FROM menus m
WHERE m.name = 'system' AND NOT EXISTS (SELECT 1 FROM (SELECT name FROM menus) existing WHERE existing.name = 'approvalFlow');

INSERT IGNORE INTO role_menus (role_id, menu_id)
SELECT r.id, m.id FROM roles r JOIN menus m ON m.name = 'approvalFlow'
WHERE r.code IN ('super_admin', 'admin', 'boss', 'sales', 'sales_leader', 'sales_director', 'sales_manager', 'purchase_manager', 'warehouse_manager', 'finance', 'purchase', 'warehouse', 'aftersales', 'jinxiaocun');

-- 3. 顶级【审批中心】菜单及子菜单【待办与已办】
INSERT INTO menus (parent_id, name, path, component, redirect, title, icon, sort)
SELECT 0, 'approvalCenter', '/approval', 'LAYOUT', '/approval/tasks', '审批中心', 'Checked', 5
WHERE NOT EXISTS (SELECT 1 FROM menus WHERE name = 'approvalCenter');

-- 兼容可能之前插入 component 为空的情况，将其修正为 LAYOUT
UPDATE menus SET component = 'LAYOUT' WHERE name = 'approvalCenter' AND (component = '' OR component IS NULL);

INSERT INTO menus (parent_id, name, path, component, redirect, title, icon, sort)
SELECT p.id, 'approvalTasks', 'tasks', '/approval/tasks/index', '', '待办与已办', 'Tickets', 1
FROM menus p
WHERE p.name = 'approvalCenter' AND NOT EXISTS (SELECT 1 FROM (SELECT name FROM menus) existing WHERE existing.name = 'approvalTasks');

INSERT IGNORE INTO role_menus (role_id, menu_id)
SELECT r.id, m.id FROM roles r JOIN menus m ON m.name IN ('approvalCenter', 'approvalTasks')
WHERE r.code IN ('super_admin', 'admin', 'boss', 'sales', 'sales_leader', 'sales_director', 'sales_manager', 'purchase_manager', 'warehouse_manager', 'finance', 'purchase', 'warehouse', 'aftersales', 'jinxiaocun');

-- 确保超级管理员 (role_id = 1) 拥有审批相关全部菜单
INSERT IGNORE INTO role_menus (role_id, menu_id)
SELECT 1, id FROM menus WHERE name IN ('approvalCenter', 'approvalTasks', 'approvalFlow');
