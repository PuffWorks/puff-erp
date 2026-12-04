-- Apply schema only. Do NOT mark cutovers ready until all legacy writers stop
-- and the numbergen-cutover inspection/reconciliation has been completed.
CREATE TABLE IF NOT EXISTS number_allocations (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    biz_type VARCHAR(32) NOT NULL,
    document_no VARCHAR(64) NOT NULL,
    created_at DATETIME(6) NOT NULL,
    UNIQUE KEY uk_number_allocations (biz_type, document_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS numbergen_cutovers (
    biz_type VARCHAR(32) PRIMARY KEY,
    algorithm VARCHAR(16) NOT NULL,
    sources_json LONGTEXT NOT NULL,
    prepared_at DATETIME(6) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;
