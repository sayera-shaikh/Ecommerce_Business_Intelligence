SHOW SESSION VARIABLES LIKE 'local_infile';
LOAD DATA LOCAL INFILE
'./data/cleaned/orders_clean.csv'
INTO TABLE ecommerce_analytics.orders_clean
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    order_id,
    customer_id,
    order_status,
    @purchase_date,
    @approved_date,
    @carrier_date,
    @delivered_date,
    @estimated_date,
    @date_issue
)
SET
    order_purchase_timestamp = NULLIF(@purchase_date, ''),
    order_approved_at = NULLIF(@approved_date, ''),
    order_delivered_carrier_date = NULLIF(@carrier_date, ''),
    order_delivered_customer_date = NULLIF(@delivered_date, ''),
    order_estimated_delivery_date = NULLIF(@estimated_date, ''),
    date_sequence_issue = CASE
        WHEN LOWER(TRIM(@date_issue)) = 'true' THEN 1
        WHEN LOWER(TRIM(@date_issue)) = 'false' THEN 0
        ELSE NULL
    END;
    SELECT COUNT(*) AS total_records
FROM ecommerce_analytics.orders_clean;
SELECT
    COUNT(*) AS total_orders,
    SUM(date_sequence_issue = 1) AS flagged_orders,
    SUM(date_sequence_issue = 0) AS normal_orders,
    SUM(order_purchase_timestamp IS NULL) AS missing_purchase_dates
FROM ecommerce_analytics.orders_clean;
CREATE TABLE order_items_clean (
    order_id VARCHAR(32),
    order_item_id INT,
    product_id VARCHAR(32),
    seller_id VARCHAR(32),
    shipping_limit_date DATETIME,
    price DECIMAL(12,2),
    freight_value DECIMAL(12,2),
    PRIMARY KEY (order_id, order_item_id)
);
LOAD DATA LOCAL INFILE
'./data/cleaned/order_items_clean.csv'
INTO TABLE ecommerce_analytics.order_items_clean
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    order_id,
    order_item_id,
    product_id,
    seller_id,
    @shipping_date,
    price,
    freight_value
)
SET shipping_limit_date = NULLIF(@shipping_date, '');
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(DISTINCT product_id) AS unique_products,
    SUM(price = 0) AS zero_price_records
FROM ecommerce_analytics.order_items_clean;
CREATE TABLE payments_clean (
    order_id VARCHAR(32),
    payment_sequential INT,
    payment_type VARCHAR(30),
    payment_installments INT,
    payment_value DECIMAL(12,2),
    zero_payment_flag BOOLEAN,
    PRIMARY KEY (order_id, payment_sequential)
);
LOAD DATA LOCAL INFILE
'./data/cleaned/payments_clean.csv'
INTO TABLE ecommerce_analytics.payments_clean
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value,
    @zero_flag
)
SET zero_payment_flag = CASE
    WHEN LOWER(TRIM(@zero_flag)) = 'true' THEN 1
    WHEN LOWER(TRIM(@zero_flag)) = 'false' THEN 0
    ELSE NULL
END;
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(payment_value) AS total_payment,
    SUM(zero_payment_flag = 1) AS zero_payment_records
FROM ecommerce_analytics.payments_clean;
CREATE TABLE reviews_clean (
    review_id VARCHAR(32),
    order_id VARCHAR(32),
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME,
    PRIMARY KEY (review_id, order_id)
);
LOAD DATA LOCAL INFILE
'./data/cleaned/reviews_clean.csv'
INTO TABLE ecommerce_analytics.reviews_clean
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    @creation_date,
    @answer_date
)
SET
    review_creation_date = NULLIF(@creation_date, ''),
    review_answer_timestamp = NULLIF(@answer_date, '');SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT review_id) AS unique_reviews,
    COUNT(DISTINCT order_id) AS unique_orders,
    AVG(review_score) AS average_rating,
    SUM(review_score IS NULL) AS missing_scores
FROM ecommerce_analytics.reviews_clean;
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT review_id) AS unique_reviews,
    COUNT(DISTINCT order_id) AS unique_orders,
    AVG(review_score) AS average_rating,
    SUM(review_score IS NULL) AS missing_scores
FROM ecommerce_analytics.reviews_clean;
CREATE TABLE products_clean (
    product_id VARCHAR(32) PRIMARY KEY,
    product_category_name VARCHAR(150),
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,
    product_weight_g DECIMAL(10,2),
    product_length_cm DECIMAL(10,2),
    product_height_cm DECIMAL(10,2),
    product_width_cm DECIMAL(10,2),
    product_category_name_english VARCHAR(150)
);
LOAD DATA LOCAL INFILE
'./data/cleaned/products_clean.csv'
INTO TABLE ecommerce_analytics.products_clean
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    product_id,
    @category,
    @name_length,
    @description_length,
    @photos,
    @weight,
    @length,
    @height,
    @width,
    product_category_name_english
)
SET
    product_category_name = NULLIF(@category, ''),
    product_name_lenght = NULLIF(@name_length, ''),
    product_description_lenght = NULLIF(@description_length, ''),
    product_photos_qty = NULLIF(@photos, ''),
    product_weight_g = NULLIF(@weight, ''),
    product_length_cm = NULLIF(@length, ''),
    product_height_cm = NULLIF(@height, ''),
    product_width_cm = NULLIF(@width, '');
    SELECT
    COUNT(*) AS total_products,
    COUNT(DISTINCT product_id) AS unique_products,
    SUM(product_category_name IS NULL) AS missing_categories,
    SUM(product_weight_g IS NULL) AS missing_weights
FROM products_clean;
CREATE TABLE sellers_clean (
    seller_id VARCHAR(32) PRIMARY KEY,
    seller_zip_code_prefix VARCHAR(5),
    seller_city VARCHAR(100),
    seller_state CHAR(2)
);
LOAD DATA LOCAL INFILE
'./data/cleaned/sellers_clean.csv'
INTO TABLE ecommerce_analytics.sellers_clean
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;
SELECT
    COUNT(*) AS total_sellers,
    COUNT(DISTINCT seller_id) AS unique_sellers,
    COUNT(DISTINCT seller_state) AS total_states
FROM sellers_clean;
CREATE TABLE geolocation_clean (
    geolocation_zip_code_prefix VARCHAR(5),
    geolocation_lat DECIMAL(10,7),
    geolocation_lng DECIMAL(10,7),
    geolocation_city VARCHAR(100),
    geolocation_state CHAR(2),
    suspicious_coordinate_flag BOOLEAN
);
LOAD DATA LOCAL INFILE
'./data/cleaned/geolocation_clean.csv'
INTO TABLE ecommerce_analytics.geolocation_clean
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state,
    @suspicious_flag
)
SET suspicious_coordinate_flag = CASE
    WHEN LOWER(TRIM(@suspicious_flag)) = 'true' THEN 1
    WHEN LOWER(TRIM(@suspicious_flag)) = 'false' THEN 0
    ELSE NULL
END;
SHOW WARNINGS LIMIT 10;
ALTER TABLE geolocation_clean
MODIFY geolocation_lat DOUBLE,
MODIFY geolocation_lng DOUBLE;
SHOW COLUMNS FROM geolocation_clean;
TRUNCATE TABLE geolocation_clean;

LOAD DATA LOCAL INFILE
'./data/cleaned/geolocation_clean.csv'
INTO TABLE ecommerce_analytics.geolocation_clean
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state,
    @suspicious_flag
)
SET suspicious_coordinate_flag = CASE
    WHEN LOWER(TRIM(@suspicious_flag)) = 'true' THEN 1
    WHEN LOWER(TRIM(@suspicious_flag)) = 'false' THEN 0
    ELSE NULL
END;
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT geolocation_zip_code_prefix) AS unique_zip_codes,
    COUNT(DISTINCT geolocation_state) AS total_states,
    SUM(suspicious_coordinate_flag = 1) AS suspicious_coordinates
FROM geolocation_clean;
CREATE TABLE category_translation_clean (
    product_category_name VARCHAR(150) PRIMARY KEY,
    product_category_name_english VARCHAR(150)
);
LOAD DATA LOCAL INFILE
'./data/cleaned/category_translation_clean.csv'
INTO TABLE ecommerce_analytics.category_translation_clean
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;
SELECT
    'customers_clean' AS table_name, COUNT(*) AS total_records
FROM customers_clean

UNION ALL

SELECT 'orders_clean', COUNT(*) FROM orders_clean
UNION ALL
SELECT 'order_items_clean', COUNT(*) FROM order_items_clean
UNION ALL
SELECT 'payments_clean', COUNT(*) FROM payments_clean
UNION ALL
SELECT 'reviews_clean', COUNT(*) FROM reviews_clean
UNION ALL
SELECT 'products_clean', COUNT(*) FROM products_clean
UNION ALL
SELECT 'sellers_clean', COUNT(*) FROM sellers_clean
UNION ALL
SELECT 'geolocation_clean', COUNT(*) FROM geolocation_clean
UNION ALL
SELECT 'category_translation_clean', COUNT(*) FROM category_translation_clean;
SELECT
    COUNT(*) AS total_rows,
    SUM(review_comment_message IS NULL) AS null_messages,
    SUM(review_comment_title IS NULL) AS null_titles
FROM reviews_clean;
SELECT
    SUM(review_comment_message = '') AS empty_messages,
    SUM(review_comment_title = '') AS empty_titles
FROM reviews_clean;
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT review_id) AS unique_review_ids,
    COUNT(DISTINCT order_id) AS unique_orders
FROM reviews_clean;
SELECT *
FROM reviews_clean
ORDER BY review_creation_date DESC
LIMIT 10;
CREATE TABLE review_keys_check (
    review_id VARCHAR(50),
    order_id VARCHAR(50)
);
LOAD DATA LOCAL INFILE
'./data/cleaned/review_keys_check.csv'
INTO TABLE review_keys_check
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(review_id, order_id);
SELECT
    k.review_id,
    k.order_id
FROM review_keys_check k
LEFT JOIN reviews_clean r
    ON k.review_id = r.review_id
    AND k.order_id = r.order_id
WHERE r.review_id IS NULL;
SELECT COUNT(*) AS total_reviews,
       COUNT(DISTINCT review_id) AS unique_review_ids,
       COUNT(DISTINCT order_id) AS unique_orders
FROM reviews_clean;
SELECT review_id, order_id
FROM reviews_clean
WHERE review_id IN (
    '29a50943bdeaba02e4a222241a4b583a',
    'ceef71ec8c12263b2435a71d581b4716'
);
SHOW WARNINGS;
INSERT INTO reviews_clean (
    review_id, order_id, review_score,
    review_comment_title, review_comment_message,
    review_creation_date, review_answer_timestamp
)
VALUES (
    '29a50943bdeaba02e4a222241a4b583a',
    'f63f9a7699e3674c80a4ba92e56dfbb8',
    5,
    NULL,
    'Minha primeira compra to satisfeito muito bom',
    '2017-10-11 00:00:00',
    '2017-10-11 15:56:12'
);
INSERT INTO reviews_clean (
    review_id, order_id, review_score,
    review_comment_title, review_comment_message,
    review_creation_date, review_answer_timestamp
)
VALUES (
    'ceef71ec8c12263b2435a71d581b4716',
    '6a8e811c00442dbe2725f7a4edefd6c9',
    1,
    'Problema com a entrega',
    CONVERT(0x4f2070726f6475746f206ec3a36f20666f6920656e7472656775652e200d0a0d0a456d2031392f3034206f7320436f727265696f7320696e666f726d6172616d2071756520686f75766520756d20696d707265766973746f206e6120656e74726567612e0d0a0d0a536f6c696369746569206f206573746f726e6f20646120636f6d7072612065206573746f7520616775617264616e646f20617320646576696461732070726f766964c3aa6e636961732e USING utf8mb4),
    '2018-05-04 00:00:00',
    '2018-05-04 13:13:54'
);
SELECT
    COUNT(*) AS total_reviews,
    COUNT(DISTINCT review_id) AS unique_review_ids,
    COUNT(DISTINCT order_id) AS unique_orders
FROM reviews_clean;
USE ecommerce_analytics;

SELECT 'customers_clean' AS table_name, COUNT(*) AS total_rows FROM customers_clean
UNION ALL
SELECT 'orders_clean', COUNT(*) FROM orders_clean
UNION ALL
SELECT 'order_items_clean', COUNT(*) FROM order_items_clean
UNION ALL
SELECT 'payments_clean', COUNT(*) FROM payments_clean
UNION ALL
SELECT 'reviews_clean', COUNT(*) FROM reviews_clean
UNION ALL
SELECT 'products_clean', COUNT(*) FROM products_clean
UNION ALL
SELECT 'sellers_clean', COUNT(*) FROM sellers_clean
UNION ALL
SELECT 'geolocation_clean', COUNT(*) FROM geolocation_clean
UNION ALL
SELECT 'category_translation_clean', COUNT(*) FROM category_translation_clean;

SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    MONTH(o.order_purchase_timestamp) AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_sales
FROM orders_clean o
JOIN order_items_clean oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY
    YEAR(o.order_purchase_timestamp),
    MONTH(o.order_purchase_timestamp)
ORDER BY sales_year, sales_month;
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    MONTH(o.order_purchase_timestamp) AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_sales
FROM orders_clean o
JOIN order_items_clean oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY sales_year, sales_month
ORDER BY total_sales DESC
LIMIT 1;
SELECT
    p.product_category_name_english AS category,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(oi.order_item_id) AS total_items,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM order_items_clean oi
JOIN products_clean p
    ON oi.product_id = p.product_id
WHERE p.product_category_name_english IS NOT NULL
GROUP BY p.product_category_name_english
ORDER BY total_revenue DESC
LIMIT 10;
SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_spent
FROM customers_clean c
JOIN orders_clean o
    ON c.customer_id = o.customer_id
JOIN order_items_clean oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY total_spent DESC
LIMIT 10;
SELECT
    payment_type,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(payment_value), 2) AS total_payment
FROM payments_clean
GROUP BY payment_type
ORDER BY total_payment DESC;
SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders_clean),
        2
    ) AS percentage
FROM orders_clean
GROUP BY order_status
ORDER BY total_orders DESC;
SELECT
    review_score,
    COUNT(*) AS total_reviews,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM reviews_clean),
        2
    ) AS percentage
FROM reviews_clean
GROUP BY review_score
ORDER BY review_score;
SELECT
    ROUND(AVG(review_score), 2) AS average_review_score,
    COUNT(*) AS total_reviews,
    SUM(review_score <= 2) AS negative_reviews,
    SUM(review_score >= 4) AS positive_reviews
FROM reviews_clean;
SELECT
    CASE
        WHEN order_delivered_customer_date <= order_estimated_delivery_date
            THEN 'On Time'
        WHEN order_delivered_customer_date > order_estimated_delivery_date
            THEN 'Late'
        ELSE 'Unknown'
    END AS delivery_status,

    COUNT(*) AS total_orders

FROM orders_clean
WHERE order_status = 'delivered'
GROUP BY delivery_status
ORDER BY total_orders DESC;
SELECT
    CASE
        WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date
            THEN 'On Time'
        ELSE 'Late'
    END AS delivery_status,

    COUNT(r.review_id) AS total_reviews,

    ROUND(AVG(r.review_score), 2) AS average_review_score

FROM orders_clean o

JOIN reviews_clean r
    ON o.order_id = r.order_id

WHERE o.order_status = 'delivered'
AND o.order_delivered_customer_date IS NOT NULL
AND o.order_estimated_delivery_date IS NOT NULL

GROUP BY delivery_status;
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM customers_clean c
JOIN orders_clean o
    ON c.customer_id = o.customer_id
JOIN order_items_clean oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_revenue DESC;