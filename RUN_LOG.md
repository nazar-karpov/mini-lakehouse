# Лог реального прогона

Живой запуск на `docker compose up -d` (Trino 455, Postgres 15-alpine,
MinIO). Ниже — фактический вывод команд, не ожидаемый/предполагаемый.

## Health-check

```
$ bash healthcheck/run_all.sh
MinIO: OK
Trino: OK
Postgres: OK
All services healthy.
```

## Известная проблема и фикс: JDBC-каталог Iceberg под Trino

`sql/01_create_table.sql` с ходу не заработал:

```
Query ... failed: Cannot check and eventually update SQL schema
```

Postgres-логи показали настоящую причину:
```
ERROR: relation "iceberg_tables" does not exist
STATEMENT: ALTER TABLE iceberg_tables ADD COLUMN iceberg_type VARCHAR(5)
```

Разбор (по исходникам `apache/iceberg`, `JdbcCatalog.java`/`JdbcUtil.java`):
Trino запускает Iceberg JDBC-каталог с отключённым auto-init
(`initializeCatalogTables=false`), поэтому служебные таблицы
(`iceberg_tables`, `iceberg_namespace_properties`) сам каталог не
создаёт — это ожидается сделать вручную. Дальше выяснилось, что Trino
конкретно требует **V1**-схему (с колонкой `iceberg_type`, для
разделения TABLE/VIEW) — под V0 любая операция получает:

```
JDBC catalog is initialized without view support. To auto-migrate the
database's schema and enable view support, set jdbc.schema-version=V1
```

Фикс — создать обе таблицы вручную (DDL взят из `JdbcUtil.java` один в
один) сразу с колонкой `iceberg_type`, и выставить
`iceberg.jdbc-catalog.schema-version=V1` в `trino/catalog/iceberg.properties`:

```sql
CREATE TABLE iceberg_tables (
    catalog_name VARCHAR(255) NOT NULL,
    table_namespace VARCHAR(255) NOT NULL,
    table_name VARCHAR(255) NOT NULL,
    metadata_location VARCHAR(1000),
    previous_metadata_location VARCHAR(1000),
    iceberg_type VARCHAR(5),
    PRIMARY KEY (catalog_name, table_namespace, table_name)
);

CREATE TABLE iceberg_namespace_properties (
    catalog_name VARCHAR(255) NOT NULL,
    namespace VARCHAR(255) NOT NULL,
    property_key VARCHAR(255),
    property_value VARCHAR(1000),
    PRIMARY KEY (catalog_name, namespace, property_key)
);
```

После этого — всё дальше отработало штатно.

## 01_create_table.sql

```
$ docker compose exec -T trino trino --execute "$(cat sql/01_create_table.sql)"
CREATE SCHEMA
CREATE TABLE
```

## 02_insert.sql

```
$ docker compose exec -T trino trino --execute "$(cat sql/02_insert.sql)"
INSERT: 5 rows
INSERT: 5 rows
```

## 03_select_join.sql — федеративный запрос (Iceberg ⋈ tpch)

```
$ docker compose exec -T trino trino --execute "$(cat sql/03_select_join.sql)"
"1","Customer#000000001","15","VIP"
"2","Customer#000000002","13","REGULAR"
"3","Customer#000000003","1","REGULAR"
"4","Customer#000000004","4","VIP"
"5","Customer#000000005","3","REGULAR"
"6","Customer#000000006","20","REGULAR"
"7","Customer#000000007","18","VIP"
"8","Customer#000000008","17","REGULAR"
"9","Customer#000000009","8","REGULAR"
"10","Customer#000000010","5","VIP"
```

10 строк из Iceberg-таблицы (`iceberg.warehouse.customer_priority`)
корректно соединились с встроенным TPCH-коннектором Trino
(`tpch.tiny.customer`) по `custkey` — федерация между двумя разными
каталогами в одном запросе.

## 04_snapshots.sql

```
$ docker compose exec -T trino trino --execute "$(cat sql/04_snapshots.sql)"
"1303046688542989041","2026-07-19 16:33:27.946 UTC","append"
"7764287560556570518","2026-07-19 16:37:38.599 UTC","append"
"3676667672366432791","2026-07-19 16:37:39.757 UTC","append"
```

Три снапшота: `CREATE TABLE` сам создал пустой снапшот (0 строк), затем
по одному снапшоту на каждый `INSERT`. Проверено количество строк на
каждом:

| snapshot_id | rows |
|---|---|
| 1303046688542989041 | 0 (сразу после CREATE TABLE) |
| 7764287560556570518 | 5 (после первого INSERT) |
| 3676667672366432791 | 10 (после второго INSERT = текущее) |

## 05_time_travel.sql

```
$ docker compose exec -T trino trino --execute "
SELECT count(*) FROM iceberg.warehouse.customer_priority FOR VERSION AS OF 7764287560556570518;"
"5"

$ docker compose exec -T trino trino --execute "SELECT count(*) FROM iceberg.warehouse.customer_priority;"
"10"
```

Time travel подтверждён: старый снапшот отдаёт 5 строк, текущее
состояние — 10.

## MinIO — данные реально лежат в бакете

Через MinIO Console (`http://localhost:9011`, залогинен как
`minioadmin`): бакет `warehouse` → `6.3 KiB, 2 Objects` — реальные
data/metadata файлы Iceberg-таблицы, не пустой бакет.

## Скриншоты

Автоматический скриншот через headless-браузер (Claude Browser pane)
завис на MinIO Console (SPA с canvas-рендерингом, `computer` action
таймаутит после 30с — не проблема самого стенда, воспроизводимо
дважды). `get_page_text` при этом отрабатывал нормально и подтвердил
реальное содержимое (см. выше). Ручные скриншоты для README (MinIO UI
с бакетами, Trino UI с запросом) нужно сделать самостоятельно — стенд
уже поднят и наполнен данными, осталось только открыть
`http://localhost:9011` и `http://localhost:8081` в обычном браузере.
