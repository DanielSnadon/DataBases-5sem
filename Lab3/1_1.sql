-- 1.1. Рейтинг счетов по сумме пополнений для каждой валюты.
WITH account_deposits AS (
    SELECT
        a.account_id,
        a.account_number,
        a.currency,
        SUM(t.amount) AS deposit_total
    FROM accounts AS a
    LEFT JOIN transactions AS t
        ON t.receiver_account_id = a.account_id
        AND t.transaction_type = 'deposit'
        AND t.status = 'completed'
    GROUP BY
        a.account_id,
        a.account_number,
        a.currency
)
SELECT
    account_number,
    currency,
    deposit_total,
    CASE
        WHEN deposit_total IS NOT NULL THEN
            DENSE_RANK() OVER (
                PARTITION BY currency
                ORDER BY deposit_total DESC NULLS LAST
            )
    END AS place_in_currency
FROM account_deposits
ORDER BY
    currency,
    place_in_currency NULLS LAST,
    account_id;