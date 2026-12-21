TRUNCATE TABLE
    orders,
    destiny_matrices,
    astro_services,
    master_specializations,
    specializations,
    users,
    arcana_handbook
RESTART IDENTITY CASCADE;

-- 1. Справочник 22 старших арканов
INSERT INTO arcana_handbook (arcana_number, title, element, short_meaning) VALUES
(1,  'Маг',                    'AIR',   'Лидерство, инициатива, сила мысли и мастерство'),
(2,  'Верховная Жрица',        'WATER', 'Интуиция, тайные знания, дипломатия и эмпатия'),
(3,  'Императрица',            'EARTH', 'Изобилие, творчество, плодородие и материальный успех'),
(4,  'Император',              'FIRE',  'Власть, структура, контроль и ответственность'),
(5,  'Иерофант',               'EARTH', 'Традиции, обучение, наставничество и духовный закон'),
(6,  'Влюбленные',             'AIR',   'Выбор сердцем, отношения, партнерство и красота'),
(7,  'Колесница',              'FIRE',  'Движение к цели, победа, скорость и карьера'),
(8,  'Справедливость',         'AIR',   'Кармический баланс, честность, закон причины и следствия'),
(9,  'Отшельник',              'EARTH', 'Мудрость, глубина, самопознание и интеллектуальный труд'),
(10, 'Колесо Фортуны',         'FIRE',  'Удача, потоковость, цикличность жизни и легкие деньги'),
(11, 'Сила',                   'FIRE',  'Потенциал, страсть, выносливость и управление энергией'),
(12, 'Повешенный',             'WATER', 'Служение, нестандартный взгляд, милосердие и психология'),
(13, 'Смерть и Трансформация', 'WATER', 'Перемены, обновление, отсечение лишнего и смелость'),
(14, 'Умеренность',            'WATER', 'Гармония, искусство, исцеление души и терпение'),
(15, 'Дьявол',                 'FIRE',  'Харизма, большие финансы, проверка искушениями и магнетизм'),
(16, 'Башня',                  'FIRE',  'Духовное пробуждение, перестройка жизни и прорыв'),
(17, 'Звезда',                 'AIR',   'Яркость, талант, популярность, вдохновение и сцена'),
(18, 'Луна',                   'WATER', 'Глубинное подсознание, эзотерика, магия притяжения и сны'),
(19, 'Солнце',                 'FIRE',  'Процветание, радость, общественное признание и щедрость'),
(20, 'Страшный Суд',           'AIR',   'Связь с родом, семейные системы, яснознание и призвание'),
(21, 'Мир',                    'EARTH', 'Глобальные масштабы, заграница, свобода и миротворчество'),
(22, 'Шут',                    'AIR',   'Свобода от рамок, обнуление, гениальность и легкость');

-- 2. Справочник 22 специализаций
INSERT INTO specializations (id, name, description, resonant_arcana) VALUES
(1,  '1. Маг (Лидерство и мастерство)', 'Разбор потенциала лидерства, силы мысли и материализации целей', 1),
(2,  '2. Верховная Жрица (Интуиция и тайна)', 'Глубинный анализ интуиции, скрытых мотивов и дипломатии', 2),
(3,  '3. Императрица (Изобилие и семья)', 'Проработка женской энергии, плодородия и материальных благ', 3),
(4,  '4. Император (Власть и бизнес)', 'Структура, предпринимательство, авторитет и построение карьеры', 4),
(5,  '5. Иерофант (Обучение и закон)', 'Мудрость, семейные устои, закон и духовное наставничество', 5),
(6,  '6. Влюбленные (Отношения и выбор)', 'Синастрия, гармонизация любовного союза и выбор сердца', 6),
(7,  '7. Колесница (Движение и победа)', 'Карьерный рывок, скорость в делах и преодоление препятствий', 7),
(8,  '8. Справедливость (Кармический баланс)', 'Анализ причинно-следственных связей и кармических уроков', 8),
(9,  '9. Отшельник (Мудрость и глубина)', 'Самопознание, поиск призвания и интеллектуальный труд', 9),
(10, '10. Колесо Фортуны (Удача и поток)', 'Снятие денежных блоков, открытие потока и легкие возможности', 10),
(11, '11. Сила (Потенциал и страсть)', 'Управление ресурсом, сексуальная энергия и выносливость', 11),
(12, '12. Повешенный (Служение и психология)', 'Психологический разбор, выход из позиции жертвы, новый взгляд', 12),
(13, '13. Трансформация (Перерождение)', 'Выход из кризисов, отсечение прошлого и радикальные перемены', 13),
(14, '14. Умеренность (Гармония души)', 'Душевное равновесие, терпение, целительство и баланс', 14),
(15, '15. Дьявол (Теневые финансы и магнетизм)', 'Работа с теневой стороной, харизмой, большими деньгами и искушениями', 15),
(16, '16. Башня (Прорыв и перестройка)', 'Преодоление краха, освобождение от иллюзий и прорывной рост', 16),
(17, '17. Звезда (Талант и признание)', 'Раскрытие природной одаренности, выход на сцену и популярность', 17),
(18, '18. Луна (Подсознание и эзотерика)', 'Проработка глубинных страхов, работа со снами и интуитивный дар', 18),
(19, '19. Солнце (Процветание и успех)', 'Масштабная реализация, процветание, радость жизни и щедрость', 19),
(20, '20. Страшный Суд (Родовые сценарии)', 'Очищение кармы рода, связь с предками и раскрытие истинного долга', 20),
(21, '21. Мир (Глобализация и расширение)', 'Выход на международный уровень, стирание внутренних рамок и свобода', 21),
(22, '22. Шут (Высшая свобода и старт)', 'Обнуление негативного опыта, легкий старт с чистого листа', 22);

SELECT setval('specializations_id_seq', 22);

-- 3. Генерация 80 пользователей (массивы имен/фамилий, вероятностный CASE для ролей, случайные даты)
WITH dicts AS (
    SELECT
        ARRAY['Алина', 'Чулпан', 'Эндже', 'Диана', 'Камила', 'София', 'Ева', 'Валерия', 'Арина', 'Полина',
              'Артем', 'Дамир', 'Тимур', 'Максим', 'Кирилл', 'Илья', 'Никита', 'Роман', 'Денис', 'Руслан'] AS first_names,
        ARRAY['Галиева', 'Смирнова', 'Кузнецова', 'Сафина', 'Валиева', 'Морозова', 'Волкова', 'Орлова', 'Лебедева', 'Новикова',
              'Ахметов', 'Соколов', 'Попов', 'Козлов', 'Зарипов', 'Федоров', 'Михайлов', 'Белов', 'Тарасов', 'Громов'] AS last_names
),
raw_users AS (
    SELECT
        gs AS idx,
        d.first_names[1 + floor(random() * array_length(d.first_names, 1))::int] || ' ' ||
        d.last_names[1 + floor(random() * array_length(d.last_names, 1))::int] AS full_name,
        CASE
            WHEN gs <= 18 THEN 'MASTER'::user_role_type      -- первые 18 гарантированно мастера для каталога
            WHEN gs <= 21 THEN 'ADMIN'::user_role_type       -- 3 администратора
            ELSE 'CLIENT'::user_role_type                    -- остальные 59 — клиенты
        END AS user_role,
        (DATE '1978-01-01' + (floor(random() * 10200)::int * INTERVAL '1 day'))::date AS b_date,
        now() - (random() * INTERVAL '365 days') AS reg_ts
    FROM generate_series(1, 80) AS gs
    CROSS JOIN dicts d
)
INSERT INTO users (name, email, password_hash, role, birth_date, bio, created_at)
SELECT
    full_name,
    'user_' || idx || '_' || lower(substr(md5(random()::text), 1, 5)) || '@astromarket.ru',
    '$2a$10$' || md5('secret_salt_' || idx::text),
    user_role,
    b_date,
    CASE
        WHEN user_role = 'MASTER' THEN 'Сертифицированный нумеролог и таролог. Провожу глубинные разборы Матрицы Судьбы, опыт более ' || (2 + floor(random() * 9)::int) || ' лет.'
        WHEN user_role = 'ADMIN'  THEN 'Модератор платформы AstroMarket.'
        ELSE NULL
    END,
    reg_ts
FROM raw_users;

-- 4. Генерация связи M:N master_specializations (~108 строк, у каждого мастера 4-7 уникальных специализаций)
INSERT INTO master_specializations (master_id, specialization_id)
SELECT DISTINCT
    u.id AS master_id,
    spec_id
FROM users u
CROSS JOIN LATERAL unnest(
    ARRAY[
        1 + floor(random() * 22)::int,
        1 + floor(random() * 22)::int,
        1 + floor(random() * 22)::int,
        1 + floor(random() * 22)::int,
        1 + floor(random() * 22)::int,
        1 + floor(random() * 22)::int
    ]
) AS spec_id
WHERE u.role = 'MASTER';

-- 5. Генерация 65 услуг мастеров (astro_services)
WITH service_templates AS (
    SELECT
        ARRAY[
            'Полный разбор Матрицы Судьбы',
            'Денежный канал и точки роста',
            'Кармический хвост: уроки прошлого',
            'Совместимость партнеров (Синастрия)',
            'Предназначение и выбор профессии',
            'Экспресс-консультация по одному вопросу',
            'Прогноз энергии на год по арканам',
            'Разбор родовых программ и ресурсов'
        ] AS titles
),
master_specs AS (
    SELECT
        ms.master_id,
        ms.specialization_id,
        row_number() OVER (ORDER BY random()) AS rn
    FROM master_specializations ms
)
INSERT INTO astro_services (master_id, specialization_id, title, description, price, is_active, created_at)
SELECT
    ms.master_id,
    ms.specialization_id,
    st.titles[1 + floor(random() * array_length(st.titles, 1))::int] || ' #' || gs,
    'Подробный письменный разбор вашей матрицы с практическими рекомендациями по выводу энергий в плюс.',
    -- Реалистичные цены с шагом в 500 руб. от 1500 до 9500
    (1500 + floor(random() * 17)::int * 500)::numeric(10, 2),
    CASE WHEN random() < 0.90 THEN TRUE ELSE FALSE END,
    now() - (random() * INTERVAL '300 days')
FROM generate_series(1, 65) AS gs
JOIN master_specs ms ON ms.rn = gs
CROSS JOIN service_templates st;

-- 6. Генерация 120 расчетов матриц судьбы (destiny_matrices)
WITH labels_dict AS (
    SELECT ARRAY['Моя Матрица', 'Матрица партнера', 'Карьерный расчет', 'Финансовый код', 'Детская матрица', 'Совместимость'] AS arr
),
matrix_gen AS (
    SELECT
        gs AS idx,
        -- Распределяем матрицы по пользователям с 1 по 74 (оставляем 75..80 без матриц и заказов)
        1 + ((gs - 1) % 74) AS uid,
        l.arr[1 + floor(random() * array_length(l.arr, 1))::int] AS m_label
    FROM generate_series(1, 120) AS gs
    CROSS JOIN labels_dict l
)
INSERT INTO destiny_matrices (
    user_id, label, birth_date,
    portrait_arcana, talent_arcana, material_arcana, comfort_zone_arcana,
    karmic_tail_1, karmic_tail_2, karmic_tail_3, calculated_at
)
SELECT
    mg.uid,
    CASE WHEN mg.idx <= 74 THEN 'Моя Матрица' ELSE mg.m_label END,
    CASE
        WHEN mg.idx <= 74 THEN u.birth_date
        ELSE (DATE '1980-01-01' + (floor(random() * 11000)::int * INTERVAL '1 day'))::date
    END,
    1 + floor(random() * 22)::int,
    1 + floor(random() * 22)::int,
    1 + floor(random() * 22)::int,
    1 + floor(random() * 22)::int,
    1 + floor(random() * 22)::int,
    1 + floor(random() * 22)::int,
    1 + floor(random() * 22)::int,
    u.created_at + (random() * (now() - u.created_at))
FROM matrix_gen mg
JOIN users u ON u.id = mg.uid;

-- 7. Генерация 160 заказов (orders) через CTE с привязкой к реальной матрице клиента и цене услуги
WITH questions_dict AS (
    SELECT ARRAY[
        'Подскажите, в какой нише мне лучше развиваться в ближайший год?',
        'Почему повторяется один и тот же сценарий в отношениях? Как проработать кармический хвост?',
        'Хочу сменить работу и уйти в финтех/IT, какие энергии сейчас поддерживают переезд и рост?',
        'Как разблокировать финансовый канал и выйти на стабильный доход?',
        'На что обратить внимание в совместимости с моим молодым человеком?',
        'Чувствую сильное выгорание, какие практики помогут наполнить зону комфорта?'
    ] AS q_arr
),
order_drafts AS (
    SELECT
        gs AS idx,
        -- Берем матрицу из 1..115 (часть матриц останется без заказов), от нее берем владельца-клиента
        1 + floor(random() * 115)::int AS rand_matrix_id,
        -- Берем услугу из 1..60 (услуги 61..65 останутся без заказов для проверки LEFT JOIN)
        1 + floor(random() * 60)::int AS rand_service_id,
        CASE
            WHEN random() < 0.62 THEN 'COMPLETED'::order_status_type
            WHEN random() < 0.80 THEN 'IN_PROGRESS'::order_status_type
            WHEN random() < 0.92 THEN 'NEW'::order_status_type
            ELSE 'CANCELLED'::order_status_type
        END AS ord_status,
        q.q_arr[1 + floor(random() * array_length(q.q_arr, 1))::int] AS question_text
    FROM generate_series(1, 160) AS gs
    CROSS JOIN questions_dict q
)
INSERT INTO orders (client_id, service_id, matrix_id, price_at_purchase, client_question, master_response, status, created_at)
SELECT
    dm.user_id,
    srv.id,
    dm.id,
    -- Цена на момент покупки может слегка отличаться от текущей (например, скидка или старый прайс)
    round((srv.price * (0.9 + random() * 0.2))::numeric, 2),
    od.question_text,
    CASE
        WHEN od.ord_status = 'COMPLETED' THEN 'Благодарю за доверие! Проанализировал ваши ведущие арканы: ключевой фокус сейчас на раскрытии таланта и проработке денежной линии. Подробный PDF-файл прикреплен к заказу.'
        ELSE NULL
    END,
    od.ord_status,
    GREATEST(dm.calculated_at, srv.created_at) + (random() * INTERVAL '20 days')
FROM order_drafts od
JOIN destiny_matrices dm ON dm.id = od.rand_matrix_id
JOIN astro_services srv ON srv.id = od.rand_service_id
-- Исключаем ситуацию, когда мастер заказывает сам у себя
WHERE dm.user_id <> srv.master_id;