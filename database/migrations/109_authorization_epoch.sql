-- Primary DB fence. Authorization mutations must bump this row in the same
-- transaction. Reapplying must never reset an existing version.
-- Legacy installs used MyISAM for these tables. Conversion is mandatory for
-- atomic data/epoch updates and repeatable-read snapshot loading. Run in the
-- planned maintenance window: ALTER may rebuild/lock tables and auto-commits.
ALTER TABLE users ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE roles ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE permissions ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE menus ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE system_orgs ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE user_roles ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE role_permissions ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE role_menus ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE role_data_scope_orgs ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
ALTER TABLE role_field_policies ENGINE=InnoDB, ROW_FORMAT=DYNAMIC;
CREATE TABLE IF NOT EXISTS authorization_epochs (
    id BIGINT UNSIGNED PRIMARY KEY,
    version BIGINT UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT INTO authorization_epochs(id, version) VALUES (1, 1)
ON DUPLICATE KEY UPDATE version = authorization_epochs.version;
