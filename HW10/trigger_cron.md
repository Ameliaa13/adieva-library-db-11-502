1. NEW

1.1. Проверка кол-ва экземпляров книг

```sql
CREATE OR REPLACE FUNCTION check_amount()
RETURNS TRIGGER AS $$
    BEGIN
        IF NEW.amount <0 THEN RAISE EXCEPTION 'Amount cannot be negative';
        END IF;
        RETURN NEW;
    end;
    $$ LANGUAGE plpgsql;

CREATE TRIGGER check_amount_trigger
    BEFORE INSERT OR UPDATE ON books
    FOR EACH ROW
    EXECUTE FUNCTION check_amount();

UPDATE books SET amount = -5 WHERE id = 1;
```

![img.png](img.png)


1.2. Приводим почту на нижний регистр

```sql
CREATE OR REPLACE FUNCTION email_registr()
RETURNS TRIGGER AS $$
    BEGIN
        NEW.email := LOWER(NEW.email);
        RETURN NEW;
    end;
    $$ LANGUAGE plpgsql;

CREATE TRIGGER email_registr_trigger
    BEFORE INSERT OR UPDATE ON readers
    FOR EACH ROW
    EXECUTE FUNCTION email_registr();

UPDATE readers SET email = 'TEST@MAIL.RU' WHERE id = 13;
SELECT id, full_name, email FROM readers WHERE id = 13;

```

![img_1.png](img_1.png)
![img_2.png](img_2.png)

2. OLD

2.1. сохранение истоиии изменения стоимости книг

```sql

CREATE TABLE price_log (
      id SERIAL PRIMARY KEY,
      book_id INT,
      old_price NUMERIC(10, 2),
      new_price NUMERIC(10, 2),
      changed_at TIMESTAMP DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION log_price_change()
RETURNS TRIGGER AS $$
    BEGIN
        IF OLD.price IS DISTINCT FROM NEW.price THEN
            INSERT INTO price_log (book_id, old_price, new_price)
            VALUES (OLD.id, OLD.price, NEW.price);
        end if;
        RETURN NEW;
    end;
    $$ LANGUAGE plpgsql;

CREATE TRIGGER log_price_change_trigger
    AFTER UPDATE ON books
    FOR EACH ROW
    EXECUTE FUNCTION log_price_change();

UPDATE books SET price = 1300 WHERE id = 1;
SELECT * FROM price_log;
```

![img_3.png](img_3.png)
![img_4.png](img_4.png)

2.2. сохранение информации об удаленных жанрах

```sql
CREATE TABLE deleted_genres (
    id SERIAL PRIMARY KEY,
    genre_id INT,
    title VARCHAR(255),
    deleted_at TIMESTAMP DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION save_deleted_genre()
RETURNS TRIGGER AS $$
    BEGIN
        INSERT INTO deleted_genres(genre_id, title) VALUES (OLD.id, OLD.title);
        RETURN OLD;
    end;
    $$ LANGUAGE plpgsql;

CREATE TRIGGER save_deleted_genre_trigger
    AFTER DELETE ON genres
    FOR EACH ROW
EXECUTE FUNCTION save_deleted_genre();

DELETE FROM genres WHERE id = 101;
SELECT * FROM deleted_genres;
```

![img_5.png](img_5.png)
![img_6.png](img_6.png)

3. BEFORE

3.1. проверка на год издания

```sql
CREATE OR REPLACE FUNCTION check_publication_year()
RETURNS TRIGGER AS $$
    BEGIN
        IF NEW.publication_year >EXTRACT(YEAR FROM CURRENT_DATE) THEN
            RAISE EXCEPTION 'Invalid publication year';
        end if;
        RETURN NEW;
    end;
    $$ LANGUAGE plpgsql;

CREATE TRIGGER before_book_year
    BEFORE INSERT OR UPDATE ON books
    FOR EACH ROW
EXECUTE FUNCTION check_publication_year();

UPDATE books
SET publication_year = 2030
WHERE id = 1;
```

![img_7.png](img_7.png)

3.2. проверка на дату возрата книги

```sql
CREATE OR REPLACE FUNCTION check_return_date()
RETURNS TRIGGER AS $$
    BEGIN
        IF NEW.return_date < NEW.load_date THEN
            RAISE EXCEPTION 'Return date cannot be before loan date';
        end if;
        RETURN NEW;
    end;
    $$ LANGUAGE plpgsql;

CREATE TRIGGER before_return_date
    BEFORE INSERT OR UPDATE ON loans
    FOR EACH ROW
    EXECUTE FUNCTION check_return_date();

UPDATE loans
SET return_date = '2024-01-10'
WHERE id = 1;
```

![img_8.png](img_8.png)

4. AFTER

4.1. логирование ресгитрации новых читателей

```sql
CREATE TABLE reader_history (
       id SERIAL PRIMARY KEY,
       reader_id INT,
       full_name VARCHAR(255),
       created_at TIMESTAMP
);

CREATE OR REPLACE FUNCTION log_new_reader()
RETURNS TRIGGER AS $$
    BEGIN
        INSERT INTO reader_history(reader_id, full_name, created_at)
        VALUES (NEW.id, NEW.full_name, NOW());
    RETURN NEW;
    end;
    $$ LANGUAGE plpgsql;

CREATE TRIGGER after_reader_insert
    AFTER INSERT ON readers
    FOR EACH ROW
    EXECUTE FUNCTION log_new_reader();

INSERT INTO readers (full_name, email, registration_year, phone)
VALUES ('Тестовый читатель', 'new_reader@mail.ru', 2026, '+79991234567');
SELECT * FROM readers WHERE email = 'new_reader@mail.ru';
```

![img_9.png](img_9.png)

4.2. Логирование изменения количества книг

```sql

CREATE TABLE book_history (
       id SERIAL PRIMARY KEY,
       book_id INT,
       old_amount INT,
       new_amount INT,
       change_time TIMESTAMP
);

CREATE OR REPLACE FUNCTION log_book_changes()
    RETURNS TRIGGER AS $$
BEGIN
    IF OLD.amount IS DISTINCT FROM NEW.amount THEN
        INSERT INTO book_history (book_id, old_amount, new_amount, change_time)
        VALUES (OLD.id, OLD.amount, NEW.amount, NOW());
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER after_book_update
    AFTER UPDATE ON books
    FOR EACH ROW
EXECUTE FUNCTION log_book_changes();

SELECT id, title, amount FROM books WHERE id = 1;
UPDATE books SET amount = 7 WHERE id = 1;
SELECT * FROM book_history;
```

![img_10.png](img_10.png)
![img_11.png](img_11.png)

5. Row level

5.1. убираем лишние пробелы в названиях книг

```sql
CREATE OR REPLACE FUNCTION trim_book_title()
    RETURNS TRIGGER AS $$
BEGIN
    NEW.title := TRIM(NEW.title);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER row_book_title
    BEFORE INSERT OR UPDATE ON books
    FOR EACH ROW
EXECUTE FUNCTION trim_book_title();

UPDATE books SET title = '   ' || title || '   ' WHERE id IN (1, 2);
SELECT id, title, LENGTH(title) FROM books WHERE id IN (1, 2);
```

![img_12.png](img_12.png)
![img_13.png](img_13.png

5.2. запрет изменения даты возвращенной книги

```sql
CREATE OR REPLACE FUNCTION check_loan_changes()
    RETURNS TRIGGER AS $$
BEGIN
    IF OLD.return_date IS NOT NULL
        AND OLD.loan_date IS DISTINCT FROM NEW.loan_date THEN
        RAISE EXCEPTION 'Cannot change loan date after return';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER row_loan_update
    BEFORE UPDATE ON loans
    FOR EACH ROW
EXECUTE FUNCTION check_loan_changes();

UPDATE loans SET loan_date = '2024-01-16' WHERE id = 1;
```

![img_14.png](img_14.png)

6. statement level

6.1. Логирование обновления книг

```sql

CREATE TABLE IF NOT EXISTS action_log (
      id SERIAL PRIMARY KEY,
      table_name VARCHAR(50),
      action VARCHAR(20),
      logged_at TIMESTAMP DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION log_books_update()
    RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO action_log (table_name, action)
    VALUES ('books', 'UPDATE');
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER statement_books_update
    AFTER UPDATE ON books
    FOR EACH STATEMENT
EXECUTE FUNCTION log_books_update();

UPDATE books SET price = price + 100 WHERE id IN (1, 2, 3);
SELECT * FROM action_log;
```

![img_15.png](img_15.png)
![img_16.png](img_16.png)

6.2. Логирование добавления авторов

```sql
CREATE OR REPLACE FUNCTION log_authors_insert()
    RETURNS TRIGGER AS $$
BEGIN
INSERT INTO action_log (table_name, action)
VALUES ('authors', 'INSERT');
RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER statement_authors_insert
    AFTER INSERT ON authors
    FOR EACH STATEMENT
    EXECUTE FUNCTION log_authors_insert();

INSERT INTO authors (name, country)
VALUES('Александр Дюма', 'Франция'),('Виктор Гюго', 'Франция'),('Жюль Верн', 'Франция');
SELECT * FROM action_log;
```

![img_17.png](img_17.png)
![img_18.png](img_18.png)

7. список триггеров

```sql
SELECT trigger_name, event_object_table, event_manipulation, action_timing, action_orientation
FROM information_schema.triggers WHERE trigger_schema = 'public'
ORDER BY event_object_table;
```

![img_19.png](img_19.png)

8. Кроны

8.1. крон для статичтики библиотеки: кол-во книг, авторов, читателей, обновляется каждую минуту

```sql
CREATE TABLE library_statistics (
     id SERIAL PRIMARY KEY,
     books_count INT,
     authors_count INT,
     readers_count INT,
     created_at TIMESTAMP DEFAULT NOW()
);

SELECT cron.schedule(
               'library_statistics_job',
               '* * * * *',
               $$
        INSERT INTO library_statistics
            (books_count, authors_count, readers_count)
        VALUES (
            (SELECT COUNT(*) FROM books),
            (SELECT COUNT(*) FROM authors),
            (SELECT COUNT(*) FROM readers)
        );
    $$
    );

SELECT * FROM library_statistics;
```

![img_20.png](img_20.png)
![img_21.png](img_21.png)

8.2. крон для проверки и подсчета просроченных книг (не возвращенных в срок)

```sql
CREATE TABLE overdue_statistics (
      id SERIAL PRIMARY KEY,
      overdue_count INT,
      checked_at TIMESTAMP DEFAULT NOW()
);

SELECT cron.schedule(
               'overdue_loans_job',
               '* * * * *',
               $$
        INSERT INTO overdue_statistics (overdue_count)
        SELECT COUNT(*)
        FROM loans
        WHERE return_date IS NULL
          AND loan_date < CURRENT_DATE - 30;
    $$
    );

SELECT * FROM overdue_statistics;
```

![img_22.png](img_22.png)

8.3. проверка наличия книг

```sql
CREATE TABLE availability_statistics (
      id SERIAL PRIMARY KEY,
      unavailable_count INT,
      checked_at TIMESTAMP DEFAULT NOW()
);

SELECT cron.schedule(
               'check_book_availability_job',
               '* * * * *',
               $$
        INSERT INTO availability_statistics (unavailable_count)
        SELECT COUNT(*)
        FROM books
        WHERE amount = 0;
    $$
    );

SELECT * FROM availability_statistics;
```

![img_23.png](img_23.png)
![img_24.png](img_24.png)


9. все кроны

```sql
SELECT * FROM cron.job;
```

![img_25.png](img_25.png)

10. запрос на просмтор выполнения кронов 

```sql
SELECT * FROM cron.job_run_details;

```

![img_26.png](img_26.png)