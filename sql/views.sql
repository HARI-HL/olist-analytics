CREATE VIEW v_monthly_revenue AS
SELECT date_trunc('month', o.order_purchase_timestamp)::date AS month,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.price),2) AS revenue,
       ROUND(SUM(oi.price)/COUNT(DISTINCT o.order_id),2) AS avg_order_value
FROM orders o JOIN order_items oi USING (order_id)
WHERE o.order_status = 'delivered' GROUP BY 1 ORDER BY 1;

CREATE VIEW v_delivery_by_state AS
SELECT c.customer_state AS state, COUNT(*) AS delivered_orders,
       ROUND(AVG(EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_purchase_timestamp))/86400)::numeric,1) AS avg_delivery_days,
       ROUND(100*AVG((o.order_delivered_customer_date > o.order_estimated_delivery_date)::int)::numeric,1) AS pct_late
FROM orders o JOIN customers c USING (customer_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1;

CREATE VIEW v_category_reviews AS
SELECT COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
       COUNT(DISTINCT oi.order_id) AS orders, ROUND(SUM(oi.price),2) AS revenue,
       ROUND(AVG(r.score),2) AS avg_review_score
FROM order_items oi
JOIN orders o USING (order_id)
JOIN products p USING (product_id)
LEFT JOIN category_translation t ON t.product_category_name = p.product_category_name
LEFT JOIN (SELECT order_id, AVG(review_score) AS score FROM order_reviews GROUP BY 1) r USING (order_id)
WHERE o.order_status = 'delivered' GROUP BY 1;
