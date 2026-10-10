# Data Dictionary

This project uses the nine CSV files included in the Brazilian E-Commerce Public Dataset by Olist. The MySQL schema normalizes the source into nine analytical tables.

## Core transaction tables

| Table | Grain | Primary key | Main analytical fields |
|---|---|---|---|
| `orders` | One row per order | `order_id` | Customer, status, purchase, approval, carrier, delivered and estimated delivery timestamps |
| `order_items` | One row per item within an order | `order_id`, `order_item_id` | Product, seller, price, freight value and shipping limit |
| `order_payments` | One row per payment sequence within an order | `order_id`, `payment_sequential` | Payment type, installments and payment value |
| `order_reviews` | One row per review-order combination | `review_id`, `order_id` | Review score, comments and review timestamps |

## Dimension and reference tables

| Table | Grain | Primary key | Main analytical fields |
|---|---|---|---|
| `customers` | One row per order-level customer record | `customer_id` | Persistent customer ID, city, state and zip prefix |
| `sellers` | One row per seller | `seller_id` | Seller city, state and zip prefix |
| `products` | One row per product | `product_id` | Category, description attributes, weight and dimensions |
| `category_translation` | One row per Portuguese product category | `product_category_name` | English product category name |
| `geolocation` | One row per source geolocation record | Generated `geolocation_id` | Zip prefix, latitude, longitude, city and state |

## Important identifiers

- `customer_id` identifies the customer record attached to a specific order.
- `customer_unique_id` identifies the same customer across multiple orders.
- `order_id` is the shared key between orders, items, payments and reviews.
- An order may contain products from more than one seller.
- Zip-code prefixes are stored as text so leading zeros are preserved.

## Relationship limitations

- `products.product_category_name` can be joined to `category_translation`, but the database does not enforce a foreign key because two source categories are absent from the translation file.
- Customer and seller zip prefixes can be compared with `geolocation`, but no foreign key is enforced because the geolocation source contains repeated zip prefixes.
- The source contains repeated and exact duplicate geolocation rows. A generated key preserves the original records without implying that zip prefix is unique.

