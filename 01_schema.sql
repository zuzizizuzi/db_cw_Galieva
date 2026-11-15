DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS destiny_matrices CASCADE;
DROP TABLE IF EXISTS astro_services CASCADE;
DROP TABLE IF EXISTS master_specializations CASCADE;
DROP TABLE IF EXISTS specializations CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS arcana_handbook CASCADE;

DROP TYPE IF EXISTS element_type CASCADE;
DROP TYPE IF EXISTS user_role_type CASCADE;
DROP TYPE IF EXISTS order_status_type CASCADE;

-- Пользовательские типы ENUM
CREATE TYPE element_type AS ENUM ('FIRE', 'WATER', 'AIR', 'EARTH');
CREATE TYPE user_role_type AS ENUM ('CLIENT', 'MASTER', 'ADMIN');
CREATE TYPE order_status_type AS ENUM ('NEW', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED');

-- 1. Справочник старших арканов (3НФ)
CREATE TABLE arcana_handbook (
    arcana_number INT PRIMARY KEY CHECK (arcana_number BETWEEN 1 AND 22),
    title         VARCHAR(100) NOT NULL UNIQUE,
    element       element_type NOT NULL,
    short_meaning TEXT         NOT NULL
);

-- 2. Пользователи (клиенты, мастера, администраторы)
CREATE TABLE users (
    id            BIGSERIAL PRIMARY KEY,
    name          VARCHAR(100)   NOT NULL,
    email         VARCHAR(150)   NOT NULL UNIQUE,
    password_hash VARCHAR(255)   NOT NULL,
    role          user_role_type NOT NULL DEFAULT 'CLIENT',
    birth_date    DATE           NOT NULL CHECK (birth_date <= CURRENT_DATE),
    bio           TEXT,
    created_at    TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 3. Справочник эзотерических направлений
CREATE TABLE specializations (
    id              BIGSERIAL PRIMARY KEY,
    name            VARCHAR(100) NOT NULL UNIQUE,
    description     TEXT,
    resonant_arcana INT          NOT NULL REFERENCES arcana_handbook(arcana_number) ON DELETE RESTRICT
);

-- 4. Связь M:N между мастерами и специализациями
CREATE TABLE master_specializations (
    master_id         BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    specialization_id BIGINT NOT NULL REFERENCES specializations(id) ON DELETE CASCADE,
    PRIMARY KEY (master_id, specialization_id)
);

-- 5. Услуги мастеров (1:N от users и specializations)
CREATE TABLE astro_services (
    id                BIGSERIAL PRIMARY KEY,
    master_id         BIGINT         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    specialization_id BIGINT         NOT NULL REFERENCES specializations(id) ON DELETE RESTRICT,
    title             VARCHAR(150)   NOT NULL,
    description       TEXT           NOT NULL,
    price             NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    is_active         BOOLEAN        NOT NULL DEFAULT TRUE,
    created_at        TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 6. Расчеты матриц судьбы пользователей (1:N от users)
CREATE TABLE destiny_matrices (
    id                  BIGSERIAL PRIMARY KEY,
    user_id             BIGINT       NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    label               VARCHAR(100) NOT NULL DEFAULT 'Моя Матрица',
    birth_date          DATE         NOT NULL,
    portrait_arcana     INT          NOT NULL REFERENCES arcana_handbook(arcana_number),
    talent_arcana       INT          NOT NULL REFERENCES arcana_handbook(arcana_number),
    material_arcana     INT          NOT NULL REFERENCES arcana_handbook(arcana_number),
    comfort_zone_arcana INT          NOT NULL REFERENCES arcana_handbook(arcana_number),
    karmic_tail_1       INT          NOT NULL REFERENCES arcana_handbook(arcana_number),
    karmic_tail_2       INT          NOT NULL REFERENCES arcana_handbook(arcana_number),
    karmic_tail_3       INT          NOT NULL REFERENCES arcana_handbook(arcana_number),
    calculated_at       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 7. Заказы клиентов на разбор матрицы (связывает клиента, услугу и матрицу)
CREATE TABLE orders (
    id                BIGSERIAL PRIMARY KEY,
    client_id         BIGINT            NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    service_id        BIGINT            NOT NULL REFERENCES astro_services(id) ON DELETE RESTRICT,
    matrix_id         BIGINT            NOT NULL REFERENCES destiny_matrices(id) ON DELETE RESTRICT,
    price_at_purchase NUMERIC(10, 2)    NOT NULL CHECK (price_at_purchase >= 0),
    client_question   TEXT              NOT NULL,
    master_response   TEXT,
    status            order_status_type NOT NULL DEFAULT 'NEW',
    created_at        TIMESTAMP         NOT NULL DEFAULT CURRENT_TIMESTAMP
);