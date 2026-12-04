-- 合同阶段五、阶段六补齐：模板预览、订单合同信息、合同报表

INSERT INTO menus (id, parent_id, name, path, component, redirect, title, icon, sort) VALUES
(224, 17, 'contractReports', 'reports', '/contract/reports/index', '', '合同报表', 'TrendCharts', 7)
ON DUPLICATE KEY UPDATE
parent_id = VALUES(parent_id),
name = VALUES(name),
path = VALUES(path),
component = VALUES(component),
redirect = VALUES(redirect),
title = VALUES(title),
icon = VALUES(icon),
sort = VALUES(sort);

INSERT IGNORE INTO role_menus (role_id, menu_id)
SELECT r.id, 224
FROM roles r
WHERE r.code IN ('super_admin', 'admin', 'boss');

INSERT INTO permissions (code, name, permission_type, module, path, method, sort, status) VALUES
('contract:template:preview', '合同模板预览', 'button', 'contract', '/contract/templates/:id/preview', 'GET', 622, 'active'),
('contract:report:view', '合同报表查看', 'menu', 'contract', '/contracts/reports', 'GET', 623, 'active')
ON DUPLICATE KEY UPDATE
name = VALUES(name),
permission_type = VALUES(permission_type),
module = VALUES(module),
path = VALUES(path),
method = VALUES(method),
sort = VALUES(sort),
status = VALUES(status);

INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
JOIN permissions p ON p.code IN ('contract:template:preview', 'contract:report:view')
WHERE r.code IN ('super_admin', 'admin', 'boss');
