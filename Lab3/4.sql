-- 4. Проверка актуальности месячной сводки после изменения пополнения.

BEGIN;

REFRESH MATERIALIZED VIEW mv_monthly_deposit_summary;

SELECT
    t.transaction_id AS demo_id,
    DATE_TRUNC('month', t.created_at)::date AS demo_month,
    a.currency AS demo_currency
FROM transactions AS t
JOIN accounts AS a
    ON a.account_id = t.receiver_account_id
WHERE t.transaction_type = 'deposit'
  AND t.status = 'completed'
ORDER BY t.amount, t.transaction_id
LIMIT 1
\gset

-- 1) Запоминаем исходный результат.
SELECT '1. Исходная сводка' AS stage, deposit_count, deposit_total
FROM mv_monthly_deposit_summary
WHERE operation_month = :'demo_month'::date
  AND currency = :'demo_currency';

-- 2) Меняем сумму в таблице операций.
UPDATE transactions
SET amount = amount + 100
WHERE transaction_id = :demo_id
RETURNING transaction_id, amount AS new_amount;

-- 3) Представление всё ещё показывает старую сумму.
SELECT '2. После UPDATE' AS stage, deposit_count, deposit_total
FROM mv_monthly_deposit_summary
WHERE operation_month = :'demo_month'::date
  AND currency = :'demo_currency';

-- 4) Пересчитываем сводку.
REFRESH MATERIALIZED VIEW mv_monthly_deposit_summary;

SELECT '3. После REFRESH' AS stage, deposit_count, deposit_total
FROM mv_monthly_deposit_summary
WHERE operation_month = :'demo_month'::date
  AND currency = :'demo_currency';

ROLLBACK;