-- A1. SQL-функции (LANGUAGE sql)

-- 1. Возвращает сумму позиций заказа (или 0, если позиций нет)
CREATE OR REPLACE FUNCTION fn_order_total(p_order_id INT)
RETURNS NUMERIC
LANGUAGE sql
STABLE
AS $$
    SELECT COALESCE(SUM(oi.quantity * oi.unit_price), 0)
    FROM order_items oi
    WHERE oi.order_id = p_order_id;
$$;

-- 2. Возвращает заказы за указанный период
CREATE OR REPLACE FUNCTION fn_orders_in_period(p_from DATE, p_to DATE)
RETURNS TABLE (
    order_id INT,
    customer_name TEXT,
    total NUMERIC
)
LANGUAGE sql
STABLE
AS $$
    SELECT
        o.order_id,
        c.full_name::TEXT AS customer_name,
        o.total
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.order_date BETWEEN p_from AND p_to
    ORDER BY o.order_date, o.order_id;
$$;


-- A2. PL/pgSQL-функции (LANGUAGE plpgsql)

-- 1. Прогрессивная скидка: 0% до 1000, 5% от 1000 до 10000, 10% свыше 10000
CREATE OR REPLACE FUNCTION fn_discount(p_amount NUMERIC)
RETURNS NUMERIC
LANGUAGE plpgsql
IMMUTABLE
AS $$
DECLARE
    v_rate NUMERIC;
BEGIN
    IF p_amount IS NULL OR p_amount < 0 THEN
        RAISE EXCEPTION 'Сумма заказа не может быть отрицательной или NULL: %', p_amount;
    END IF;

    IF p_amount < 1000 THEN
        v_rate := 0;
    ELSIF p_amount <= 10000 THEN
        v_rate := 0.05;
    ELSE
        v_rate := 0.10;
    END IF;

    RETURN ROUND(p_amount * v_rate, 2);
END;
$$;

-- 2. Топ-N товаров по выручке
CREATE OR REPLACE FUNCTION fn_top_products(p_limit INT DEFAULT 5)
RETURNS TABLE (
    product_id INT,
    product_name TEXT,
    revenue NUMERIC
)
LANGUAGE plpgsql
STABLE
AS $$
BEGIN
    IF p_limit <= 0 THEN
        RAISE EXCEPTION 'Лимит должен быть положительным числом: %', p_limit;
    END IF;

    RETURN QUERY
    SELECT
        p.product_id,
        p.product_name::TEXT,
        COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS revenue
    FROM products p
    LEFT JOIN order_items oi ON oi.product_id = p.product_id
    GROUP BY p.product_id, p.product_name
    ORDER BY revenue DESC, p.product_id
    LIMIT p_limit;
END;
$$;


-- A3. Функция с побочным эффектом

-- Проверяет p_percent (0–50), уменьшает total заказа (не ниже 0) и возвращает итоговый total
CREATE OR REPLACE FUNCTION fn_apply_promo(p_order_id INT, p_percent NUMERIC)
RETURNS NUMERIC
LANGUAGE plpgsql
VOLATILE
AS $$
DECLARE
    v_new_total NUMERIC;
BEGIN
    IF p_percent IS NULL OR p_percent < 0 OR p_percent > 50 THEN
        RAISE EXCEPTION 'Процент скидки должен быть в диапазоне 0–50, получено: %', p_percent;
    END IF;

    UPDATE orders
    SET total = GREATEST(ROUND(total * (1 - p_percent / 100.0), 2), 0)
    WHERE order_id = p_order_id
    RETURNING total INTO v_new_total;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Заказ с ID % не найден', p_order_id;
    END IF;

    RETURN v_new_total;
END;
$$;