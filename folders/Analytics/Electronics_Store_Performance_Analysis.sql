
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS gross_sales,
       ROUND(SUM(oi.quantity * oi.unit_price * oi.discount_pct), 2) AS discount_amount,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 2) AS net_sales
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;

SELECT p.category,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 2) AS net_sales
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.order_status = 'Completed'
GROUP BY p.category
ORDER BY net_sales DESC;

SELECT p.product_name,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 2) AS net_sales
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.order_status = 'Completed'
GROUP BY p.product_id, p.product_name
ORDER BY net_sales DESC
LIMIT 10;

-- 4. Order status mix
SELECT order_status, COUNT(*) AS order_count,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;

-- 5. Regional sales performance
SELECT o.sales_region, COUNT(DISTINCT o.order_id) AS completed_orders,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 2) AS net_sales
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY o.sales_region
ORDER BY net_sales DESC;

-- 6. Payment method performance
SELECT o.payment_method, COUNT(DISTINCT o.order_id) AS completed_orders,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 2) AS net_sales
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY o.payment_method
ORDER BY net_sales DESC;

-- 7. Customer value and repeat-purchase segmentation
WITH customer_metrics AS (
    SELECT o.customer_id,
           COUNT(DISTINCT o.order_id) AS completed_orders,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)) AS net_sales
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY o.customer_id
)
SELECT customer_id, completed_orders, ROUND(net_sales, 2) AS net_sales,
       CASE WHEN completed_orders = 1 THEN 'One-time'
            WHEN completed_orders BETWEEN 2 AND 5 THEN 'Occasional'
            ELSE 'Frequent' END AS customer_type
FROM customer_metrics
ORDER BY net_sales DESC;

WITH monthly_sales AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)) AS net_sales
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Completed'
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT sales_month, ROUND(net_sales, 2) AS net_sales,
       ROUND(net_sales - LAG(net_sales) OVER (ORDER BY sales_month), 2) AS mom_change,
       ROUND(100 * (net_sales - LAG(net_sales) OVER (ORDER BY sales_month)) /
             NULLIF(LAG(net_sales) OVER (ORDER BY sales_month), 0), 2) AS mom_change_pct
FROM monthly_sales
ORDER BY sales_month;


SELECT CASE WHEN oi.discount_pct = 0 THEN 'No discount'
            WHEN oi.discount_pct <= 0.10 THEN '1-10%'
            WHEN oi.discount_pct <= 0.20 THEN '11-20%'
            ELSE '21-100%' END AS discount_band,
       COUNT(*) AS line_items,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 2) AS net_sales
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY discount_band
ORDER BY MIN(oi.discount_pct);

SELECT customer_id, COUNT(*) AS duplicate_count
FROM raw_customers GROUP BY customer_id HAVING COUNT(*) > 1;

SELECT order_id, COUNT(*) AS duplicate_count
FROM raw_orders GROUP BY order_id HAVING COUNT(*) > 1;

SELECT line_item_id, COUNT(*) AS duplicate_count
FROM raw_order_items GROUP BY line_item_id HAVING COUNT(*) > 1;

SELECT * FROM raw_order_items
WHERE quantity IS NULL OR quantity <= 0
   OR unit_price IS NULL OR unit_price <= 0
   OR discount_pct IS NULL OR discount_pct < 0 OR discount_pct > 1;
