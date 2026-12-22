-- 1. Row-count reconciliation
SELECT 'source' AS side, COUNT(*) AS rows FROM source_db.sales
UNION ALL
SELECT 'target', COUNT(*) FROM target_db.sales;

-- 2. Duplicate keys in target
SELECT order_id, COUNT(*) AS cnt
FROM target_db.sales
GROUP BY order_id
HAVING COUNT(*) > 1;

-- 3. Mandatory column nulls
SELECT COUNT_IF(order_id IS NULL) AS null_order_id,
       COUNT_IF(order_date IS NULL) AS null_order_date,
       COUNT_IF(amount IS NULL) AS null_amount
FROM target_db.sales;

-- 4. Daily amount variance source vs target
SELECT s.order_date,
       s.total_amount AS source_amount,
       t.total_amount AS target_amount,
       t.total_amount - s.total_amount AS variance
FROM (SELECT order_date, SUM(amount) AS total_amount FROM source_db.sales GROUP BY 1) s
FULL OUTER JOIN (SELECT order_date, SUM(amount) AS total_amount FROM target_db.sales GROUP BY 1) t
  ON s.order_date = t.order_date
WHERE ABS(COALESCE(t.total_amount,0) - COALESCE(s.total_amount,0)) > 0.01;
