INSERT INTO menus (id, parent_id, name, path, component, redirect, title, icon, sort) VALUES
(17, 0, 'contract', '/contract', 'LAYOUT', '/contract/dashboard', '合同管理', 'DocumentChecked', 6),
(222, 17, 'contractDashboard', 'dashboard', '/contract/dashboard/index', '', '合同看板', 'DataAnalysis', 1),
(18, 17, 'contractTemplates', 'templates', '/contract/templates/index', '', '合同模板', 'Document', 2),
(19, 17, 'contractList', 'list', '/contract/list/index', '', '合同列表', 'Files', 3),
(223, 17, 'contractApproval', 'approval', '/contract/approval/index', '', '合同审批', 'Finished', 4),
(20, 17, 'contractFiles', 'files', '/contract/files/index', '', '合同附件', 'FolderOpened', 5),
(221, 17, 'contractExpire', 'expire', '/contract/expire/index', '', '合同到期提醒', 'Clock', 6)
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
SELECT r.id, m.id
FROM roles r
JOIN menus m ON m.id IN (222, 223)
WHERE r.code IN ('super_admin', 'admin', 'boss');

INSERT INTO permissions (code, name, permission_type, module, path, method, sort, status) VALUES
('contract:dashboard:view', '合同看板查看', 'menu', 'contract', '/contracts/dashboard/summary', 'GET', 620, 'active'),
('contract:expire:list', '合同到期提醒', 'button', 'contract', '/contracts/expire-reminders', 'GET', 621, 'active')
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
JOIN permissions p ON p.code IN ('contract:dashboard:view', 'contract:expire:list')
WHERE r.code IN ('super_admin', 'admin', 'boss');
