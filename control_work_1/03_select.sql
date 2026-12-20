-- JOIN 3+ таблиц с фильтрацией по датам/интервалам.
-- Задача: Вывести детализированный список завершенных заказов (COMPLETED) за последние 90 дней:
-- дата заказа, имя клиента, название услуги, специалист, ведущий аркан портрета из матрицы и итоговая стоимость.
SELECT
    o.id AS order_id,
    o.created_at::date AS order_date,
    c.name AS client_name,
    s.title AS service_title,
    m.name AS master_name,
    ah.title AS portrait_arcana_title,
    o.price_at_purchase
FROM orders o
JOIN users c ON o.client_id = c.id
JOIN astro_services s ON o.service_id = s.id
JOIN users m ON s.master_id = m.id
JOIN destiny_matrices dm ON o.matrix_id = dm.id
JOIN arcana_handbook ah ON dm.portrait_arcana = ah.arcana_number
WHERE o.status = 'COMPLETED'
  AND o.created_at >= NOW() - INTERVAL '90 days'
ORDER BY o.created_at DESC;


-- Задание 2. Подзапрос в WHERE и SELECT.
-- Задача: Найти активные услуги, стоимость которых превышает среднюю цену по всей платформе,
-- и показать для каждой услуги отклонение от средней цены (подзапрос в SELECT) и число оформленных заказов.
SELECT
    s.id AS service_id,
    s.title AS service_title,
    u.name AS master_name,
    s.price,
    ROUND(s.price - (SELECT AVG(price) FROM astro_services WHERE is_active = TRUE), 2) AS diff_from_avg,
    (SELECT COUNT(*) FROM orders o WHERE o.service_id = s.id) AS total_orders
FROM astro_services s
JOIN users u ON s.master_id = u.id
WHERE s.is_active = TRUE
  AND s.price > (
      SELECT AVG(price)
      FROM astro_services
      WHERE is_active = TRUE
  )
ORDER BY s.price DESC;


-- Задание 3. Обобщенное табличное выражение (CTE / WITH).
-- Задача: Рассчитать финансовую эффективность мастеров: количество выполненных заказов,
-- общую выручку и средний чек по каждому мастеру, а затем вывести топ-10 мастеров по выручке.
WITH master_revenue AS (
    SELECT
        m.id AS master_id,
        m.name AS master_name,
        COUNT(o.id) AS completed_orders,
        COALESCE(SUM(o.price_at_purchase), 0) AS total_revenue,
        ROUND(COALESCE(AVG(o.price_at_purchase), 0), 2) AS avg_check
    FROM users m
    JOIN astro_services s ON s.master_id = m.id
    JOIN orders o ON o.service_id = s.id
    WHERE m.role = 'MASTER'
      AND o.status = 'COMPLETED'
    GROUP BY m.id, m.name
)
SELECT
    master_id,
    master_name,
    completed_orders,
    total_revenue,
    avg_check
FROM master_revenue
ORDER BY total_revenue DESC, completed_orders DESC
LIMIT 10;


-- Задание 4. Запрос с LEFT JOIN для поиска невостребованных сущностей ("потеряшек").
-- Задача: Найти зарегистрированных клиентов (роль CLIENT), которые еще не оформили ни одного заказа,
-- чтобы отправить им приветственный промокод на первый разбор матрицы.
SELECT
    u.id AS client_id,
    u.name AS client_name,
    u.email,
    u.created_at::date AS registration_date,
    COUNT(dm.id) AS calculated_matrices_count
FROM users u
LEFT JOIN orders o ON u.id = o.client_id
LEFT JOIN destiny_matrices dm ON u.id = dm.user_id
WHERE u.role = 'CLIENT'
  AND o.id IS NULL
GROUP BY u.id, u.name, u.email, u.created_at
ORDER BY u.created_at DESC;


-- Задание 5. Запрос с CASE для категоризации данных.
-- Задача: Сегментировать все заказы по ценовым категориям чека ('Бюджетный', 'Стандартный', 'Премиум')
-- и посчитать количество заказов, общую выручку и долю отмененных заказов в каждом сегменте.
SELECT
    CASE
        WHEN price_at_purchase < 3000 THEN '1. Бюджетный (до 3 000 руб.)'
        WHEN price_at_purchase BETWEEN 3000 AND 6500 THEN '2. Стандартный (3 000 – 6 500 руб.)'
        ELSE '3. Премиум (свыше 6 500 руб.)'
    END AS price_segment,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE status = 'COMPLETED') AS completed_orders,
    COUNT(*) FILTER (WHERE status = 'CANCELLED') AS cancelled_orders,
    SUM(price_at_purchase) FILTER (WHERE status = 'COMPLETED') AS confirmed_revenue
FROM orders
GROUP BY price_segment
ORDER BY price_segment;


-- Задание 6. Дополнительный аналитический запрос (JOIN + агрегация по справочнику арканов).
-- Задача: Определить самые популярные стихии (FIRE, WATER, AIR, EARTH) по арканам портрета
-- среди всех рассчитанных на платформе матриц судьбы.
SELECT
    ah.element,
    COUNT(dm.id) AS matrices_count,
    ROUND(COUNT(dm.id) * 100.0 / SUM(COUNT(dm.id)) OVER (), 2) AS share_percent
FROM destiny_matrices dm
JOIN arcana_handbook ah ON dm.portrait_arcana = ah.arcana_number
GROUP BY ah.element
ORDER BY matrices_count DESC;