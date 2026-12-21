-- B1. Процедура с транзакцией

-- Меняет статус заказа на 'completed', создаёт платёж ('card', сумма = total)
-- и фиксирует изменения через COMMIT (при ошибке — ROLLBACK и RAISE EXCEPTION)
CREATE OR REPLACE PROCEDURE pr_close_order(p_order_id INT)
LANGUAGE plpgsql
AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT total
    INTO v_total
    FROM orders
    WHERE order_id = p_order_id;

    IF NOT FOUND THEN
        ROLLBACK;
        RAISE EXCEPTION 'Заказ с ID % не найден', p_order_id;
    END IF;

    IF v_total IS NULL OR v_total = 0 THEN
        ROLLBACK;
        RAISE EXCEPTION 'Нельзя закрыть заказ % с нулевой суммой', p_order_id;
    END IF;

    UPDATE orders
    SET status = 'completed'
    WHERE order_id = p_order_id;

    INSERT INTO payments (order_id, method, amount, paid_at)
    VALUES (p_order_id, 'card', v_total, NOW());

    COMMIT;
    RAISE NOTICE 'Заказ % успешно закрыт, создан платёж на сумму %', p_order_id, v_total;
END;
$$;


-- B2. Процедура с INOUT и обработкой ошибок

-- Добавляет платёж к заказу, выводит RAISE NOTICE и возвращает результат в p_result
-- При ошибке перехватывает исключение (не прерывает сессию)
CREATE OR REPLACE PROCEDURE pr_transfer_payment(
    p_order_id INT,
    p_amount NUMERIC,
    INOUT p_result TEXT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_exists BOOLEAN;
BEGIN
    RAISE NOTICE 'Старт обработки платежа: order_id=%, amount=%', p_order_id, p_amount;

    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'Сумма платежа должна быть больше 0 (получено: %)', p_amount;
    END IF;

    SELECT EXISTS(SELECT 1 FROM orders WHERE order_id = p_order_id)
    INTO v_exists;

    RAISE NOTICE 'Проверка заказа %: найден=%', p_order_id, v_exists;

    IF NOT v_exists THEN
        RAISE EXCEPTION 'Заказ с ID % не существует', p_order_id;
    END IF;

    INSERT INTO payments (order_id, method, amount, paid_at)
    VALUES (p_order_id, 'card', p_amount, NOW());

    RAISE NOTICE 'Платёж успешно записан в таблицу payments';
    p_result := 'OK: платёж ' || p_amount || ' для заказа ' || p_order_id || ' проведён';

EXCEPTION
    WHEN others THEN
        -- В PostgreSQL блок EXCEPTION сам откатывает изменения внутри BEGIN...EXCEPTION (подтранзакция).
        -- Явный ROLLBACK внутри EXCEPTION вызвал бы ошибку "cannot terminate transactions in a block with EXCEPTION handlers".
        RAISE NOTICE 'Перехвачена ошибка: %', SQLERRM;
        p_result := 'ERROR: ' || SQLERRM;
END;
$$;