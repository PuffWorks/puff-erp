-- Primary navigation order. Leave child menus, permissions and routes unchanged.
UPDATE menus
SET sort = CASE name
 WHEN 'dashboard' THEN 10
 WHEN 'approvalCenter' THEN 20
 WHEN 'sales' THEN 30
 WHEN 'inventory' THEN 40
 WHEN 'purchase' THEN 50
 WHEN 'contract' THEN 60
 WHEN 'aftersales' THEN 70
 WHEN 'crm' THEN 80
 WHEN 'finance' THEN 90
 WHEN 'reports' THEN 100
 WHEN 'messageCenter' THEN 110
 WHEN 'notificationCenter' THEN 120
 WHEN 'masterData' THEN 130
 WHEN 'system' THEN 140
 WHEN 'dataImport' THEN 150
 ELSE sort END
WHERE parent_id = 0 AND name IN (
 'dashboard', 'approvalCenter', 'sales', 'inventory', 'purchase',
 'contract', 'aftersales', 'crm', 'finance', 'reports', 'messageCenter',
 'notificationCenter', 'masterData', 'system', 'dataImport'
);
