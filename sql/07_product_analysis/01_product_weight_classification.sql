/*
Purpose: Classification of products according to whether their weight is at least five kilograms.
*/

SELECT
	p.product_id,
	ct.product_category_name_english,
	CASE
		WHEN p.product_weight_g IS NULL THEN NULL
		WHEN p.product_weight_g >= 5000 THEN 1
		ELSE 0 END as Product_above_5kg
FROM products p
LEFT JOIN category_translation ct
	ON ct.product_category_name = p.product_category_name;
