# mini-Lakehouse

Минимальный lakehouse-стенд: Trino + Apache Iceberg (JDBC-каталог на
Postgres) + MinIO (S3). Первое домашнее задание разработчика — отдельная
подпапка внутри `crypto-analytics-platform` (см.
[`../docs/homework/README.md`](../docs/homework/README.md) про то, почему
здесь, а не в отдельном репозитории).

## Схема сервисов

```
                 ┌──────────────────┐
                 │   Trino :8081    │  ← SQL-движок, 2 каталога:
                 │  (JDBC iceberg)  │    iceberg (наши данные)
                 └────────┬─────────┘    tpch (встроенные sample-данные,
                          │               для федеративного JOIN)
          ┌───────────────┼────────────────┐
          ▼                                ▼
┌──────────────────┐              ┌──────────────────┐
│  MinIO :9010/9011 │              │ Postgres :5433    │
│  (S3, warehouse)   │              │ (Iceberg catalog:  │
│  data + metadata   │              │  таблица→файл map) │
└────────────────────┘              └────────────────────┘
```

## Порты

| Сервис | Порт (host) | Назначение |
|---|---|---|
| MinIO API | 9010 | S3-совместимый API |
| MinIO Console | 9011 | Веб-UI, логин `minioadmin` / `minioadmin123` |
| Postgres | 5433 | Iceberg JDBC-каталог (`iceberg_catalog` db) |
| Trino | 8081 | SQL / Web UI |

(Порты сдвинуты относительно дефолтных, чтобы не конфликтовать с портами
основного стека `crypto-analytics-platform` в корне репозитория, если
оба стека подняты одновременно.)

## Запуск

```bash
cd mini-lakehouse
docker compose up -d
```

Проверка здоровья всех сервисов:
```bash
./healthcheck/run_all.sh
```

## SQL-сценарий

```bash
docker compose exec -T trino trino --execute "$(cat sql/01_create_table.sql)"
docker compose exec -T trino trino --execute "$(cat sql/02_insert.sql)"
docker compose exec -T trino trino --execute "$(cat sql/03_select_join.sql)"
docker compose exec -T trino trino --execute "$(cat sql/04_snapshots.sql)"
# snapshot_id из 04 — подставить в 05_time_travel.sql вместо :first_snapshot_id
```

- `01_create_table.sql` — схема + `CREATE TABLE ... WITH (format = 'PARQUET')` (Iceberg-таблица через JDBC-каталог)
- `02_insert.sql` — два `INSERT` = два снапшота (5 строк → 10 строк)
- `03_select_join.sql` — федеративный `JOIN` между Iceberg-таблицей и встроенным TPCH-коннектором Trino
- `04_snapshots.sql` — история снапшотов через Iceberg metadata-таблицу `$snapshots`
- `05_time_travel.sql` — `FOR VERSION AS OF <snapshot_id>` — Trino-эквивалент `FOR SYSTEM_TIME AS OF`

## Артефакты запуска

См. [`RUN_LOG.md`](RUN_LOG.md) — реальный вывод команд из живого прогона
(создание таблицы, два INSERT, JOIN, снапшоты, time travel).

## Остановка

```bash
docker compose down -v
```
