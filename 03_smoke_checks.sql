-- Read-only verification after schema and optional seed.
USE coffee_shop_webapi;
SELECT COUNT(*) AS base_tables FROM information_schema.tables
WHERE table_schema=DATABASE() AND table_type='BASE TABLE';
SELECT COUNT(*) AS views FROM information_schema.views WHERE table_schema=DATABASE();
SELECT COUNT(*) AS foreign_keys FROM information_schema.referential_constraints
WHERE constraint_schema=DATABASE();
SELECT * FROM v_inventory_reconciliation WHERE difference_qty <> 0;
SELECT v.id,v.name,v.price,r.version,COUNT(ri.ingredient_id) AS ingredients
FROM product_variants v JOIN recipes r ON r.active_variant_id=v.id
LEFT JOIN recipe_items ri ON ri.recipe_id=r.id
GROUP BY v.id,v.name,v.price,r.version;
SELECT ingredient_id,base_unit_code,current_stock,ledger_stock
FROM v_inventory_reconciliation ORDER BY ingredient_id;
SELECT * FROM v_order_payment_totals LIMIT 10;
