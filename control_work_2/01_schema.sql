-- Сброс таблиц (удобно перезапускать скрипт, если тесты поменяли данные)
DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS customers CASCADE;

-- 1. Клиенты
CREATE TABLE customers (
    customer_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name   TEXT NOT NULL
);

-- 2. Товары
CREATE TABLE products (
    product_id   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_name TEXT NOT NULL,
    price        NUMERIC(10, 2) NOT NULL CHECK (price >= 0)
);

-- 3. Заказы
CREATE TABLE orders (
    order_id    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers(customer_id),
    order_date  DATE NOT NULL DEFAULT CURRENT_DATE,
    status      TEXT NOT NULL DEFAULT 'new',
    total       NUMERIC(12, 2) NOT NULL DEFAULT 0 CHECK (total >= 0)
);

-- 4. Позиции заказа
CREATE TABLE order_items (
    item_id    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id   INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id INT NOT NULL REFERENCES products(product_id),
    quantity   INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10, 2) NOT NULL CHECK (unit_price >= 0)
);

-- 5. Платежи
CREATE TABLE payments (
    payment_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id   INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    method     TEXT NOT NULL,
    amount     NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
    paid_at    TIMESTAMP NOT NULL DEFAULT NOW()
);

INSERT INTO customers (full_name) VALUES
    ('Иван Петров'),      -- id = 1
    ('Анна Смирнова'),    -- id = 2
    ('Максим Волков');    -- id = 3

INSERT INTO products (product_name, price) VALUES
    ('Клавиатура механическая', 5500.00), -- id = 1
    ('Мышь беспроводная',       2200.00), -- id = 2
    ('Монитор 27"',            24000.00), -- id = 3
    ('Коврик для мыши',          800.00), -- id = 4
    ('Кабель USB-C',             600.00); -- id = 5 (без продаж, проверка LEFT JOIN)

-- Заказ 1: обычный, в периоде 2026 года (подходит для A1, A3, B1)
-- Заказ 2: пустой, total = 0 (проверка COALESCE в A1 и ошибки в B1)
-- Заказ 3: прошлый год (проверка фильтра по датам в fn_orders_in_period)
-- Заказ 4: обычный (удобно тестировать B2 отдельно от B1)
INSERT INTO orders (customer_id, order_date, status, total) VALUES
    (1, '2026-11-10', 'new',  7700.00), -- id = 1
    (2, '2026-11-15', 'new',     0.00), -- id = 2
    (1, '2025-12-01', 'new', 24000.00), -- id = 3
    (3, '2026-12-05', 'new',  2400.00); -- id = 4

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (1, 1, 1,  5500.00), -- Клавиатура x1
    (1, 2, 1,  2200.00), -- Мышь x1
    (3, 3, 1, 24000.00), -- Монитор x1
    (4, 4, 3,   800.00); -- Коврик x3