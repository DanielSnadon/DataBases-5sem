-- 2.2. Представление с долями пополнений и отбор операций с долей не менее 20%.
CREATE OR REPLACE VIEW v_deposit_share AS
WITH deposit_totals AS (
    SELECT
        t.receiver_account_id AS account_id,
        t.transaction_id,
        t.created_at,
        t.amount,
        SUM(t.amount) OVER (
            PARTITION BY t.receiver_account_id
        ) AS account_deposit_total
    FROM transactions AS t
    WHERE t.transaction_type = 'deposit'
      AND t.status = 'completed'
)
SELECT
    account_id,
    transaction_id,
    created_at,
    amount,
    account_deposit_total,
    ROUND(100 * amount / account_deposit_total, 2) AS share_percent
FROM deposit_totals;

SELECT *
FROM v_deposit_share
WHERE share_percent >= 20
ORDER BY account_id, created_at, transaction_id;