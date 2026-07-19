-- Батч 1 — снапшот №1. custkey 1..10 совпадают с tpch.tiny.customer,
-- чтобы 03_select_join.sql мог сделать федеративный JOIN.
INSERT INTO iceberg.warehouse.customer_priority VALUES
    (1,  'VIP',     TIMESTAMP '2026-07-01 10:00:00'),
    (2,  'REGULAR', TIMESTAMP '2026-07-01 10:00:00'),
    (3,  'REGULAR', TIMESTAMP '2026-07-01 10:00:00'),
    (4,  'VIP',     TIMESTAMP '2026-07-01 10:00:00'),
    (5,  'REGULAR', TIMESTAMP '2026-07-01 10:00:00');

-- Батч 2 — снапшот №2 (append, не перезапись). Нужен, чтобы показать
-- time travel: до этого батча в таблице было 5 строк, после — 10.
INSERT INTO iceberg.warehouse.customer_priority VALUES
    (6,  'REGULAR', TIMESTAMP '2026-07-01 11:00:00'),
    (7,  'VIP',     TIMESTAMP '2026-07-01 11:00:00'),
    (8,  'REGULAR', TIMESTAMP '2026-07-01 11:00:00'),
    (9,  'REGULAR', TIMESTAMP '2026-07-01 11:00:00'),
    (10, 'VIP',     TIMESTAMP '2026-07-01 11:00:00');
