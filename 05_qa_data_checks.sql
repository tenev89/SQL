-- QA data checks: queries a tester runs to find bad data in an online shop database.
-- The script creates a small sample database with planted defects, then runs one check per defect.
-- Every check should return rows here; on clean data, every check should return no rows.
-- Written in standard SQL; runs as-is in SQLite and PostgreSQL.

-- ---------- Sample schema and data ----------

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
  id         INTEGER PRIMARY KEY,
  email      VARCHAR(100),
  name       VARCHAR(100),
  created_at DATE
);

CREATE TABLE products (
  id    INTEGER PRIMARY KEY,
  name  VARCHAR(100),
  price DECIMAL(10, 2)
);

CREATE TABLE orders (
  id         INTEGER PRIMARY KEY,
  user_id    INTEGER,          -- no foreign key, so orphan orders are possible
  status     VARCHAR(20),
  total      DECIMAL(10, 2),
  created_at DATE
);

CREATE TABLE order_items (
  id         INTEGER PRIMARY KEY,
  order_id   INTEGER,
  product_id INTEGER,
  quantity   INTEGER,
  unit_price DECIMAL(10, 2)
);

INSERT INTO users VALUES
  (1, 'anna@example.com',  'Anna',  '2026-01-10'),
  (2, 'boris@example.com', 'Boris', '2026-02-15'),
  (3, 'ANNA@example.com',  'Anna',  '2026-03-01'),   -- defect: duplicate email (different case)
  (4, NULL,                'Dimo',  '2026-03-05'),   -- defect: missing email
  (5, 'elena@example',     'Elena', '2026-04-20');   -- defect: invalid email format

INSERT INTO products VALUES
  (1, 'Keyboard', 50.00),
  (2, 'Mouse',    20.00),
  (3, 'Monitor',  -5.00);                            -- defect: negative price

INSERT INTO orders VALUES
  (1, 1,  'PAID',      70.00, '2026-05-01'),
  (2, 2,  'PAID',      45.00, '2026-05-02'),         -- defect: total doesn't match its items (40.00)
  (3, 99, 'PAID',      20.00, '2026-05-03'),         -- defect: user 99 doesn't exist
  (4, 1,  'SHIPPED',    0.00, '2026-05-04'),         -- defect: order with no items
  (5, 2,  'REFUNDING', 50.00, '2026-05-05'),         -- defect: status not in the allowed list
  (6, 3,  'PAID',      50.00, '2026-02-20');         -- defect: order placed before the user registered

INSERT INTO order_items VALUES
  (1, 1, 1, 1, 50.00),
  (2, 1, 2, 1, 20.00),
  (3, 2, 2, 2, 20.00),
  (4, 3, 2, 1, 20.00),
  (5, 5, 1, 1, 50.00),
  (6, 6, 1, 1, 50.00),
  (7, 1, 2, 0, 20.00);                               -- defect: zero quantity

-- ---------- Checks ----------

-- 1. Duplicate emails (case-insensitive): an email should belong to one account.
SELECT LOWER(email) AS email, COUNT(*) AS accounts
FROM users
WHERE email IS NOT NULL
GROUP BY LOWER(email)
HAVING COUNT(*) > 1;

-- 2. Required fields that are empty.
SELECT id, name
FROM users
WHERE email IS NULL OR TRIM(email) = '';

-- 3. Emails without a dot after the @ (a basic format check).
SELECT id, email
FROM users
WHERE email IS NOT NULL
  AND email NOT LIKE '%_@_%._%';

-- 4. Orphan records: orders whose user doesn't exist.
SELECT o.id AS order_id, o.user_id
FROM orders o
  LEFT JOIN users u ON u.id = o.user_id
WHERE u.id IS NULL;

-- 5. Orders with no items.
SELECT o.id AS order_id, o.status
FROM orders o
WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.order_id = o.id);

-- 6. Order totals that don't match the sum of their items.
SELECT o.id AS order_id, o.total, SUM(oi.quantity * oi.unit_price) AS items_total
FROM orders o
  JOIN order_items oi ON oi.order_id = o.id
GROUP BY o.id, o.total
HAVING o.total <> SUM(oi.quantity * oi.unit_price);

-- 7. Values outside the allowed range.
SELECT 'product' AS record, id, price AS value
FROM products
WHERE price <= 0
UNION ALL
SELECT 'order item', id, quantity
FROM order_items
WHERE quantity <= 0;

-- 8. Statuses that aren't in the allowed list.
SELECT id AS order_id, status
FROM orders
WHERE status NOT IN ('NEW', 'PAID', 'SHIPPED', 'DELIVERED', 'CANCELLED');

-- 9. Events in an impossible order: an order placed before its user registered.
SELECT o.id AS order_id, o.created_at AS ordered_on, u.created_at AS registered_on
FROM orders o
  JOIN users u ON u.id = o.user_id
WHERE o.created_at < u.created_at;
