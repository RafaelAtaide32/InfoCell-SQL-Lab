-- MySQL 8.x role templates; run separately as a privileged lab administrator.
-- No users or passwords are created. Assign roles to locally provisioned accounts.
CREATE ROLE IF NOT EXISTS 'infocell_app', 'infocell_backup';
GRANT SELECT, INSERT, UPDATE ON infocell_manutencao.* TO 'infocell_app';
GRANT SELECT, SHOW VIEW, TRIGGER, LOCK TABLES ON infocell_manutencao.* TO 'infocell_backup';
