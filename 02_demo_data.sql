-- Optional. Execute once after schema initialization.
USE coffee_shop_webapi;
SET time_zone = '+00:00';
START TRANSACTION;
SET @store := (SELECT id FROM stores WHERE code='STORE01');
SET @g := (SELECT id FROM units WHERE code='G');
SET @ml := (SELECT id FROM units WHERE code='ML');
SET @pcs := (SELECT id FROM units WHERE code='PCS');
INSERT INTO users (store_id,username,password_hash,full_name,status)
VALUES (@store,'system-seed','!','Khởi tạo dữ liệu','DISABLED');
SET @seed := LAST_INSERT_ID();

INSERT INTO areas (store_id,name,sort_order) VALUES (@store,'Tầng trệt',1);
SET @ground := LAST_INSERT_ID();
INSERT INTO areas (store_id,name,sort_order) VALUES (@store,'Sân ngoài',2);
SET @yard := LAST_INSERT_ID();
INSERT INTO dining_tables (area_id,code,name,status,seats) VALUES
(@ground,'A01','Bàn A01','ACTIVE',2),(@ground,'A02','Bàn A02','ACTIVE',4),
(@yard,'B01','Bàn B01','ACTIVE',4);
INSERT INTO stations (store_id,code,name) VALUES (@store,'BAR','Quầy pha chế');
SET @bar := LAST_INSERT_ID();
INSERT INTO categories (store_id,name,sort_order) VALUES (@store,'Cà phê',1);
SET @coffee := LAST_INSERT_ID();
INSERT INTO categories (store_id,name,sort_order) VALUES (@store,'Đóng chai',2);
SET @retail := LAST_INSERT_ID();

INSERT INTO products (store_id,category_id,code,name,station_id,description)
VALUES (@store,@coffee,'LATTE','Latte',@bar,'Cà phê espresso và sữa tươi.');
SET @latte := LAST_INSERT_ID();
INSERT INTO products (store_id,category_id,code,name,station_id)
VALUES (@store,@retail,'WATER','Nước suối',@bar);
SET @water := LAST_INSERT_ID();
INSERT INTO product_variants (product_id,name,price) VALUES
(@latte,'M',45000),(@latte,'L',55000),(@water,'500 ml',12000);
SET @m := (SELECT id FROM product_variants WHERE product_id=@latte AND name='M');
SET @l := (SELECT id FROM product_variants WHERE product_id=@latte AND name='L');
SET @bottle := (SELECT id FROM product_variants WHERE product_id=@water);
INSERT INTO modifier_groups (name,min_select,max_select,is_required) VALUES ('Topping',0,2,FALSE);
SET @topping := LAST_INSERT_ID();
INSERT INTO modifier_groups (name,min_select,max_select,is_required) VALUES ('Đường',1,1,TRUE);
SET @sugar := LAST_INSERT_ID();
INSERT INTO modifier_groups (name,min_select,max_select,is_required) VALUES ('Đá',1,1,TRUE);
SET @ice := LAST_INSERT_ID();
INSERT INTO product_modifier_groups VALUES (@latte,@topping),(@latte,@sugar),(@latte,@ice);
INSERT INTO modifier_options (group_id,name,price_delta) VALUES
(@topping,'Trân châu',8000),(@sugar,'Bình thường',0),(@sugar,'Không đường',0),
(@ice,'Bình thường',0),(@ice,'Không đá',0);
SET @pearl_option := (SELECT id FROM modifier_options WHERE group_id=@topping);
SET @no_sugar := (SELECT id FROM modifier_options WHERE group_id=@sugar AND name='Không đường');
SET @no_ice := (SELECT id FROM modifier_options WHERE group_id=@ice AND name='Không đá');
INSERT INTO ingredients (store_id,code,name,base_unit_id,current_stock,reorder_point,kind,average_cost) VALUES
(@store,'BEAN','Cà phê hạt',@g,2000,200,'RAW',220),
(@store,'MILK','Sữa tươi',@ml,6000,1000,'RAW',31),
(@store,'SYRUP','Syrup đường',@ml,3000,300,'RAW',25),
(@store,'ICE','Đá viên',@g,10000,1000,'RAW',4),
(@store,'PEARL_RAW','Trân châu khô',@g,2000,200,'RAW',60),
(@store,'PEARL_READY','Trân châu đã nấu',@g,0,200,'PREPARED',0),
(@store,'WATER500','Nước chai 500 ml',@pcs,48,12,'RETAIL',5500),
(@store,'PREP_WATER','Nước nấu trân châu',@ml,5000,500,'RAW',3);
SET @bean := (SELECT id FROM ingredients WHERE code='BEAN' AND store_id=@store);
SET @milk := (SELECT id FROM ingredients WHERE code='MILK' AND store_id=@store);
SET @syrup := (SELECT id FROM ingredients WHERE code='SYRUP' AND store_id=@store);
SET @ice_stock := (SELECT id FROM ingredients WHERE code='ICE' AND store_id=@store);
SET @pearl_raw := (SELECT id FROM ingredients WHERE code='PEARL_RAW' AND store_id=@store);
SET @pearl_ready := (SELECT id FROM ingredients WHERE code='PEARL_READY' AND store_id=@store);
SET @water_stock := (SELECT id FROM ingredients WHERE code='WATER500' AND store_id=@store);
SET @prep_water := (SELECT id FROM ingredients WHERE code='PREP_WATER' AND store_id=@store);
INSERT INTO inventory_transactions (ingredient_id,transaction_type,quantity_delta,balance_after,source_type,source_id,source_line_id,created_by,cost_per_base,created_at)
SELECT id,'OPENING',current_stock,current_stock,'DEMO',store_id,id,@seed,average_cost,UTC_TIMESTAMP(6)
FROM ingredients WHERE store_id=@store AND current_stock>0;
INSERT INTO ingredient_packages (ingredient_id,name,factor_to_base) VALUES
(@bean,'Túi 500 g',500),(@milk,'Hộp 1 L',1000),(@water_stock,'Thùng 24 chai',24);
INSERT INTO recipes (variant_id,version,effective_from) VALUES
(@m,1,UTC_TIMESTAMP(6)),(@l,1,UTC_TIMESTAMP(6)),(@bottle,1,UTC_TIMESTAMP(6));
SET @rm := (SELECT id FROM recipes WHERE variant_id=@m);
SET @rl := (SELECT id FROM recipes WHERE variant_id=@l);
SET @rw := (SELECT id FROM recipes WHERE variant_id=@bottle);
INSERT INTO recipe_items (recipe_id,ingredient_id,quantity_required) VALUES
(@rm,@bean,18),(@rm,@milk,180),(@rm,@syrup,10),(@rm,@ice_stock,100),
(@rl,@bean,24),(@rl,@milk,250),(@rl,@syrup,15),(@rl,@ice_stock,140),(@rw,@water_stock,1);
INSERT INTO variant_option_ingredients (variant_id,option_id,ingredient_id,quantity_delta) VALUES
(@m,@pearl_option,@pearl_ready,30),(@l,@pearl_option,@pearl_ready,30),
(@m,@no_sugar,@syrup,-10),(@l,@no_sugar,@syrup,-15),
(@m,@no_ice,@ice_stock,-100),(@l,@no_ice,@ice_stock,-140);
INSERT INTO prep_recipes (output_ingredient_id,version,expected_output_qty,is_active) VALUES (@pearl_ready,1,800,TRUE);
SET @prep := LAST_INSERT_ID();
INSERT INTO prep_recipe_items VALUES (@prep,@pearl_raw,500),(@prep,@prep_water,1000);
INSERT INTO suppliers (store_id,code,name) VALUES (@store,'NCC01','Nhà cung cấp mô phỏng');
INSERT INTO delivery_zones (store_id,name,fee) VALUES (@store,'Khu vực giao gần',15000);
INSERT INTO promotions (store_id,code,kind,value,min_subtotal,max_discount,starts_at,ends_at)
VALUES (@store,'CAPHE10','PERCENT',10,50000,20000,UTC_TIMESTAMP(6),UTC_TIMESTAMP(6)+INTERVAL 365 DAY);
COMMIT;
