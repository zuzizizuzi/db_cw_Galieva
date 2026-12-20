## Описание модели данных (AstroMarket)

База данных спроектирована для маркетплейса астрологических и эзотерических консультаций, приведена к **3-й нормальной форме (3НФ)** и включает 7 связанных таблиц:

* **`arcana_handbook`** — справочник 22 старших арканов Таро со стихией (`ENUM`) и значением. Вынесен в отдельную сущность для устранения дублирования атрибутов арканов в матрицах и специализациях.
* **`users`** — учетные записи пользователей с ролями (`CLIENT`, `MASTER`, `ADMIN`).
* **`specializations`** — справочник эзотерических направлений, каждое из которых связано с резонансным арканом (`1:N` от `arcana_handbook`).
* **`master_specializations`** — связующая таблица для реализации отношения **M:N** между мастерами и их специализациями.
* **`astro_services`** — каталог услуг, создаваемых мастерами (`1:N` от `users` и `specializations`).
* **`destiny_matrices`** — сохраненные расчеты матриц судьбы пользователей (`1:N` от `users`), ссылающиеся на 7 ключевых позиций арканов из справочника.
* **`orders`** — заказы клиентов на разбор конкретной матрицы по выбранной услуге с фиксацией цены на момент покупки (`price_at_purchase`) и статусом (`ENUM`).

### ER-диаграмма

```mermaid
erDiagram
    arcana_handbook ||--o{ specializations : "resonant_arcana"
    arcana_handbook ||--o{ destiny_matrices : "7 arcana positions"
    users ||--o{ master_specializations : "has"
    specializations ||--o{ master_specializations : "assigned to"
    users ||--o{ astro_services : "provides (master)"
    specializations ||--o{ astro_services : "categorizes"
    users ||--o{ destiny_matrices : "owns"
    users ||--o{ orders : "places (client)"
    astro_services ||--o{ orders : "ordered in"
    destiny_matrices ||--o{ orders : "analyzed in"

    arcana_handbook {
        int arcana_number PK
        varchar title UK
        element_type element
        text short_meaning
    }

    users {
        bigint id PK
        varchar name
        varchar email UK
        varchar password_hash
        user_role_type role
        date birth_date
        text bio
        timestamp created_at
    }

    specializations {
        bigint id PK
        varchar name UK
        text description
        int resonant_arcana FK
    }

    master_specializations {
        bigint master_id PK,FK
        bigint specialization_id PK,FK
    }

    astro_services {
        bigint id PK
        bigint master_id FK
        bigint specialization_id FK
        varchar title
        text description
        numeric price
        boolean is_active
        timestamp created_at
    }

    destiny_matrices {
        bigint id PK
        bigint user_id FK
        varchar label
        date birth_date
        int portrait_arcana FK
        int talent_arcana FK
        int material_arcana FK
        int comfort_zone_arcana FK
        int karmic_tail_1 FK
        int karmic_tail_2 FK
        int karmic_tail_3 FK
        timestamp calculated_at
    }

    orders {
        bigint id PK
        bigint client_id FK
        bigint service_id FK
        bigint matrix_id FK
        numeric price_at_purchase
        text client_question
        text master_response
        order_status_type status
        timestamp created_at
    }
```