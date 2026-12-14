
-- ==========================================
-- Интернет-магазин
-- Создание таблиц базы данных
-- ==========================================

-- Удаляем таблицы, если они уже существуют
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

-- Таблица клиентов
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    city VARCHAR(100) NOT NULL
);

-- Таблица товаров
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    description TEXT,
    price NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    stock_quantity INTEGER NOT NULL CHECK (stock_quantity >= 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- Таблица заказов
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    order_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('pending', 'processing', 'completed', 'cancelled')),
    total_amount NUMERIC(10, 2) NOT NULL CHECK (total_amount >= 0)
);

-- Таблица товаров в заказах
CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10, 2) NOT NULL CHECK (unit_price > 0)
);


-- ==========================================
-- Заполнение таблиц тестовыми данными
-- ==========================================

-- Добавляем клиентов
INSERT INTO customers (first_name, last_name, email, city) VALUES
('Ivan', 'Petrenko', 'ivan@gmail.com', 'Kyiv'),
('Anna', 'Kovalenko', 'anna@gmail.com', 'Lviv'),
('Maksym', 'Shevchenko', 'maksym@gmail.com', 'Odesa'),
('Olena', 'Bondarenko', 'olena@gmail.com', 'Kharkiv');

-- Добавляем товары
INSERT INTO products
(product_name, description, price, stock_quantity, is_active) VALUES
('Laptop Lenovo', 'Laptop for work and study', 1000, 10, TRUE),
('Wireless Mouse', 'Wireless computer mouse', 250, 15, TRUE),
('Smartphone Samsung', 'Modern smartphone', 1200, 5, TRUE),
('Monitor LG', 'Full HD monitor', 800, 8, TRUE),
('Keyboard Logitech', 'Computer keyboard', 1500, 3, TRUE),
('Headphones Sony', 'Wireless headphones', 300, 0, TRUE);

-- Добавляем заказы
INSERT INTO orders
(customer_id, order_date, status, total_amount) VALUES
(1, '2026-11-01', 'completed', 1250),
(2, '2026-11-03', 'processing', 2400),
(3, '2026-11-05', 'completed', 800),
(1, '2026-11-10', 'pending', 1500),
(4, '2026-11-12', 'completed', 600);

-- Добавляем товары в заказы
INSERT INTO order_items
(order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 1000),
(1, 2, 1, 250),
(2, 3, 2, 1200),
(3, 4, 1, 800),
(4, 5, 1, 1500),
(5, 6, 2, 300);

-- ==========================================
-- Создание представлений (VIEW)
-- ==========================================

-- 1. Представление с информацией о клиентах и заказах
CREATE OR REPLACE VIEW customer_orders AS
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    o.order_id,
    o.order_date,
    o.status,
    o.total_amount
FROM customers c
INNER JOIN orders o
    ON c.customer_id = o.customer_id;


-- 2. Представление товаров, доступных для продажи
CREATE OR REPLACE VIEW in_stock_products AS
SELECT
    product_id,
    product_name,
    price,
    stock_quantity
FROM products
WHERE stock_quantity > 0
  AND is_active = TRUE;


-- 3. Представление завершённых заказов
CREATE OR REPLACE VIEW completed_orders AS
SELECT
    o.order_id,
    c.first_name,
    c.last_name,
    o.order_date,
    o.total_amount
FROM orders o
INNER JOIN customers c
    ON o.customer_id = c.customer_id
WHERE o.status = 'completed';