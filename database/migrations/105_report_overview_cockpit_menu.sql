-- 105_report_overview_cockpit_menu.sql
-- 报表中心：经营驾驶舱 (overviewReport) 菜单与权限补全

-- 1. 调整报表中心父菜单默认跳转至经营驾驶舱
UPDATE `menus` SET `redirect` = '/reports/overview' WHERE `id` = 44 AND `name` = 'reports';

-- 2. 插入或更新经营驾驶舱菜单项 (ID: 256, sort: 0)
INSERT INTO `menus` (`id`, `parent_id`, `name`, `path`, `component`, `redirect`, `title`, `icon`, `sort`)
VALUES (256, 44, 'overviewReport', 'overview', '/reports/overview/index', '', '经营驾驶舱', 'Odometer', 0)
ON DUPLICATE KEY UPDATE
  `parent_id` = 44,
  `name` = 'overviewReport',
  `path` = 'overview',
  `component` = '/reports/overview/index',
  `title` = '经营驾驶舱',
  `icon` = 'Odometer',
  `sort` = 0;

-- 3. 关联角色菜单访问权限
INSERT IGNORE INTO `role_menus` (`role_id`, `menu_id`)
SELECT r.id, 256
FROM `roles` r
WHERE r.code IN (
  'super_admin', 'boss', 'sales_manager', 'sales',
  'purchase_manager', 'warehouse_manager', 'finance',
  'aftersales', 'auditor', 'sales_leader', 'sales_director',
  'jinxiaocun', 'readonly_account'
);

-- 4. 插入经营驾驶舱大盘操作权限
INSERT INTO `permissions` (`id`, `parent_id`, `code`, `name`, `permission_type`, `module`, `path`, `method`, `sort`, `status`)
VALUES
(621, 0, 'overviewReport:view', '经营驾驶舱大盘查看', 'button', '', '', '', 0, 'active'),
(622, 0, 'report:overview:view', '经营驾驶舱大盘查看(兼)', 'button', '', '', '', 0, 'active')
ON DUPLICATE KEY UPDATE `name` = VALUES(`name`), `status` = 'active';

-- 5. 关联各业务角色对经营驾驶舱的查看权限
INSERT IGNORE INTO `role_permissions` (`role_id`, `permission_id`)
SELECT r.id, p.id
FROM `roles` r
CROSS JOIN `permissions` p
WHERE p.code IN ('overviewReport:view', 'report:overview:view')
  AND r.code IN (
    'super_admin', 'boss', 'sales_manager', 'sales',
    'finance', 'auditor', 'sales_leader', 'sales_director',
    'jinxiaocun', 'readonly_account'
  );
