-- BOM template public/private visibility (Plan §6.3). Idempotent additive migration.
SET @bom_tmpl_ddl=IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='bom_templates' AND column_name='is_public'),'SELECT 1','ALTER TABLE bom_templates ADD COLUMN is_public TINYINT(1) NOT NULL DEFAULT 1 AFTER status');
PREPARE bom_tmpl_stmt FROM @bom_tmpl_ddl; EXECUTE bom_tmpl_stmt; DEALLOCATE PREPARE bom_tmpl_stmt;
SET @bom_tmpl_ddl=IF(EXISTS(SELECT 1 FROM information_schema.statistics WHERE table_schema=DATABASE() AND table_name='bom_templates' AND index_name='idx_bom_template_visibility'),'SELECT 1','ALTER TABLE bom_templates ADD INDEX idx_bom_template_visibility(is_public,created_by)');
PREPARE bom_tmpl_stmt FROM @bom_tmpl_ddl; EXECUTE bom_tmpl_stmt; DEALLOCATE PREPARE bom_tmpl_stmt;
