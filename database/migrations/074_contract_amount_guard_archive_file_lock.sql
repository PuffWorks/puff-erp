-- 合同全局联动整改：金额差异原因、归档附件写入锁定

DROP PROCEDURE IF EXISTS add_contract_column_if_missing;
DELIMITER $$
CREATE PROCEDURE add_contract_column_if_missing(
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

CALL add_contract_column_if_missing(
    'contracts',
    'amount_diff_reason',
    'VARCHAR(500) NOT NULL DEFAULT '''' COMMENT ''合同金额与订单/应收应付金额不一致原因''',
    'contract_amount'
);

DROP PROCEDURE IF EXISTS add_contract_column_if_missing;
