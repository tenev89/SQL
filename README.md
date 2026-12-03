# SQL for QA

SQL practice queries, plus the data checks I use as a QA engineer to find bad data in a database.

## Files

| File | Topic |
|---|---|
| [01_select_basics_nobel.sql](01_select_basics_nobel.sql) | Filtering with `WHERE`, `BETWEEN`, `IN` / `NOT IN` |
| [02_sum_and_count.sql](02_sum_and_count.sql) | Aggregate functions: `COUNT`, `SUM`, `GROUP BY` |
| [03_subqueries.sql](03_subqueries.sql) | Subqueries, `ALL`, handling `NULL` values |
| [04_joins.sql](04_joins.sql) | `INNER`, `LEFT` and `RIGHT JOIN`, joining three tables |
| [**05_qa_data_checks.sql**](05_qa_data_checks.sql) | **Data-quality checks for testing** (see below) |

Files 01 to 04 are my solutions to the [SQLZoo](https://sqlzoo.net/) tutorials, which provide the tables. You can paste any query into the matching SQLZoo page to run it.

## QA data checks

[05_qa_data_checks.sql](05_qa_data_checks.sql) creates a small online-shop database (users, products, orders, order items) with planted defects, then runs one query per defect. Each query lists the records with that defect:

| # | Check | Example of what it finds |
|---|---|---|
| 1 | Duplicate records | Two accounts with the same email, differing only in letter case |
| 2 | Missing required fields | A user with no email |
| 3 | Invalid formats | An email without a domain ending |
| 4 | Orphan records | An order whose user doesn't exist |
| 5 | Missing child records | An order with no items |
| 6 | Calculated values that don't match | An order total that differs from the sum of its items |
| 7 | Values out of range | A negative price, a zero quantity |
| 8 | Invalid statuses | An order status that isn't in the allowed list |
| 9 | Impossible sequences | An order placed before its user registered |

These are the checks I'd run after a data migration, an import or a release that changes the schema. On clean data, every query returns no rows.

Run it in SQLite:

```bash
sqlite3 :memory: < 05_qa_data_checks.sql
```

It also runs as-is in PostgreSQL.
