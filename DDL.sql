/*Добавьте в этот файл все запросы, для создания схемы сafe и
 таблиц в ней в нужном порядке*/
CREATE SCHEMA IF NOT EXISTS cafe;

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_type t
        JOIN pg_namespace n ON n.oid = t.typnamespace
        WHERE t.typname = 'restaurant_type'
        AND n.nspname = 'cafe'
    ) THEN
        CREATE TYPE cafe.restaurant_type AS ENUM (
            'coffee_shop',
            'restaurant',
            'bar',
            'pizzeria'
        );
    END IF;
END$$;

-- Таблицы
CREATE TABLE IF NOT EXISTS cafe.restaurants (
    restaurant_uuid UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    restaurant_name VARCHAR NOT NULL,
    restaurant_type cafe.restaurant_type NOT NULL,
    menu JSONB
);

CREATE TABLE IF NOT EXISTS cafe.managers (
    manager_uuid UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    manager_name VARCHAR NOT NULL,
    manager_phone VARCHAR NOT NULL
);

CREATE TABLE IF NOT EXISTS cafe.restaurant_manager_work_dates (
    restaurant_uuid UUID NOT NULL,
    manager_uuid UUID NOT NULL,
    work_start_date DATE NOT NULL,
    work_end_date DATE NOT NULL,
    PRIMARY KEY (restaurant_uuid, manager_uuid),
    FOREIGN KEY (restaurant_uuid) REFERENCES cafe.restaurants(restaurant_uuid),
    FOREIGN KEY (manager_uuid) REFERENCES cafe.managers(manager_uuid)
);

CREATE TABLE IF NOT EXISTS cafe.sales (
    report_date DATE NOT NULL,
    restaurant_uuid UUID NOT NULL,
    avg_check NUMERIC(6,2),
    PRIMARY KEY (report_date, restaurant_uuid),
    FOREIGN KEY (restaurant_uuid) REFERENCES cafe.restaurants(restaurant_uuid)
);