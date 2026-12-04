-- 087_sync_role16_permissions.sql
-- 为进销存角色（ID: 16）基于已选菜单补齐对应功能与基础权限（包含工作台看板与消息待办权限）

DELETE FROM role_permissions WHERE role_id = 16;

INSERT INTO role_permissions (role_id, permission_id)
SELECT 16, p.id
FROM permissions p
WHERE p.permission_type != 'field'
  AND (
    p.module IN (
      'dashboard', 'message',
      'product', 'sku', 'supplier', 'warehouse', 'brand',
      'sales', 'quotation', 'project',
      'purchase',
      'inventory', 'serial', 'base',
      'report',
      'system'
    )
    OR p.code LIKE 'dashboard:%'
    OR p.code LIKE 'message:%'
    OR p.code LIKE 'product:%'
    OR p.code LIKE 'sku:%'
    OR p.code LIKE 'supplier:%'
    OR p.code LIKE 'warehouse:%'
    OR p.code LIKE 'brand:%'
    OR p.code LIKE 'sales:%'
    OR p.code LIKE 'quotation:%'
    OR p.code LIKE 'project:%'
    OR p.code LIKE 'purchase:%'
    OR p.code LIKE 'inventory:%'
    OR p.code LIKE 'serial:%'
    OR p.code LIKE 'base:%'
    OR p.code LIKE 'report:%'
    OR p.code LIKE 'system:%'
  );
