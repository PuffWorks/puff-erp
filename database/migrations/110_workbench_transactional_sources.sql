-- WP03: commit-aware invalidation requires transactional business sources.
-- Migration 109 handles authorization tables. Run this remaining conversion in
-- a maintenance window: ALTER can rebuild/lock tables and implicitly commits.
-- Runtime cache setup never performs DDL.
ALTER TABLE customers ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE suppliers ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE products ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE skus ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE warehouses ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE projects ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE quotations ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE quotation_items ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE aftersales ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE contracts ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE contract_templates ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
