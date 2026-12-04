-- 077_purchase_return_enhancement.sql
-- 采购退货业务状态增强、原因字段及独立附件权限
-- Apply after 076; safe to rerun.

-- 1. 字段：outbound_status (出库状态)
SET @purchase_return_ddl = IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='inventory_purchase_return_orders' AND column_name='outbound_status')=0, 'ALTER TABLE inventory_purchase_return_orders ADD COLUMN outbound_status VARCHAR(32) NOT NULL DEFAULT ''not_outbound''', 'SELECT 1');
PREPARE purchase_return_stmt FROM @purchase_return_ddl;
EXECUTE purchase_return_stmt;
DEALLOCATE PREPARE purchase_return_stmt;

-- 2. 字段：financial_status (财务应付冲减状态)
SET @purchase_return_ddl = IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='inventory_purchase_return_orders' AND column_name='financial_status')=0, 'ALTER TABLE inventory_purchase_return_orders ADD COLUMN financial_status VARCHAR(32) NOT NULL DEFAULT ''not_adjusted''', 'SELECT 1');
PREPARE purchase_return_stmt FROM @purchase_return_ddl;
EXECUTE purchase_return_stmt;
DEALLOCATE PREPARE purchase_return_stmt;

-- 3. 字段：return_reason (退货原因)
SET @purchase_return_ddl = IF((SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='inventory_purchase_return_orders' AND column_name='return_reason')=0, 'ALTER TABLE inventory_purchase_return_orders ADD COLUMN return_reason VARCHAR(500) NOT NULL DEFAULT ''''', 'SELECT 1');
PREPARE purchase_return_stmt FROM @purchase_return_ddl;
EXECUTE purchase_return_stmt;
DEALLOCATE PREPARE purchase_return_stmt;

-- 4. 回填历史已完成退货的状态
UPDATE inventory_purchase_return_orders
SET outbound_status = 'completed', financial_status = 'adjusted'
WHERE status = 'completed' AND (outbound_status = 'not_outbound' OR financial_status = 'not_adjusted');

-- 回填历史已取消退货的状态
UPDATE inventory_purchase_return_orders
SET outbound_status = 'cancelled', financial_status = 'cancelled'
WHERE status = 'cancelled' AND (outbound_status = 'not_outbound' OR financial_status = 'not_adjusted');

-- 5. 权限补充：purchase:return:confirm, purchase:return:reject, purchase:return:attachment
INSERT INTO permissions(code,name,permission_type,module,path,method,sort,status)
SELECT 'purchase:return:confirm','采购退货出库确认','api','purchase','/api/v1/purchase-returns/:id/confirm','POST',902,'active'
WHERE NOT EXISTS(SELECT 1 FROM permissions WHERE code='purchase:return:confirm');

INSERT INTO permissions(code,name,permission_type,module,path,method,sort,status)
SELECT 'purchase:return:reject','采购退货驳回','api','purchase','/api/v1/purchase-returns/:id/reject','POST',902,'active'
WHERE NOT EXISTS(SELECT 1 FROM permissions WHERE code='purchase:return:reject');

INSERT INTO permissions(code,name,permission_type,module,path,method,sort,status)
SELECT 'purchase:return:attachment','采购退货附件','api','purchase','/api/v1/attachments','*',903,'active'
WHERE NOT EXISTS(SELECT 1 FROM permissions WHERE code='purchase:return:attachment');

-- 6. 赋权给角色
INSERT IGNORE INTO role_permissions(role_id,permission_id)
SELECT r.id,p.id FROM roles r JOIN permissions p
ON p.code IN ('purchase:return:confirm','purchase:return:reject','purchase:return:attachment')
WHERE r.code IN ('super_admin','admin','boss','purchase','purchase_manager');
