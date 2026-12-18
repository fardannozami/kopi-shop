-- Development: kirim semua email OpenCart ke Mailpit (http://localhost:8025)
UPDATE oc_setting SET value = 'smtp'    WHERE `key` = 'config_mail_engine';
UPDATE oc_setting SET value = 'mailpit' WHERE `key` = 'config_mail_smtp_hostname';
UPDATE oc_setting SET value = '1025'    WHERE `key` = 'config_mail_smtp_port';
