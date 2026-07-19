-- Time travel: Trino Iceberg connector использует `FOR VERSION AS OF
-- <snapshot_id>` (эквивалент SQL:2011 `FOR SYSTEM_TIME AS OF` из задания,
-- но именно так это делается в Trino). snapshot_id — из 04_snapshots.sql.
-- В списке снапшотов их три: 1) пустой, создан самим CREATE TABLE
-- (0 строк), 2) сразу после первого INSERT (5 строк) — это и есть
-- first_snapshot_id ниже, 3) после второго INSERT (10 строк, = текущее
-- состояние).
--
-- Замени :first_snapshot_id на реальный id (2-й снапшот) перед запуском.
SELECT count(*) AS rows_in_first_snapshot
FROM iceberg.warehouse.customer_priority FOR VERSION AS OF :first_snapshot_id;

-- Для сравнения — текущее состояние таблицы (после обоих INSERT, 10 строк).
SELECT count(*) AS rows_now
FROM iceberg.warehouse.customer_priority;

-- Time travel по времени (альтернативный синтаксис, тоже поддерживается
-- Trino Iceberg connector):
-- SELECT * FROM iceberg.warehouse.customer_priority
-- FOR TIMESTAMP AS OF TIMESTAMP '2026-07-01 10:30:00';
