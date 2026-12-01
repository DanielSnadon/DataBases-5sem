-- 1.2. Сумма предыдущего пополнения на тот же счёт и разница между ними
WITH deposit_sequence AS (
    SELECT
        t.receiver_account_id AS account_id,
        t.transaction_id,
        t.created_at,
        t.amount,
        LAG(t.amount) OVER (
            PARTITION BY t.receiver_account_id
            ORDER BY t.created_at, t.transaction_id
        ) AS previous_amount
    FROM transactions AS t
    WHERE t.transaction_type = 'deposit'
      AND t.status = 'completed'
)
SELECT
    account_id,
    transaction_id,
    created_at,
    amount,
    previous_amount,
    amount - previous_amount AS amount_difference
FROM deposit_sequence
ORDER BY account_id, created_at, transaction_id;