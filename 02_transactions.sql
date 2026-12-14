-- ==========================================
-- Транзакции интернет-магазина
-- ==========================================

-- 1. Создание заказа с уменьшением остатка товара

BEGIN;

-- Проверяем наличие товара и уменьшаем остаток
UPDATE products
SET stock_quantity = stock_quantity - 2
WHERE product_id = 1
  AND stock_quantity >= 2
  AND is_active = TRUE
RETURNING product_id, product_name, stock_quantity;

-- Создаём новый заказ
INSERT INTO orders
(customer_id, order_date, status, total_amount)
VALUES
(2, CURRENT_DATE, 'pending', 2100)
RETURNING order_id;

-- Добавляем товар в заказ
INSERT INTO order_items
(order_id, product_id, quantity, unit_price)
VALUES
(6, 1, 2, 1050);

-- Подтверждаем транзакцию
COMMIT;
