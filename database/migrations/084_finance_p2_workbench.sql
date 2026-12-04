-- ============================================================================
-- 084_finance_p2_workbench.sql
-- 财务系统 P2 阶段：财务统一工作台与决策中心 (Workbench & Decision Center)
-- ============================================================================

-- 1. 增量权限码
INSERT INTO permissions(code, name, permission_type, module, path, method, sort, status) VALUES
('finance:workbench:view', '财务工作台查看', 'api', 'finance', '/api/v1/finance/workbench', 'GET', 1420, 'active'),
('finance:payment:approve', '付款申请审批', 'api', 'finance', '/api/v1/finance/payments/:id/approve', 'POST', 1421, 'active'),
('finance:payment:confirm', '出纳打款确认', 'api', 'finance', '/api/v1/finance/payments/:id/confirm', 'POST', 1422, 'active'),
('finance:payment:reject', '付款申请驳回', 'api', 'finance', '/api/v1/finance/payments/:id/reject', 'POST', 1423, 'active'),
('finance:amount:view', '查看未脱敏金额', 'api', 'finance', '/api/v1/finance/amount-view', 'GET', 1424, 'active')
ON DUPLICATE KEY UPDATE name=VALUES(name), path=VALUES(path), status=VALUES(status);

INSERT IGNORE INTO role_permissions(role_id, permission_id) 
SELECT r.id, p.id FROM roles r JOIN permissions p ON p.code IN (
    'finance:workbench:view', 'finance:payment:approve', 'finance:payment:confirm', 'finance:payment:reject', 'finance:amount:view'
) WHERE r.code IN ('super_admin', 'admin', 'boss', 'finance');

-- 2. 更新财务管理主菜单默认重定向至工作台
UPDATE menus SET redirect = '/finance/dashboard' WHERE name = 'finance';

-- 3. 增量财务工作台菜单项
INSERT INTO menus(parent_id, name, path, component, redirect, title, icon, sort)
SELECT id, 'financeDashboard', 'dashboard', '/finance/dashboard/index', '', '财务工作台', 'Odometer', 0 
FROM menus WHERE name='finance' AND NOT EXISTS(SELECT 1 FROM (SELECT name FROM menus) existing WHERE existing.name='financeDashboard');

INSERT IGNORE INTO role_menus(role_id, menu_id)
SELECT r.id, m.id FROM roles r JOIN menus m ON m.name = 'financeDashboard'
WHERE r.code IN ('super_admin', 'admin', 'boss', 'finance');
