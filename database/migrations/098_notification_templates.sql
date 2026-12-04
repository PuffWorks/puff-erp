DROP PROCEDURE IF EXISTS notification_add_templates;
DELIMITER $$
CREATE PROCEDURE notification_add_templates()
BEGIN
 IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='notification_rules' AND column_name='template_title') THEN
  ALTER TABLE notification_rules ADD COLUMN template_title VARCHAR(200) NOT NULL DEFAULT '',
    ADD COLUMN template_content VARCHAR(1000) NOT NULL DEFAULT '';
 END IF;
END$$
DELIMITER ;
CALL notification_add_templates();
DROP PROCEDURE notification_add_templates;
CREATE TABLE IF NOT EXISTS notification_rule_versions (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, code VARCHAR(64) NOT NULL, version BIGINT UNSIGNED NOT NULL,
 snapshot TEXT NOT NULL, actor_id BIGINT UNSIGNED NOT NULL DEFAULT 0,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3), UNIQUE KEY uk_notification_rule_version(code,version)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
