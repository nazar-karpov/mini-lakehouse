-- Схема + Iceberg-таблица через Trino Iceberg connector (JDBC-каталог).
CREATE SCHEMA IF NOT EXISTS iceberg.warehouse
WITH (location = 's3://warehouse/warehouse');

CREATE TABLE IF NOT EXISTS iceberg.warehouse.customer_priority (
    custkey      INTEGER,
    priority_tag VARCHAR,
    updated_at   TIMESTAMP(6)
)
WITH (format = 'PARQUET');
