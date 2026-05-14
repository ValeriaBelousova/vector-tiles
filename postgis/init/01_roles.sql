DO $$
DECLARE
  -- Имена ролей
  v_owner text := 'tiles_owner';
  v_reader text := 'tiles_reader';

  -- Пароли (обязательно замени на свои безопасные значения)
  v_owner_pass text := 'REPLACE_WITH_STRONG_OWNER_PASSWORD';
  v_reader_pass text := 'REPLACE_WITH_STRONG_READER_PASSWORD';
BEGIN
  -- Создаём владельца данных
  IF NOT EXISTS (
    SELECT 1
    FROM pg_roles
    WHERE rolname = v_owner
  ) THEN
    EXECUTE format(
      'CREATE ROLE %I LOGIN PASSWORD %L',
      v_owner,
      v_owner_pass
    );
  END IF;

  -- Создаём read-only пользователя для Martin
  IF NOT EXISTS (
    SELECT 1
    FROM pg_roles
    WHERE rolname = v_reader
  ) THEN
    EXECUTE format(
      'CREATE ROLE %I LOGIN PASSWORD %L',
      v_reader,
      v_reader_pass
    );
  END IF;

  -- Разрешаем подключение к текущей базе
  EXECUTE format(
    'GRANT CONNECT ON DATABASE %I TO %I',
    current_database(),
    v_owner
  );

  EXECUTE format(
    'GRANT CONNECT ON DATABASE %I TO %I',
    current_database(),
    v_reader
  );
END
$$;