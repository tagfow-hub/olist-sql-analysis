/*
============================================================
Olist E-Commerce Dataset - MySQL Schema
============================================================

Purpose:
Creates a clean relational MySQL database for the nine Olist
CSV files.

WARNING:
This script drops the existing `olist` database and all data
inside it before recreating the database.

Recommended import order:
1. category_translation
2. customers
3. sellers
4. products
5. orders
6. order_items
7. order_payments
8. order_reviews
9. geolocation

DBeaver CSV settings:
- Encoding: UTF-8
- Delimiter: ,
- Header position: Top
- Quote character: "
- Set empty strings to NULL: enabled
- Trim whitespaces: enabled
- Date/time format: yyyy-MM-dd HH:mm:ss

CSV column mapping corrections for products:
- product_name_lenght        -> product_name_length
- product_description_lenght -> product_description_length
- product_photos_qty         -> product_photos_quantity
============================================================
*/

DROP DATABASE IF EXISTS olist;

CREATE DATABASE olist
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE olist;


-- =========================================================
-- 1. Product category translation
-- CSV: product_category_name_translation.csv
-- =========================================================

CREATE TABLE category_translation
(
    product_category_name         VARCHAR(60) NOT NULL,
    product_category_name_english VARCHAR(60) NOT NULL,

    CONSTRAINT pk_category_translation
        PRIMARY KEY (product_category_name),

    CONSTRAINT uq_category_translation_english
        UNIQUE (product_category_name_english)
)
ENGINE = InnoDB;


-- =========================================================
-- 2. Customers
-- CSV: olist_customers_dataset.csv
-- =========================================================

CREATE TABLE customers
(
    customer_id              CHAR(32)    NOT NULL,
    customer_unique_id       CHAR(32)    NOT NULL,
    customer_zip_code_prefix CHAR(5)     NOT NULL,
    customer_city            VARCHAR(50) NOT NULL,
    customer_state           CHAR(2)     NOT NULL,

    CONSTRAINT pk_customers
        PRIMARY KEY (customer_id),

    INDEX idx_customers_unique_id (customer_unique_id),
    INDEX idx_customers_zip_code (customer_zip_code_prefix),
    INDEX idx_customers_state_city (customer_state, customer_city)
)
ENGINE = InnoDB;


-- =========================================================
-- 3. Sellers
-- CSV: olist_sellers_dataset.csv
-- =========================================================

CREATE TABLE sellers
(
    seller_id              CHAR(32)    NOT NULL,
    seller_zip_code_prefix CHAR(5)     NOT NULL,
    seller_city            VARCHAR(50) NOT NULL,
    seller_state           CHAR(2)     NOT NULL,

    CONSTRAINT pk_sellers
        PRIMARY KEY (seller_id),

    INDEX idx_sellers_zip_code (seller_zip_code_prefix),
    INDEX idx_sellers_state_city (seller_state, seller_city)
)
ENGINE = InnoDB;


-- =========================================================
-- 4. Products
-- CSV: olist_products_dataset.csv
-- =========================================================

CREATE TABLE products
(
    product_id                 CHAR(32)         NOT NULL,
    product_category_name      VARCHAR(60)      NULL,
    product_name_length        TINYINT UNSIGNED NULL,
    product_description_length SMALLINT UNSIGNED NULL,
    product_photos_quantity    TINYINT UNSIGNED NULL,
    product_weight_g           SMALLINT UNSIGNED NULL,
    product_length_cm          TINYINT UNSIGNED NULL,
    product_height_cm          TINYINT UNSIGNED NULL,
    product_width_cm           TINYINT UNSIGNED NULL,

    CONSTRAINT pk_products
        PRIMARY KEY (product_id),

    INDEX idx_products_category (product_category_name)
)
ENGINE = InnoDB;


-- =========================================================
-- 5. Orders
-- CSV: olist_orders_dataset.csv
-- =========================================================

CREATE TABLE orders
(
    order_id                      CHAR(32)    NOT NULL,
    customer_id                   CHAR(32)    NOT NULL,
    order_status                  VARCHAR(20) NOT NULL,
    order_purchase_timestamp      DATETIME    NOT NULL,
    order_approved_at             DATETIME    NULL,
    order_delivered_carrier_date  DATETIME    NULL,
    order_delivered_customer_date DATETIME    NULL,
    order_estimated_delivery_date DATETIME    NOT NULL,

    CONSTRAINT pk_orders
        PRIMARY KEY (order_id),

    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id),

    INDEX idx_orders_customer (customer_id),
    INDEX idx_orders_purchase_timestamp (order_purchase_timestamp),
    INDEX idx_orders_status (order_status)
)
ENGINE = InnoDB;


-- =========================================================
-- 6. Order items
-- CSV: olist_order_items_dataset.csv
-- =========================================================

CREATE TABLE order_items
(
    order_id           CHAR(32)      NOT NULL,
    order_item_id      TINYINT UNSIGNED NOT NULL,
    product_id         CHAR(32)      NOT NULL,
    seller_id          CHAR(32)      NOT NULL,
    shipping_limit_date DATETIME     NOT NULL,
    price              DECIMAL(10,2) NOT NULL,
    freight_value      DECIMAL(10,2) NOT NULL,

    CONSTRAINT pk_order_items
        PRIMARY KEY (order_id, order_item_id),

    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id)
        REFERENCES orders (order_id),

    CONSTRAINT fk_order_items_product
        FOREIGN KEY (product_id)
        REFERENCES products (product_id),

    CONSTRAINT fk_order_items_seller
        FOREIGN KEY (seller_id)
        REFERENCES sellers (seller_id),

    INDEX idx_order_items_product (product_id),
    INDEX idx_order_items_seller (seller_id),
    INDEX idx_order_items_shipping_limit (shipping_limit_date)
)
ENGINE = InnoDB;


-- =========================================================
-- 7. Order payments
-- CSV: olist_order_payments_dataset.csv
-- =========================================================

CREATE TABLE order_payments
(
    order_id             CHAR(32)         NOT NULL,
    payment_sequential   TINYINT UNSIGNED NOT NULL,
    payment_type         VARCHAR(20)      NOT NULL,
    payment_installments TINYINT UNSIGNED NOT NULL,
    payment_value        DECIMAL(10,2)    NOT NULL,

    CONSTRAINT pk_order_payments
        PRIMARY KEY (order_id, payment_sequential),

    CONSTRAINT fk_order_payments_order
        FOREIGN KEY (order_id)
        REFERENCES orders (order_id),

    INDEX idx_order_payments_type (payment_type)
)
ENGINE = InnoDB;


-- =========================================================
-- 8. Order reviews
-- CSV: olist_order_reviews_dataset.csv
-- review_id is not unique by itself in the source data.
-- =========================================================

CREATE TABLE order_reviews
(
    review_id               CHAR(32)     NOT NULL,
    order_id                CHAR(32)     NOT NULL,
    review_score            TINYINT UNSIGNED NOT NULL,
    review_comment_title    VARCHAR(100) NULL,
    review_comment_message  TEXT         NULL,
    review_creation_date    DATETIME     NOT NULL,
    review_answer_timestamp DATETIME     NOT NULL,

    CONSTRAINT pk_order_reviews
        PRIMARY KEY (review_id, order_id),

    CONSTRAINT fk_order_reviews_order
        FOREIGN KEY (order_id)
        REFERENCES orders (order_id),

    CONSTRAINT chk_order_reviews_score
        CHECK (review_score BETWEEN 1 AND 5),

    INDEX idx_order_reviews_order (order_id),
    INDEX idx_order_reviews_score (review_score),
    INDEX idx_order_reviews_creation_date (review_creation_date)
)
ENGINE = InnoDB;


-- =========================================================
-- 9. Geolocation
-- CSV: olist_geolocation_dataset.csv
--
-- The source contains repeated zip codes and 261,831 exact
-- duplicate rows. A generated ID is used because the source
-- columns do not form a reliable primary key.
-- Leave geolocation_id unmapped during CSV import.
-- =========================================================

CREATE TABLE geolocation
(
    geolocation_id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    geolocation_zip_code_prefix CHAR(5)         NOT NULL,
    geolocation_lat             DECIMAL(10,7)   NOT NULL,
    geolocation_lng             DECIMAL(11,7)   NOT NULL,
    geolocation_city            VARCHAR(50)      NOT NULL,
    geolocation_state           CHAR(2)          NOT NULL,

    CONSTRAINT pk_geolocation
        PRIMARY KEY (geolocation_id),

    INDEX idx_geolocation_zip_code (geolocation_zip_code_prefix),
    INDEX idx_geolocation_state_city
        (geolocation_state, geolocation_city)
)
ENGINE = InnoDB;


/*
============================================================
Notes
============================================================

1. Zip-code prefixes use CHAR(5), not a numeric type, because
   values such as 01037 must keep their leading zero.

2. customer_id identifies the customer record linked to an
   order. customer_unique_id identifies the same person across
   multiple orders.

3. No foreign key was added between products and
   category_translation because the source translation file
   is missing two product categories:
   - pc_gamer
   - portateis_cozinha_e_preparadores_de_alimentos

4. No foreign keys were added from customers or sellers to
   geolocation because zip-code prefixes are not unique in the
   geolocation source.
============================================================
*/
