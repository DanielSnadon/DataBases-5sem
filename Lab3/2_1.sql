-- 2.1. Создание представления журнала банковских операций с номерами счетов отправителя и получателя.
CREATE OR REPLACE VIEW v_transaction_details AS
SELECT
    t.transaction_id,
    t.created_at,
    t.transaction_type,
    t.status,
    t.amount,
    t.description,
    sender.account_number AS sender_account_number,
    receiver.account_number AS receiver_account_number
FROM transactions AS t
LEFT JOIN accounts AS sender
    ON sender.account_id = t.sender_account_id
LEFT JOIN accounts AS receiver
    ON receiver.account_id = t.receiver_account_id;
SELECT *
FROM v_transaction_details
ORDER BY transaction_id
LIMIT 5;




BEGIN;
-- Update something
UPDATE transactions
SET description = 'Lab3 view demo'
WHERE transaction_id = (
    SELECT MIN(transaction_id)
    FROM transactions
);

-- It gets updated in view
SELECT transaction_id, description
FROM v_transaction_details
ORDER BY transaction_id
LIMIT 1;

ROLLBACK;