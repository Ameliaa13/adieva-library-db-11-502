### Без Индексов
1. ">"

```sql
EXPLAIN (ANALYSE , BUFFERS) 
        SELECT * FROM books_test WHERE price>2990;

```

![img.png](img.png)

2. "="

```sql
EXPLAIN (ANALYZE, BUFFERS) 
        SELECT * FROM books_test WHERE title= 'Книга 150000';

```

![img_1.png](img_1.png)

3. " %like "

```sql
EXPLAIN (ANALYZE ,BUFFERS ) 
        SELECT * FROM books_test WHERE title LIKE '%12345';

```

![img_2.png](img_2.png)

4. " like% "

```sql
EXPLAIN (ANALYZE , BUFFERS ) 
        SELECT * FROM books_test WHERE title LIKE 'Книга 12345%';

```

![img_3.png](img_3.png)

5. ### индексы B-Tree

```sql
CREATE INDEX idx_books_price_btree ON books_test USING btree (price);

CREATE INDEX idx_books_title_btree ON books_test USING btree (title );
```

5.1. ">"

```sql
EXPLAIN (ANALYSE , BUFFERS) 
        SELECT * FROM books_test WHERE price>2990;
```
![img_4.png](img_4.png)

5.2. "="

```sql
EXPLAIN (ANALYZE, BUFFERS) 
        SELECT * FROM books_test WHERE title= 'Книга 150000';

```

![img_5.png](img_5.png)

5.3. " %like "

```sql
EXPLAIN (ANALYZE ,BUFFERS ) 
        SELECT * FROM books_test WHERE title LIKE '%12345';

```

![img_6.png](img_6.png)

5.4. " like% "

```sql
EXPLAIN (ANALYZE , BUFFERS ) 
        SELECT * FROM books_test WHERE title LIKE 'Книга 12345%';
```

![img_7.png](img_7.png)


6. Индексы Hash

```sql
CREATE INDEX idx_books_price_hash ON books_test USING hash (price);

CREATE INDEX idx_books_title_hash ON books_test USING hash (title);
```

6.1. ">"

```sql
EXPLAIN (ANALYSE , BUFFERS) 
        SELECT * FROM books_test WHERE price>2990;
```

![img_8.png](img_8.png)

6.2. "="

```sql
EXPLAIN (ANALYZE, BUFFERS) 
        SELECT * FROM books_test WHERE title= 'Книга 150000';
```

![img_9.png](img_9.png)

6.3. " %like "

```sql
EXPLAIN (ANALYZE ,BUFFERS ) 
        SELECT * FROM books_test WHERE title LIKE '%12345';

```

![img_10.png](img_10.png)

6.4.  " like% "

```sql
EXPLAIN (ANALYZE , BUFFERS ) 
        SELECT * FROM books_test WHERE title LIKE 'Книга 12345%';
```

![img_11.png](img_11.png)

## Доп задание 

7. Составной индекс 

7.1. без индекса

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM books_test
WHERE author_id = 3 AND price > 2990;
```

![img_12.png](img_12.png)

7.2. индекс

```sql
CREATE INDEX idx_books_author_price ON books_test USING BTREE (author_id, price);
```


7.3. запрос с индексом 

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM books_test
WHERE author_id = 3 AND price > 2990;
```

![img_13.png](img_13.png)


## Выводы 


### 1. Запрос на `>`

- Без индекса: использован Parallel Seq Scan. Время: 83.897 мс. Buffers: 3272.
- С индексом B-tree: использованы Bitmap Heap Scan и Bitmap Index Scan. Время: 1.255 мс. Buffers: 983.
- С индексом Hash: использован Parallel Seq Scan. Время: 153.358 мс. Buffers: 3272.

**Вывод:**
B-tree хорошо оптимизирует поиск по диапазону значений. Время выполнения уменьшилось примерно в 67 раз, 
также сократилось количество обращений к буферам. Hash не используется, так как не поддерживает поиск по диапазону.

### 2. Запрос на `=`

- Без индекса: использован Parallel Seq Scan. Время: 71.292 мс. Buffers: 3272.
- С индексом B-tree: использован Index Scan. Время: 0.124 мс. Buffers: 4.
- С индексом Hash: использован Index Scan. Время: 0.162 мс. Buffers: 3.

**Вывод:** 
оба индекса хорошо подходят для поиска по точному значению. В данном случае B-tree оказался немного быстрее Hash, 
но Hash использовал меньше буферов. По сравнению с запросом без индекса время выполнения значительно сократилось.

### 3. Запрос на `LIKE '%12345'`

- Без индекса: использован Parallel Seq Scan. Время: 69.302 мс. Buffers: 3272.
- С индексом B-tree: использован Parallel Seq Scan. Время: 63.238 мс. Buffers: 3272.
- С индексом Hash: использован Parallel Seq Scan. Время: 154.750 мс. Buffers: 3272.

**Вывод:** 
оптимизации не произошло, так как поиск осуществляется не по началу строки. Ни один из созданных индексов не использовался,
поэтому во всех трёх случаях происходило сканирование всей таблицы.

### 4. Запрос на `LIKE 'Книга 12345%'`

- Без индекса: использован Parallel Seq Scan. Время: 70.763 мс. Buffers: 3272.
- С индексом B-tree: использован Parallel Seq Scan. Время: 66.867 мс. Buffers: 3272.
- С индексом Hash: использован Parallel Seq Scan. Время: 70.324 мс. Buffers: 3272.

**Вывод:** 
существенной оптимизации не произошло. B-tree может использоваться для поиска по началу строки, но в данном случае 
индекс не был использован, что может быть связано с настройками локали базы данных. Hash не поддерживает поиск по шаблону.

### 5. Составной индекс

- Без индекса: использован Parallel Seq Scan. Время: 70.043 мс. Buffers: 3272.
- С составным индексом по `author_id` и `price`: использованы Bitmap Heap Scan и Bitmap Index Scan. Время: 0.518 мс. Buffers: 127.

**Вывод:**
составной индекс позволил ускорить выполнение запроса примерно в 135 раз. Также значительно уменьшилось количество обращений к буферам, 
так как поиск выполнялся по двум столбцам с использованием одного индекса.


В ходе работы выяснилось, что B-tree является более универсальным индексом, так как подходит для поиска по точному значению и по диапазону.
Hash эффективен при поиске по точному совпадению. Составной индекс хорошо подходит для запросов с условиями по нескольким столбцам.

При этом наличие индекса не всегда гарантирует ускорение запроса. 
В некоторых случаях PostgreSQL продолжает использовать полное сканирование таблицы.