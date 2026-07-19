-- Федеративный запрос: JOIN между двумя разными каталогами/движками —
-- Iceberg-таблица (наши данные, iceberg.warehouse) и встроенный
-- sample-коннектор Trino (tpch.tiny) — в одном SQL-запросе, без ETL
-- между ними.
SELECT
    c.custkey,
    c.name,
    c.nationkey,
    cp.priority_tag
FROM tpch.tiny.customer AS c
JOIN iceberg.warehouse.customer_priority AS cp
    ON c.custkey = cp.custkey
ORDER BY c.custkey;
