-- 2.3. Изменение активных счетов через представление с проверкой условия отбора.
CREATE OR REPLACE VIEW v_active_accounts AS
SELECT account_id, account_number, balance, status
FROM accounts
WHERE status = 'active'
WITH CHECK OPTION;

BEGIN;

UPDATE v_active_accounts
SET balance = balance + 1
WHERE account_id = (SELECT MIN(account_id) FROM v_active_accounts)
RETURNING account_id, balance, status;

ROLLBACK;

BEGIN;

UPDATE v_active_accounts
SET status = 'blocked'
WHERE account_id = (SELECT MIN(account_id) FROM v_active_accounts);

ROLLBACK;