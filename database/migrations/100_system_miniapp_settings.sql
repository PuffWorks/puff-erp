-- ============================================================================
-- 100_system_miniapp_settings.sql
-- Phase 1: 微信小程序配置管理表、用户表微信字段扩展及系统管理菜单与权限
-- ============================================================================

-- 1. 创建小程序系统配置表
CREATE TABLE IF NOT EXISTS `system_miniapp_settings` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `app_id` VARCHAR(64) NOT NULL DEFAULT '' COMMENT '微信小程序 AppID',
  `app_secret` VARCHAR(128) NOT NULL DEFAULT '' COMMENT '微信小程序 AppSecret',
  `original_id` VARCHAR(64) NOT NULL DEFAULT '' COMMENT '小程序原始ID (gh_xxx)',
  `is_enabled` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '是否启用小程序访问 (1:启用, 0:停用)',
  `allow_customer_view` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '允许查看客户CRM (1:是, 0:否)',
  `allow_order_view` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '允许查看订单流转 (1:是, 0:否)',
  `allow_finance_view` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '允许查看财务对账与汇款 (1:是, 0:否)',
  `allow_stock_view` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '允许查看库存现存量 (1:是, 0:否)',
  `allow_aftersales_view` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '允许现场售后与质保验真 (1:是, 0:否)',
  `mask_cost_price` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '强制脱敏采购底价与毛利 (1:强制脱敏, 0:否)',
  `template_order_shipped` VARCHAR(128) NOT NULL DEFAULT '' COMMENT '订单发货提醒模版ID',
  `template_payment_arrived` VARCHAR(128) NOT NULL DEFAULT '' COMMENT '款项认领到账提醒模版ID',
  `updated_by` BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '最后修改人ID',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC COMMENT='系统管理-小程序配置表';

-- 插入默认记录 (单例模式)
INSERT INTO `system_miniapp_settings` (`id`, `is_enabled`, `allow_customer_view`, `allow_order_view`, `allow_finance_view`, `allow_stock_view`, `allow_aftersales_view`, `mask_cost_price`, `updated_by`)
VALUES (1, 1, 1, 1, 1, 1, 1, 1, 1)
ON DUPLICATE KEY UPDATE `id` = `id`;

-- 2. 在 users 表中扩展 wx_openid 与 wx_unionid (无存储过程/无DELIMITER兼容写法)
SET @col_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'users' AND column_name = 'wx_openid');
SET @sql_openid = IF(@col_exists = 0, 'ALTER TABLE `users` ADD COLUMN `wx_openid` VARCHAR(64) NOT NULL DEFAULT \'\' COMMENT \'微信小程序 OpenID\' AFTER `email`', 'SELECT 1');
PREPARE stmt_openid FROM @sql_openid;
EXECUTE stmt_openid;
DEALLOCATE PREPARE stmt_openid;

SET @col_union_exists = (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = 'users' AND column_name = 'wx_unionid');
SET @sql_union = IF(@col_union_exists = 0, 'ALTER TABLE `users` ADD COLUMN `wx_unionid` VARCHAR(64) NOT NULL DEFAULT \'\' COMMENT \'微信开放平台 UnionID\' AFTER `wx_openid`', 'SELECT 1');
PREPARE stmt_union FROM @sql_union;
EXECUTE stmt_union;
DEALLOCATE PREPARE stmt_union;

SET @idx_exists = (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'users' AND index_name = 'idx_users_wx_openid');
SET @sql_idx = IF(@idx_exists = 0, 'ALTER TABLE `users` ADD INDEX `idx_users_wx_openid` (`wx_openid`)', 'SELECT 1');
PREPARE stmt_idx FROM @sql_idx;
EXECUTE stmt_idx;
DEALLOCATE PREPARE stmt_idx;

-- 3. 系统管理下新增【小程序配置】菜单
INSERT INTO `menus` (`parent_id`, `name`, `path`, `component`, `redirect`, `title`, `icon`, `sort`)
SELECT m.id, 'systemMiniappSetting', 'miniapp-setting', '/system/miniapp-setting/index', '', '小程序管理', 'Cellphone', 14
FROM `menus` m
WHERE m.name = 'system' 
  AND NOT EXISTS (SELECT 1 FROM (SELECT `name` FROM `menus`) existing WHERE existing.name = 'systemMiniappSetting');

-- 4. 插入权限码定义
INSERT INTO `permissions` (`parent_id`, `code`, `name`, `permission_type`, `module`, `path`, `method`, `sort`, `status`)
SELECT 0, 'system:miniapp:view', '小程序配置查看', 'api', 'system', '/api/v1/system/miniapp-setting', 'GET', 1970, 'active'
WHERE NOT EXISTS (SELECT 1 FROM `permissions` WHERE `code` = 'system:miniapp:view');

INSERT INTO `permissions` (`parent_id`, `code`, `name`, `permission_type`, `module`, `path`, `method`, `sort`, `status`)
SELECT 0, 'system:miniapp:update', '小程序配置保存', 'api', 'system', '/api/v1/system/miniapp-setting', 'PUT', 1971, 'active'
WHERE NOT EXISTS (SELECT 1 FROM `permissions` WHERE `code` = 'system:miniapp:update');

INSERT INTO `permissions` (`parent_id`, `code`, `name`, `permission_type`, `module`, `path`, `method`, `sort`, `status`)
SELECT 0, 'system:miniapp:test', '小程序连通测试', 'api', 'system', '/api/v1/system/miniapp-setting/test-connection', 'POST', 1972, 'active'
WHERE NOT EXISTS (SELECT 1 FROM `permissions` WHERE `code` = 'system:miniapp:test');

-- 5. 将菜单分配给管理角色
INSERT IGNORE INTO `role_menus` (`role_id`, `menu_id`)
SELECT r.id, m.id 
FROM `roles` r 
JOIN `menus` m ON m.name = 'systemMiniappSetting'
WHERE r.code IN ('super_admin', 'admin', 'boss');

-- 6. 将权限分配给管理角色
INSERT IGNORE INTO `role_permissions` (`role_id`, `permission_id`)
SELECT r.id, p.id 
FROM `roles` r 
CROSS JOIN `permissions` p
WHERE r.code IN ('super_admin', 'admin', 'boss') 
  AND p.code IN ('system:miniapp:view', 'system:miniapp:update', 'system:miniapp:test');
