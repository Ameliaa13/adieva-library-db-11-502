CREATE TABLE books_test AS SELECT * FROM books;

INSERT INTO books_test (id, title, publication_year, author_id, genre_id, price, amount)
SELECT
    (SELECT COALESCE(MAX(id), 0) FROM books_test) + i,
    'Книга ' || i,
    1900 + FLOOR(RANDOM() * 127)::INT,
    1 + FLOOR(RANDOM() * 10)::INT,
    1 + FLOOR(RANDOM() * 10)::INT,
    ROUND((RANDOM() * 3000)::NUMERIC, 2),
    FLOOR(RANDOM() * 20)::INT
FROM generate_series(1, 350000) AS i;

SELECT COUNT(*) FROM books_test;

SELECT * FROM books_test LIMIT 20;

ANALYZE books_test;

--

EXPLAIN (ANALYSE , BUFFERS) SELECT * FROM books_test WHERE price>2990;

EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM books_test WHERE title= 'Книга 150000';

EXPLAIN (ANALYZE ,BUFFERS ) SELECT * FROM books_test WHERE title LIKE '%12345';

EXPLAIN (ANALYZE , BUFFERS ) SELECT * FROM books_test WHERE title LIKE 'Книга 12345%';

--

CREATE INDEX idx_books_price_btree ON books_test USING btree (price);

CREATE INDEX idx_books_title_btree ON books_test USING btree (title );

--

EXPLAIN (ANALYSE , BUFFERS) SELECT * FROM books_test WHERE price>2990;

EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM books_test WHERE title= 'Книга 150000';

EXPLAIN (ANALYZE ,BUFFERS ) SELECT * FROM books_test WHERE title LIKE '%12345';

EXPLAIN (ANALYZE , BUFFERS ) SELECT * FROM books_test WHERE title LIKE 'Книга 12345%';

--

DROP INDEX idx_books_price_btree;
DROP INDEX idx_books_title_btree;

CREATE INDEX idx_books_price_hash ON books_test USING hash (price);

CREATE INDEX idx_books_title_hash ON books_test USING hash (title);

--

EXPLAIN (ANALYSE , BUFFERS) SELECT * FROM books_test WHERE price>2990;

EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM books_test WHERE title= 'Книга 150000';

EXPLAIN (ANALYZE ,BUFFERS ) SELECT * FROM books_test WHERE title LIKE '%12345';

EXPLAIN (ANALYZE , BUFFERS ) SELECT * FROM books_test WHERE title LIKE 'Книга 12345%';

--
DROP INDEX idx_books_price_hash;
DROP INDEX idx_books_title_hash;


EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM books_test
WHERE author_id = 3 AND price > 2990;

CREATE INDEX idx_books_author_price ON books_test USING BTREE (author_id, price);

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM books_test
WHERE author_id = 3 AND price > 2990;