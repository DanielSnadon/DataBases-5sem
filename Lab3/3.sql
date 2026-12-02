-- 3. Материализованное представление месячной статистики пополнений по валютам.
CREATE MATERIALIZED VIEW mv_monthly_deposit_summary AS
SELECT
    DATE_TRUNC('month', t.created_at)::date AS operation_month,
    a.currency,
    COUNT(*) AS deposit_count,
    SUM(t.amount) AS deposit_total
FROM transactions AS t
JOIN accounts AS a
    ON a.account_id = t.receiver_account_id
WHERE t.transaction_type = 'deposit'
  AND t.status = 'completed'
GROUP BY
    operation_month,
    a.currency;

SELECT *
FROM mv_monthly_deposit_summary
    ORDER BY operation_month, currency;

-- REFRESH MATERIALIZED VIEW mv_monthly_deposit_summary;