-- История снапшотов таблицы (Iceberg metadata table $snapshots).
-- Нужен snapshot_id из первой строки (committed_at самый ранний) для
-- time travel запроса в 05_time_travel.sql.
SELECT
    snapshot_id,
    committed_at,
    operation
FROM iceberg.warehouse."customer_priority$snapshots"
ORDER BY committed_at;
