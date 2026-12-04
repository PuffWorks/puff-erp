-- Migration: 103_query_composite_indexes.sql
-- Description: 为核心单据与流水表补充高频业务查询组合索引，消除慢查询隐患

-- 1. 销售订单 (sales_orders)
-- 适用场景：列表页「按状态筛选 + 按创建时间倒序」、「按客户查询关联订单」
SET @exist := (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'sales_orders' AND index_name = 'idx_so_status_created');
SET @sql := IF(@exist = 0, 'ALTER TABLE sales_orders ADD INDEX idx_so_status_created (status, created_at)', 'SELECT "idx_so_status_created already exists"');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @exist := (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'sales_orders' AND index_name = 'idx_so_customer_status');
SET @sql := IF(@exist = 0, 'ALTER TABLE sales_orders ADD INDEX idx_so_customer_status (customer_id, status)', 'SELECT "idx_so_customer_status already exists"');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2. 采购订单 (purchase_orders)
-- 适用场景：采购中心「按状态筛选 + 时间排序」、「供应商单据追踪」
SET @exist := (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'purchase_orders' AND index_name = 'idx_po_status_created');
SET @sql := IF(@exist = 0, 'ALTER TABLE purchase_orders ADD INDEX idx_po_status_created (status, created_at)', 'SELECT "idx_po_status_created already exists"');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @exist := (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'purchase_orders' AND index_name = 'idx_po_supplier_status');
SET @sql := IF(@exist = 0, 'ALTER TABLE purchase_orders ADD INDEX idx_po_supplier_status (supplier_id, status)', 'SELECT "idx_po_supplier_status already exists"');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 3. 合同管理 (contracts)
-- 适用场景：合同台账「状态 + 签署时间复合检索」、「客户关联合同」
SET @exist := (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'contracts' AND index_name = 'idx_contract_status_created');
SET @sql := IF(@exist = 0, 'ALTER TABLE contracts ADD INDEX idx_contract_status_created (status, created_at)', 'SELECT "idx_contract_status_created already exists"');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @exist := (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'contracts' AND index_name = 'idx_contract_cust_status');
SET @sql := IF(@exist = 0, 'ALTER TABLE contracts ADD INDEX idx_contract_cust_status (customer_id, status)', 'SELECT "idx_contract_cust_status already exists"');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 4. 库存记录与流水 (inventory_records)
-- 适用场景：出入库明细流水「业务类型 + 时间检索」、「SKU 库存变动追踪」
SET @exist := (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'inventory_records' AND index_name = 'idx_inv_rec_biz_created');
SET @sql := IF(@exist = 0, 'ALTER TABLE inventory_records ADD INDEX idx_inv_rec_biz_created (biz_type, created_at)', 'SELECT "idx_inv_rec_biz_created already exists"');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @exist := (SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema = DATABASE() AND table_name = 'inventory_records' AND index_name = 'idx_inv_rec_sku_created');
SET @sql := IF(@exist = 0, 'ALTER TABLE inventory_records ADD INDEX idx_inv_rec_sku_created (sku_id, created_at)', 'SELECT "idx_inv_rec_sku_created already exists"');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
