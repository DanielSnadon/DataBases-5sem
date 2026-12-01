WITH transfers AS (
    SELECT
        o.office_id,
        o.name AS office_name,
        sa.currency AS currency,
        c.client_id,
        c.first_name,
        c.last_name,
        t.amount

    FROM transactions AS t

    JOIN accounts AS sa
        ON sa.account_id = t.sender_account_id

    JOIN accounts AS ra
        ON ra.account_id = t.receiver_account_id

    JOIN offices AS o
        ON o.office_id = sa.office_id

    JOIN clients AS c
        ON c.client_id = sa.client_id

    WHERE t.status = 'completed'
      AND t.transaction_type = 'transfer'
      AND sa.currency = ra.currency
      AND sa.client_id <> ra.client_id
),
clientStats AS (
    SELECT
        office_id,
        office_name,
        currency,
        client_id,
        first_name,
        last_name,
        COUNT(*) AS transfers_count,
        SUM(amount) AS total_amount

    FROM transfers

    GROUP BY
        office_id,
        office_name,
        currency,
        client_id,
        first_name,
        last_name
)
SELECT
    cs.office_name AS "Отделение",
    cs.currency AS "Валюта",
    cs.first_name || ' ' || cs.last_name AS "Клиент",
    cs.transfers_count AS "Количество переводов",
    cs.total_amount AS "Сумма переводов",
    ROUND(
        cs.total_amount * 100.0
        / (
            SELECT SUM(cs2.total_amount)
            FROM clientStats AS cs2
            WHERE cs2.office_id = cs.office_id
              AND cs2.currency  = cs.currency
        ),
        2
    ) AS "Доля"

FROM clientStats AS cs

ORDER BY
    cs.office_id,
    cs.currency,
    cs.office_name;