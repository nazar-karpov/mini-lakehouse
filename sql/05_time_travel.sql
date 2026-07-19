-- Time travel: Trino Iceberg connector использует `FOR VERSION AS OF
-- <snapshot_id>` (эквивалент SQL:2011 `FOR SYSTEM_TIME AS OF` из задания,
-- но именно так это делается в Trino). snapshot_id — из 04_snapshots.sql,
-- первая строка (снапшот сразу после первого INSERT, 5 строк).
--
-- Замени :first_snapshot_id на реальный id перед запуском.
SELECT count(*) AS rows_in_first_snapshot
FROM iceberg.warehouse.customer_priority FOR VERSION AS OF :first_snapshot_id;

-- Для сравнения — текущее состояние таблицы (после обоих INSERT, 10 строк).
SELECT count(*) AS rows_now
FROM iceberg.warehouse.customer_priority;

-- Time travel по времени (альтернативный синтаксис, тоже поддерживается
-- Trino Iceberg connector):
-- SELECT * FROM iceberg.warehouse.customer_priority
-- FOR TIMESTAMP AS OF TIMESTAMP '2026-07-01 10:30:00';
