-- A1. Проверка SQL-функций

-- Заказ 1 (есть позиции: 5500 + 2200 = 7700.00)
SELECT fn_order_total(1) AS order_1_total;

-- Заказ 2 (нет позиций -> должно вернуть 0)
SELECT fn_order_total(2) AS order_2_total;

-- Несуществующий заказ -> тоже 0
SELECT fn_order_total(999) AS order_999_total;

-- Заказы за 2026 год (заказ 3 из 2025 года сюда не попадёт)
SELECT * FROM fn_orders_in_period('2026-01-01', '2026-12-31');


-- A2. Проверка PL/pgSQL-функций

-- Границы скидки: 0%, 5%, 10%
SELECT
    fn_discount(500)   AS discount_500,   -- 0.00
    fn_discount(1000)  AS discount_1000,  -- 50.00
    fn_discount(5000)  AS discount_5000,  -- 250.00
    fn_discount(15000) AS discount_15000; -- 1500.00

-- Топ-3 товара по выручке
SELECT * FROM fn_top_products(3);

-- Топ-5 товаров (значение DEFAULT, включая товар без продаж с выручкой 0)
SELECT * FROM fn_top_products();


-- A3. Проверка функции с побочным эффектом

-- 1. Состояние заказа 1 ДО применения промокода
SELECT order_id, status, total FROM orders WHERE order_id = 1;

-- 2. Применяем скидку 15% (7700.00 -> 6545.00)
SELECT fn_apply_promo(1, 15) AS new_total;

-- 3. Состояние заказа 1 ПОСЛЕ (данные в таблице действительно изменились)
SELECT order_id, status, total FROM orders WHERE order_id = 1;

-- 4. Негативный тест: процент > 50 (запускать отдельно, вызовет RAISE EXCEPTION!)
-- SELECT fn_apply_promo(1, 60);


-- B1. Проверка процедуры с транзакцией

-- Успешное закрытие заказа 1 (статус -> 'completed', запись в payments)
CALL pr_close_order(1);

-- Проверяем изменения в обеих таблицах
SELECT order_id, status, total FROM orders WHERE order_id = 1;
SELECT payment_id, order_id, method, amount, paid_at FROM payments WHERE order_id = 1;

-- Негативные тесты (запускать по одному отдельно, вызовут RAISE EXCEPTION!):
-- CALL pr_close_order(999); -- заказ не существует
-- CALL pr_close_order(2);   -- заказ с total = 0

-- B2. Проверка процедуры с INOUT и обработкой ошибок

-- Вызов из задания: заказа 123 нет -> ошибка перехватится, сессия НЕ прервётся
CALL pr_transfer_payment(123, 100, '');

-- Успешный вызов на существующем заказе 4
CALL pr_transfer_payment(4, 1500, '');

-- Проверяем, что добавился только платёж для заказа 4 (а для 123 — ничего)
SELECT payment_id, order_id, method, amount, paid_at FROM payments ORDER BY payment_id;