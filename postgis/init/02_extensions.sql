-- Включаем PostGIS
CREATE EXTENSION IF NOT EXISTS postgis;

-- Проверяем, что роли существуют
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_roles
    WHERE rolname = 'tiles_owner'
  ) THEN
    RAISE EXCEPTION 'Role tiles_owner does not exist';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_roles
    WHERE rolname = 'tiles_reader'
  ) THEN
    RAISE EXCEPTION 'Role tiles_reader does not exist';
  END IF;
END
$$;

-- Создаём служебную схему
CREATE SCHEMA IF NOT EXISTS tiles AUTHORIZATION tiles_owner;

-- Даём read-only пользователю доступ к схеме
GRANT USAGE ON SCHEMA tiles TO tiles_reader;

-- Доступ к уже существующим таблицам и последовательностям
GRANT SELECT ON ALL TABLES IN SCHEMA tiles TO tiles_reader;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA tiles TO tiles_reader;

-- Автоматически выдаём права на будущие объекты,
-- которые будет создавать tiles_owner в схеме tiles
ALTER DEFAULT PRIVILEGES
FOR ROLE tiles_owner
IN SCHEMA tiles
GRANT SELECT ON TABLES TO tiles_reader;

ALTER DEFAULT PRIVILEGES
FOR ROLE tiles_owner
IN SCHEMA tiles
GRANT USAGE, SELECT ON SEQUENCES TO tiles_reader;