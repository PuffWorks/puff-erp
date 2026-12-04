-- 统一销售角色的中文名称、说明和权限继承关系。
-- 层级：销售组长 < 销售经理 < 销售总监。
-- 销售经理与销售总监都查看组织范围数据，但总监额外拥有利润/毛利敏感权限。

UPDATE roles
SET name = CASE code
        WHEN 'sales_leader' THEN '销售组长'
        WHEN 'sales_manager' THEN '销售经理'
        WHEN 'sales_director' THEN '销售总监'
        ELSE name
    END,
    data_scope = CASE code
        WHEN 'sales_leader' THEN 'team'
        WHEN 'sales_manager' THEN 'org'
        WHEN 'sales_director' THEN 'org'
        ELSE data_scope
    END,
    remark = CASE code
        WHEN 'sales_leader' THEN '可查看并审批当前销售团队数据'
        WHEN 'sales_manager' THEN '可查看并审批销售部门及下属团队数据'
        WHEN 'sales_director' THEN '可查看销售部门数据及销售毛利，并继承销售经理全部权限'
        ELSE remark
    END
WHERE code IN ('sales_leader', 'sales_manager', 'sales_director');

-- 经理继承组长的全部菜单和权限，避免低级角色反而能够执行更多操作。
INSERT IGNORE INTO role_menus (role_id, menu_id)
SELECT manager.id, leader_menu.menu_id
FROM roles leader
JOIN role_menus leader_menu ON leader_menu.role_id = leader.id
JOIN roles manager ON manager.code = 'sales_manager'
WHERE leader.code = 'sales_leader';

INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT manager.id, leader_permission.permission_id
FROM roles leader
JOIN role_permissions leader_permission ON leader_permission.role_id = leader.id
JOIN roles manager ON manager.code = 'sales_manager'
WHERE leader.code = 'sales_leader';

-- 总监继承经理的全部菜单和权限，同时保留已有的利润/毛利等总监专属权限。
INSERT IGNORE INTO role_menus (role_id, menu_id)
SELECT director.id, manager_menu.menu_id
FROM roles manager
JOIN role_menus manager_menu ON manager_menu.role_id = manager.id
JOIN roles director ON director.code = 'sales_director'
WHERE manager.code = 'sales_manager';

INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT director.id, manager_permission.permission_id
FROM roles manager
JOIN role_permissions manager_permission ON manager_permission.role_id = manager.id
JOIN roles director ON director.code = 'sales_director'
WHERE manager.code = 'sales_manager';
