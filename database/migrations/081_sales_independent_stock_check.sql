-- 独立库存检查页面，不再复用销售订单页面；保留原菜单和权限分配。
UPDATE menus child
LEFT JOIN menus parent ON parent.id = child.parent_id
SET child.component = '/sales/stock-check/index'
WHERE child.name = 'salesStockCheck'
   OR child.path = '/sales/stock-check'
   OR (child.path = 'stock-check' AND parent.name = 'sales');

-- 库存检查所需的只读商品规格、仓库选择器权限。
INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT rp.role_id, selector.id
FROM role_permissions rp
JOIN permissions stock_check ON stock_check.id = rp.permission_id
JOIN permissions selector ON selector.code IN ('sku:list', 'warehouse:list')
WHERE stock_check.code = 'sales:checkStock';
