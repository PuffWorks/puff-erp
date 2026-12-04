-- 完整版销售管理：状态字段、缺货需求、跟踪、异常、换货、项目交付

DROP PROCEDURE IF EXISTS add_sales_center_column_if_missing;
DELIMITER $$
CREATE PROCEDURE add_sales_center_column_if_missing(
    IN p_table_name VARCHAR(64),
    IN p_column_name VARCHAR(64),
    IN p_column_definition TEXT,
    IN p_after_column VARCHAR(64)
)
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = DATABASE()
          AND table_name = p_table_name
          AND column_name = p_column_name
    ) THEN
        SET @ddl = CONCAT(
            'ALTER TABLE `', p_table_name, '` ADD COLUMN `', p_column_name, '` ',
            p_column_definition,
            IF(p_after_column IS NULL OR p_after_column = '', '', CONCAT(' AFTER `', p_after_column, '`'))
        );
        PREPARE stmt FROM @ddl;
        EXECUTE stmt;
        DEALLOCATE PREPARE stmt;
    END IF;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS add_sales_center_index_if_missing;
DELIMITER $$
CREATE PROCEDURE add_sales_center_index_if_missing(
    IN p_table_name VARCHAR(64),
    IN p_index_name VARCHAR(64),
    IN p_index_columns TEXT
)
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.statistics
        WHERE table_schema = DATABASE()
          AND table_name = p_table_name
          AND index_name = p_index_name
    ) THEN
        SET @ddl = CONCAT('ALTER TABLE `', p_table_name, '` ADD INDEX `', p_index_name, '` (', p_index_columns, ')');
        PREPARE stmt FROM @ddl;
        EXECUTE stmt;
        DEALLOCATE PREPARE stmt;
    END IF;
END$$
DELIMITER ;

CALL add_sales_center_column_if_missing('sales_orders', 'outbound_status', 'VARCHAR(32) NOT NULL DEFAULT ''not_outbound'' COMMENT ''出库状态''', 'purchase_status');
CALL add_sales_center_column_if_missing('sales_orders', 'payment_status', 'VARCHAR(32) NOT NULL DEFAULT ''unpaid'' COMMENT ''收款状态''', 'outbound_status');
CALL add_sales_center_column_if_missing('sales_orders', 'contract_status', 'VARCHAR(32) NOT NULL DEFAULT ''none'' COMMENT ''合同状态''', 'payment_status');
CALL add_sales_center_column_if_missing('sales_orders', 'return_status', 'VARCHAR(32) NOT NULL DEFAULT ''none'' COMMENT ''退货状态''', 'contract_status');
CALL add_sales_center_column_if_missing('sales_orders', 'aftersales_status', 'VARCHAR(32) NOT NULL DEFAULT ''none'' COMMENT ''售后状态''', 'return_status');
CALL add_sales_center_column_if_missing('sales_orders', 'invoice_status', 'VARCHAR(32) NOT NULL DEFAULT ''none'' COMMENT ''开票状态''', 'aftersales_status');
CALL add_sales_center_index_if_missing('sales_orders', 'idx_sales_orders_execution_status', '`outbound_status`,`payment_status`,`contract_status`');

CALL add_sales_center_column_if_missing('quotations', 'valid_until', 'DATETIME NULL COMMENT ''报价有效期''', 'confirmed_at');
CALL add_sales_center_column_if_missing('quotations', 'tracking_status', 'VARCHAR(32) NOT NULL DEFAULT ''new'' COMMENT ''报价跟踪状态''', 'valid_until');
CALL add_sales_center_column_if_missing('quotations', 'low_margin_flag', 'TINYINT(1) NOT NULL DEFAULT 0 COMMENT ''低毛利标记''', 'tracking_status');
CALL add_sales_center_index_if_missing('quotations', 'idx_quotations_valid_until', '`valid_until`');
CALL add_sales_center_index_if_missing('quotations', 'idx_quotations_tracking_status', '`tracking_status`');

CREATE TABLE IF NOT EXISTS sales_purchase_demands (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    demand_no VARCHAR(64) NOT NULL UNIQUE COMMENT '需求编号',
    source_type VARCHAR(32) NOT NULL DEFAULT 'sales_shortage' COMMENT '来源类型',
    source_order_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '来源销售订单ID',
    source_order_no VARCHAR(64) NOT NULL DEFAULT '' COMMENT '来源销售订单号',
    customer_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '客户ID',
    customer_name VARCHAR(128) NOT NULL DEFAULT '' COMMENT '客户名称',
    project_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '项目ID',
    project_name VARCHAR(128) NOT NULL DEFAULT '' COMMENT '项目名称',
    product_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '商品ID',
    sku_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'SKU ID',
    sku_code VARCHAR(100) NOT NULL DEFAULT '' COMMENT 'SKU编码',
    sku_name VARCHAR(128) NOT NULL DEFAULT '' COMMENT 'SKU名称',
    sku_spec VARCHAR(255) NOT NULL DEFAULT '' COMMENT 'SKU规格',
    unit VARCHAR(32) NOT NULL DEFAULT '' COMMENT '单位',
    demand_qty DECIMAL(18,4) NOT NULL DEFAULT 0 COMMENT '需求数量',
    purchased_qty DECIMAL(18,4) NOT NULL DEFAULT 0 COMMENT '已采购数量',
    pending_purchase_qty DECIMAL(18,4) NOT NULL DEFAULT 0 COMMENT '待采购数量',
    inbound_qty DECIMAL(18,4) NOT NULL DEFAULT 0 COMMENT '已入库数量',
    suggested_supplier_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '建议供应商ID',
    suggested_supplier_name VARCHAR(128) NOT NULL DEFAULT '' COMMENT '建议供应商',
    demand_status VARCHAR(32) NOT NULL DEFAULT 'pending_purchase' COMMENT '需求状态',
    purchase_status VARCHAR(32) NOT NULL DEFAULT 'pending' COMMENT '采购状态',
    owner_user_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '销售负责人',
    owner_org_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '销售团队',
    created_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
    updated_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at DATETIME NULL,
    KEY idx_sales_demands_source (source_order_id, sku_id, demand_status),
    KEY idx_sales_demands_status (demand_status, purchase_status),
    KEY idx_sales_demands_owner (owner_user_id, owner_org_id),
    KEY idx_sales_demands_deleted_at (deleted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='销售缺货需求' ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS sales_tracking_logs (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    sales_order_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    sales_order_no VARCHAR(64) NOT NULL DEFAULT '',
    tracking_type VARCHAR(32) NOT NULL DEFAULT 'general',
    content VARCHAR(1000) NOT NULL DEFAULT '',
    next_action VARCHAR(255) NOT NULL DEFAULT '',
    next_follow_time DATETIME NULL,
    operator_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    operator_name VARCHAR(64) NOT NULL DEFAULT '',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY idx_sales_tracking_order (sales_order_id, created_at),
    KEY idx_sales_tracking_next (next_follow_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='销售跟踪记录' ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS sales_exceptions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    exception_no VARCHAR(64) NOT NULL UNIQUE,
    exception_type VARCHAR(64) NOT NULL DEFAULT '',
    source_type VARCHAR(64) NOT NULL DEFAULT '',
    source_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    source_no VARCHAR(64) NOT NULL DEFAULT '',
    customer_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    customer_name VARCHAR(128) NOT NULL DEFAULT '',
    project_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    project_name VARCHAR(128) NOT NULL DEFAULT '',
    description VARCHAR(1000) NOT NULL DEFAULT '',
    status VARCHAR(32) NOT NULL DEFAULT 'open',
    handler_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    handler_name VARCHAR(64) NOT NULL DEFAULT '',
    handled_at DATETIME NULL,
    remark VARCHAR(1000) NOT NULL DEFAULT '',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at DATETIME NULL,
    KEY idx_sales_exceptions_source (source_type, source_id),
    KEY idx_sales_exceptions_status (status, exception_type),
    KEY idx_sales_exceptions_deleted_at (deleted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='销售异常' ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS project_delivery_nodes (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    project_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    project_name VARCHAR(128) NOT NULL DEFAULT '',
    customer_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    customer_name VARCHAR(128) NOT NULL DEFAULT '',
    sales_order_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    sales_order_no VARCHAR(64) NOT NULL DEFAULT '',
    node_name VARCHAR(64) NOT NULL DEFAULT '',
    node_status VARCHAR(32) NOT NULL DEFAULT 'pending',
    plan_finish_time DATETIME NULL,
    actual_finish_time DATETIME NULL,
    owner_user_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    owner_user_name VARCHAR(64) NOT NULL DEFAULT '',
    remark VARCHAR(500) NOT NULL DEFAULT '',
    created_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
    updated_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at DATETIME NULL,
    KEY idx_project_delivery_project (project_id, node_status),
    KEY idx_project_delivery_order (sales_order_id),
    KEY idx_project_delivery_deleted_at (deleted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='项目交付节点' ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS sales_exchange_orders (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    exchange_no VARCHAR(64) NOT NULL UNIQUE,
    sales_order_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    sales_order_no VARCHAR(64) NOT NULL DEFAULT '',
    customer_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    customer_name VARCHAR(128) NOT NULL DEFAULT '',
    source_return_order_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    source_return_no VARCHAR(64) NOT NULL DEFAULT '',
    outbound_order_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    outbound_order_no VARCHAR(64) NOT NULL DEFAULT '',
    reason VARCHAR(500) NOT NULL DEFAULT '',
    status VARCHAR(32) NOT NULL DEFAULT 'draft',
    owner_user_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    owner_org_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    created_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
    updated_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at DATETIME NULL,
    KEY idx_sales_exchange_order (sales_order_id),
    KEY idx_sales_exchange_status (status),
    KEY idx_sales_exchange_deleted_at (deleted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='销售换货单' ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS sales_exchange_order_items (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    exchange_order_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    line_no INT NOT NULL DEFAULT 1,
    return_sku_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    return_sku_name VARCHAR(128) NOT NULL DEFAULT '',
    return_sn_code VARCHAR(100) NOT NULL DEFAULT '',
    outbound_sku_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
    outbound_sku_name VARCHAR(128) NOT NULL DEFAULT '',
    outbound_sn_code VARCHAR(100) NOT NULL DEFAULT '',
    quantity DECIMAL(18,4) NOT NULL DEFAULT 0,
    unit VARCHAR(32) NOT NULL DEFAULT '',
    remark VARCHAR(500) NOT NULL DEFAULT '',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    KEY idx_sales_exchange_items_order (exchange_order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='销售换货明细' ROW_FORMAT=DYNAMIC;

CALL add_sales_center_column_if_missing('purchase_orders', 'source_demand_id', 'BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT ''来源缺货需求ID''', 'source_sales_order_id');
CALL add_sales_center_column_if_missing('purchase_order_items', 'source_demand_id', 'BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT ''来源缺货需求ID''', 'purchase_order_id');
CALL add_sales_center_index_if_missing('purchase_orders', 'idx_purchase_orders_demand', '`source_demand_id`');
CALL add_sales_center_index_if_missing('purchase_order_items', 'idx_purchase_items_demand', '`source_demand_id`');

INSERT INTO permissions (code, name, permission_type, module, path, method, sort, status)
SELECT code, name, permission_type, module, path, method, sort, 'active'
FROM (
    SELECT 'sales:dashboard:view' code, '销售工作台查看' name, 'api' permission_type, 'sales' module, '/api/v1/sales/dashboard' path, 'GET' method, 830 sort UNION ALL
    SELECT 'sales:demand:list', '缺货需求列表', 'api', 'sales', '/api/v1/sales-purchase-demands', 'GET', 831 UNION ALL
    SELECT 'sales:demand:view', '缺货需求查看', 'api', 'sales', '/api/v1/sales-purchase-demands/:id', 'GET', 832 UNION ALL
    SELECT 'sales:demand:create', '生成缺货需求', 'api', 'sales', '/api/v1/sales-orders/:id/create-purchase-demands', 'POST', 833 UNION ALL
    SELECT 'sales:demand:close', '关闭缺货需求', 'api', 'sales', '/api/v1/sales-purchase-demands/:id/close', 'POST', 834 UNION ALL
    SELECT 'sales:outbound:list', '销售出库视图列表', 'api', 'sales', '/api/v1/sales-outbounds', 'GET', 835 UNION ALL
    SELECT 'sales:outbound:view', '销售出库视图查看', 'api', 'sales', '/api/v1/sales-outbounds/:id', 'GET', 836 UNION ALL
    SELECT 'sales:tracking:list', '销售跟踪列表', 'api', 'sales', '/api/v1/sales-tracking', 'GET', 837 UNION ALL
    SELECT 'sales:tracking:update', '销售跟踪记录', 'api', 'sales', '/api/v1/sales-tracking', 'POST', 838 UNION ALL
    SELECT 'sales:paymentTracking:list', '回款跟踪列表', 'api', 'sales', '/api/v1/sales-payment-tracking', 'GET', 839 UNION ALL
    SELECT 'sales:exception:list', '销售异常列表', 'api', 'sales', '/api/v1/sales-exceptions', 'GET', 840 UNION ALL
    SELECT 'sales:exception:handle', '销售异常处理', 'api', 'sales', '/api/v1/sales-exceptions/:id/handle', 'POST', 841 UNION ALL
    SELECT 'sales:exchange:list', '销售换货列表', 'api', 'sales', '/api/v1/sales-exchanges', 'GET', 842 UNION ALL
    SELECT 'sales:exchange:create', '新增销售换货', 'api', 'sales', '/api/v1/sales-exchanges', 'POST', 843 UNION ALL
    SELECT 'sales:exchange:view', '查看销售换货', 'api', 'sales', '/api/v1/sales-exchanges/:id', 'GET', 844 UNION ALL
    SELECT 'sales:exchange:update', '更新销售换货', 'api', 'sales', '/api/v1/sales-exchanges/:id', 'POST', 845 UNION ALL
    SELECT 'sales:exchange:confirm', '确认销售换货', 'api', 'sales', '/api/v1/sales-exchanges/:id/confirm', 'POST', 846 UNION ALL
    SELECT 'sales:project:delivery', '项目交付管理', 'api', 'sales', '/api/v1/project-delivery-nodes', 'GET', 847 UNION ALL
    SELECT 'sales:project:delivery:update', '项目交付更新', 'api', 'sales', '/api/v1/project-delivery-nodes/:id', 'PUT', 848 UNION ALL
    SELECT 'sales:customer:view', '客户销售视图', 'api', 'sales', '/api/v1/customers/:id/sales-view', 'GET', 849
) p
WHERE NOT EXISTS (SELECT 1 FROM permissions existing WHERE existing.code = p.code);

INSERT INTO number_rules (biz_type, display_name, prefix, date_format, sequence_length, status)
SELECT biz_type, display_name, prefix, '20060102', 4, 'active'
FROM (
    SELECT 'sales_demand' biz_type, '销售缺货需求' display_name, 'XQ' prefix UNION ALL
    SELECT 'sales_exception', '销售异常', 'XSYC' UNION ALL
    SELECT 'sales_exchange', '销售换货', 'XSHH'
) r
WHERE NOT EXISTS (SELECT 1 FROM number_rules nr WHERE nr.biz_type = r.biz_type);

INSERT INTO menus (parent_id, name, path, component, redirect, title, icon, sort)
SELECT parent.id, item.name, item.path, item.component, '', item.title, item.icon, item.sort
FROM menus parent
JOIN (
    SELECT 'salesDashboard' name, 'dashboard' path, '/sales/dashboard/index' component, '销售工作台' title, 'DataAnalysis' icon, 0 sort UNION ALL
    SELECT 'quotationTracking', 'quotation-tracking', '/quotation/index', '报价跟踪', 'TrendCharts', 2 UNION ALL
    SELECT 'quotationApproval', 'quotation-approval', '/quotation/index', '报价审批', 'Checked', 3 UNION ALL
    SELECT 'salesOrderApproval', 'order-approval', '/sales/index', '销售订单审批', 'Finished', 3 UNION ALL
    SELECT 'salesStockCheck', 'stock-check', '/sales/index', '库存检查', 'Box', 4 UNION ALL
    SELECT 'salesDemands', 'demands', '/sales/demands/index', '缺货需求', 'Warning', 4 UNION ALL
    SELECT 'salesOutbounds', 'outbounds', '/sales/outbounds/index', '销售出库', 'Position', 5 UNION ALL
    SELECT 'salesReturns', 'returns', '/sales/returns/index', '销售退货', 'RefreshLeft', 6 UNION ALL
    SELECT 'salesExchanges', 'exchanges', '/sales/exchanges/index', '销售换货', 'Switch', 7 UNION ALL
    SELECT 'salesTracking', 'tracking', '/sales/tracking/index', '销售跟踪', 'Aim', 8 UNION ALL
    SELECT 'salesPaymentTracking', 'payment-tracking', '/sales/payment-tracking/index', '回款跟踪', 'Money', 9 UNION ALL
    SELECT 'salesContracts', 'contracts', '/sales/contracts/index', '销售合同', 'Document', 10 UNION ALL
    SELECT 'salesProjectDelivery', 'project-delivery', '/sales/project-delivery/index', '项目交付', 'Flag', 12 UNION ALL
    SELECT 'salesCustomerView', 'customer-view', '/sales/customer-view/index', '客户销售视图', 'User', 13 UNION ALL
    SELECT 'salesExceptions', 'exceptions', '/sales/exceptions/index', '销售异常', 'CircleClose', 14
) item
WHERE parent.name = 'sales'
  AND NOT EXISTS (SELECT 1 FROM menus existing WHERE existing.parent_id = parent.id AND existing.name = item.name);

UPDATE menus
SET redirect = '/sales/dashboard',
    updated_at = CURRENT_TIMESTAMP
WHERE name = 'sales';

INSERT IGNORE INTO role_menus (role_id, menu_id)
SELECT r.id, m.id
FROM roles r
JOIN menus m ON m.name IN (
    'sales',
    'salesOrders',
    'salesDashboard',
    'quotationTracking',
    'quotationApproval',
    'salesOrderApproval',
    'salesStockCheck',
    'salesDemands',
    'salesOutbounds',
    'salesReturns',
    'salesExchanges',
    'salesTracking',
    'salesPaymentTracking',
    'salesContracts',
    'salesProjectDelivery',
    'salesCustomerView',
    'salesExceptions'
)
WHERE r.code IN ('super_admin', 'admin', 'boss', 'sales', 'sales_leader', 'sales_manager', 'sales_director');

INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
JOIN permissions p ON p.code IN (
    'sales:dashboard:view',
    'sales:demand:list',
    'sales:demand:view',
    'sales:demand:create',
    'sales:demand:close',
    'sales:outbound:list',
    'sales:outbound:view',
    'sales:tracking:list',
    'sales:tracking:update',
    'sales:paymentTracking:list',
    'sales:exception:list',
    'sales:exchange:list',
    'sales:exchange:view',
    'sales:project:delivery',
    'sales:customer:view'
)
WHERE r.code IN ('super_admin', 'admin', 'boss', 'sales', 'sales_leader', 'sales_manager', 'sales_director');

INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
JOIN permissions p ON p.code IN (
    'sales:list',
    'sales:create',
    'sales:update',
    'sales:submit',
    'sales:confirm',
    'sales:checkStock',
    'sales:generatePurchase',
    'sales:export',
    'sales:print'
)
WHERE r.code IN ('super_admin', 'admin', 'boss', 'sales', 'sales_leader', 'sales_manager', 'sales_director');

INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
JOIN permissions p ON p.code IN (
    'sales:exception:handle',
    'sales:exchange:create',
    'sales:exchange:update',
    'sales:exchange:confirm',
    'sales:project:delivery:update'
)
WHERE r.code IN ('super_admin', 'admin', 'boss', 'sales_leader', 'sales_manager', 'sales_director');

UPDATE sales_orders so
LEFT JOIN quotations q ON q.id = so.source_quotation_id
LEFT JOIN customers c ON c.id = so.customer_id
SET so.owner_user_id = CASE
        WHEN so.owner_user_id > 0 THEN so.owner_user_id
        WHEN so.created_by > 0 THEN so.created_by
        WHEN q.owner_user_id > 0 THEN q.owner_user_id
        WHEN q.created_by > 0 THEN q.created_by
        WHEN c.owner_user_id > 0 THEN c.owner_user_id
        WHEN c.created_by > 0 THEN c.created_by
        WHEN EXISTS (SELECT 1 FROM users WHERE id = 1) THEN 1
        ELSE so.owner_user_id
    END,
    so.created_by = CASE
        WHEN so.created_by > 0 THEN so.created_by
        WHEN so.owner_user_id > 0 THEN so.owner_user_id
        WHEN q.owner_user_id > 0 THEN q.owner_user_id
        WHEN q.created_by > 0 THEN q.created_by
        WHEN c.owner_user_id > 0 THEN c.owner_user_id
        WHEN c.created_by > 0 THEN c.created_by
        WHEN EXISTS (SELECT 1 FROM users WHERE id = 1) THEN 1
        ELSE so.created_by
    END
WHERE so.deleted_at IS NULL
  AND (so.owner_user_id = 0 OR so.created_by = 0);

UPDATE sales_orders so
LEFT JOIN users u ON u.id = so.owner_user_id
LEFT JOIN quotations q ON q.id = so.source_quotation_id
LEFT JOIN customers c ON c.id = so.customer_id
SET so.owner_org_id = CASE
        WHEN so.owner_org_id > 0 THEN so.owner_org_id
        WHEN u.organization_id IS NOT NULL AND u.organization_id > 0 THEN u.organization_id
        WHEN q.owner_org_id > 0 THEN q.owner_org_id
        WHEN c.owner_org_id > 0 THEN c.owner_org_id
        ELSE 1
    END
WHERE so.deleted_at IS NULL
  AND so.owner_org_id = 0;

UPDATE sales_orders
SET updated_by = created_by
WHERE deleted_at IS NULL
  AND updated_by = 0
  AND created_by > 0;

UPDATE receivables r
JOIN sales_orders so ON so.id = r.sales_order_id AND so.deleted_at IS NULL
SET r.owner_user_id = CASE WHEN r.owner_user_id = 0 THEN so.owner_user_id ELSE r.owner_user_id END,
    r.owner_org_id = CASE WHEN r.owner_org_id = 0 THEN so.owner_org_id ELSE r.owner_org_id END,
    r.created_by = CASE WHEN r.created_by = 0 THEN so.created_by ELSE r.created_by END,
    r.updated_by = CASE WHEN r.updated_by = 0 THEN so.updated_by ELSE r.updated_by END
WHERE r.deleted_at IS NULL
  AND (r.owner_user_id = 0 OR r.owner_org_id = 0 OR r.created_by = 0 OR r.updated_by = 0);

UPDATE inventory_outbound_orders oo
JOIN sales_orders so ON so.id = oo.source_sales_order_id AND so.deleted_at IS NULL
SET oo.owner_user_id = CASE WHEN oo.owner_user_id = 0 THEN so.owner_user_id ELSE oo.owner_user_id END,
    oo.owner_org_id = CASE WHEN oo.owner_org_id = 0 THEN so.owner_org_id ELSE oo.owner_org_id END,
    oo.created_by = CASE WHEN oo.created_by = 0 THEN so.created_by ELSE oo.created_by END,
    oo.updated_by = CASE WHEN oo.updated_by = 0 THEN so.updated_by ELSE oo.updated_by END
WHERE oo.deleted_at IS NULL
  AND oo.source_sales_order_id > 0
  AND (oo.owner_user_id = 0 OR oo.owner_org_id = 0 OR oo.created_by = 0 OR oo.updated_by = 0);

UPDATE sales_purchase_demands d
JOIN sales_orders so ON so.id = d.source_order_id AND so.deleted_at IS NULL
SET d.owner_user_id = CASE WHEN d.owner_user_id = 0 THEN so.owner_user_id ELSE d.owner_user_id END,
    d.owner_org_id = CASE WHEN d.owner_org_id = 0 THEN so.owner_org_id ELSE d.owner_org_id END,
    d.created_by = CASE WHEN d.created_by = 0 THEN so.created_by ELSE d.created_by END,
    d.updated_by = CASE WHEN d.updated_by = 0 THEN so.updated_by ELSE d.updated_by END
WHERE d.deleted_at IS NULL
  AND d.source_order_id > 0
  AND (d.owner_user_id = 0 OR d.owner_org_id = 0 OR d.created_by = 0 OR d.updated_by = 0);

UPDATE sales_exchange_orders eo
JOIN sales_orders so ON so.id = eo.sales_order_id AND so.deleted_at IS NULL
SET eo.owner_user_id = CASE WHEN eo.owner_user_id = 0 THEN so.owner_user_id ELSE eo.owner_user_id END,
    eo.owner_org_id = CASE WHEN eo.owner_org_id = 0 THEN so.owner_org_id ELSE eo.owner_org_id END,
    eo.created_by = CASE WHEN eo.created_by = 0 THEN so.created_by ELSE eo.created_by END,
    eo.updated_by = CASE WHEN eo.updated_by = 0 THEN so.updated_by ELSE eo.updated_by END
WHERE eo.deleted_at IS NULL
  AND eo.sales_order_id > 0
  AND (eo.owner_user_id = 0 OR eo.owner_org_id = 0 OR eo.created_by = 0 OR eo.updated_by = 0);

UPDATE sales_orders so
LEFT JOIN (
    SELECT source_sales_order_id, SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) completed_count, COUNT(*) total_count
    FROM inventory_outbound_orders
    WHERE deleted_at IS NULL AND source_sales_order_id > 0
    GROUP BY source_sales_order_id
) oo ON oo.source_sales_order_id = so.id
SET so.outbound_status = CASE
    WHEN so.status IN ('outbound_done','completed') THEN 'outbound_done'
    WHEN oo.total_count IS NULL THEN 'not_outbound'
    WHEN oo.completed_count = oo.total_count THEN 'outbound_done'
    WHEN oo.completed_count > 0 THEN 'partial_outbound'
    ELSE 'pending_outbound'
END;

UPDATE sales_orders so
SET so.payment_status = COALESCE(
    (
        SELECT r.status
        FROM receivables r
        WHERE r.sales_order_id = so.id
          AND r.deleted_at IS NULL
        ORDER BY r.id DESC
        LIMIT 1
    ),
    'unpaid'
);

UPDATE sales_orders so
SET so.contract_status = CASE
    WHEN EXISTS (SELECT 1 FROM contracts c WHERE c.sales_order_id = so.id AND c.deleted_at IS NULL AND c.sign_status = 'signed') THEN 'signed'
    WHEN EXISTS (SELECT 1 FROM contracts c WHERE c.sales_order_id = so.id AND c.deleted_at IS NULL) THEN 'pending_sign'
    ELSE 'none'
END,
so.return_status = CASE
    WHEN EXISTS (SELECT 1 FROM inventory_sales_return_orders sr WHERE sr.source_sales_order_id = so.id AND sr.deleted_at IS NULL AND sr.status = 'completed') THEN 'returned'
    WHEN EXISTS (SELECT 1 FROM inventory_sales_return_orders sr WHERE sr.source_sales_order_id = so.id AND sr.deleted_at IS NULL) THEN 'returning'
    ELSE 'none'
END,
so.aftersales_status = CASE
    WHEN EXISTS (SELECT 1 FROM aftersales a WHERE a.sales_order_id = so.id AND a.deleted_at IS NULL AND a.status NOT IN ('closed','completed','cancelled')) THEN 'processing'
    WHEN EXISTS (SELECT 1 FROM aftersales a WHERE a.sales_order_id = so.id AND a.deleted_at IS NULL) THEN 'exists'
    ELSE 'none'
END,
so.invoice_status = CASE
    WHEN EXISTS (SELECT 1 FROM finance_invoices i WHERE i.deleted_at IS NULL AND i.invoice_type = 'sales' AND i.status = 'completed' AND ((i.source_type = 'sales_order' AND i.source_id = so.id) OR i.receivable_id IN (SELECT id FROM receivables WHERE sales_order_id = so.id AND deleted_at IS NULL))) THEN 'invoiced'
    WHEN EXISTS (SELECT 1 FROM finance_invoices i WHERE i.deleted_at IS NULL AND i.invoice_type = 'sales' AND ((i.source_type = 'sales_order' AND i.source_id = so.id) OR i.receivable_id IN (SELECT id FROM receivables WHERE sales_order_id = so.id AND deleted_at IS NULL))) THEN 'partial'
    ELSE 'none'
END;

DROP PROCEDURE IF EXISTS add_sales_center_column_if_missing;
DROP PROCEDURE IF EXISTS add_sales_center_index_if_missing;
