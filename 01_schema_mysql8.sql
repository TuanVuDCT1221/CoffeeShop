-- Coffee Management System - MySQL 8 schema
-- Web API v2 | MySQL 8.0.16+ | install into a fresh database
-- Purpose: educational project, non-commercial

CREATE DATABASE IF NOT EXISTS coffee_shop_webapi
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE coffee_shop_webapi;

SET NAMES utf8mb4;
SET time_zone = '+00:00';

CREATE TABLE `stores` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `code` VARCHAR(20) NOT NULL,
  `name` VARCHAR(150) NOT NULL,
  `timezone` VARCHAR(50) NOT NULL,
  `is_active` BOOLEAN NOT NULL DEFAULT TRUE,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `users` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `store_id` BIGINT NOT NULL,
  `username` VARCHAR(50) NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `full_name` VARCHAR(120) NOT NULL,
  `status` VARCHAR(20) NOT NULL,
  `row_version` BIGINT NOT NULL DEFAULT 1,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `roles` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `code` VARCHAR(50) NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `permissions` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `code` VARCHAR(100) NOT NULL,
  `name` VARCHAR(150) NOT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `user_roles` (
  `user_id` BIGINT NOT NULL,
  `role_id` BIGINT NOT NULL,
  PRIMARY KEY (`user_id`, `role_id`)
) ENGINE=InnoDB;

CREATE TABLE `role_permissions` (
  `role_id` BIGINT NOT NULL,
  `permission_id` BIGINT NOT NULL,
  PRIMARY KEY (`role_id`, `permission_id`)
) ENGINE=InnoDB;

CREATE TABLE `areas` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `store_id` BIGINT NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `sort_order` INT NOT NULL,
  `is_active` BOOLEAN NOT NULL DEFAULT TRUE,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `dining_tables` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `area_id` BIGINT NOT NULL,
  `code` VARCHAR(20) NOT NULL,
  `name` VARCHAR(80) NOT NULL,
  `status` VARCHAR(20) NOT NULL,
  `row_version` BIGINT NOT NULL DEFAULT 1,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `bank_accounts` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `store_id` BIGINT NOT NULL,
  `bank_name` VARCHAR(100) NOT NULL,
  `account_no` VARCHAR(50) NOT NULL,
  `account_name` VARCHAR(150) NOT NULL,
  `qr_image_path` VARCHAR(500) NOT NULL,
  `is_active` BOOLEAN NOT NULL DEFAULT TRUE,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `categories` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `store_id` BIGINT NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `sort_order` INT NOT NULL,
  `is_active` BOOLEAN NOT NULL DEFAULT TRUE,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `products` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `store_id` BIGINT NOT NULL,
  `category_id` BIGINT NOT NULL,
  `code` VARCHAR(30) NOT NULL,
  `name` VARCHAR(150) NOT NULL,
  `station_id` BIGINT NOT NULL,
  `is_sellable` BOOLEAN NOT NULL DEFAULT TRUE,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `product_variants` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `product_id` BIGINT NOT NULL,
  `name` VARCHAR(50) NOT NULL,
  `price` DECIMAL(18,2) NOT NULL,
  `is_active` BOOLEAN NOT NULL DEFAULT TRUE,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `modifier_groups` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `min_select` INT NOT NULL,
  `max_select` INT NOT NULL,
  `is_required` BOOLEAN NOT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `modifier_options` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `group_id` BIGINT NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `price_delta` DECIMAL(18,2) NOT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `product_modifier_groups` (
  `product_id` BIGINT NOT NULL,
  `group_id` BIGINT NOT NULL,
  PRIMARY KEY (`product_id`, `group_id`)
) ENGINE=InnoDB;

CREATE TABLE `stations` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `store_id` BIGINT NOT NULL,
  `code` VARCHAR(30) NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `orders` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `store_id` BIGINT NOT NULL,
  `table_id` BIGINT NULL,
  `shift_id` BIGINT NOT NULL,
  `order_no` VARCHAR(30) NOT NULL,
  `order_type` VARCHAR(20) NOT NULL,
  `status` VARCHAR(20) NOT NULL,
  `subtotal` DECIMAL(18,2) NOT NULL,
  `discount_total` DECIMAL(18,2) NOT NULL,
  `grand_total` DECIMAL(18,2) NOT NULL,
  `row_version` BIGINT NOT NULL DEFAULT 1,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `order_items` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `order_id` BIGINT NOT NULL,
  `variant_id` BIGINT NOT NULL,
  `product_name` VARCHAR(150) NOT NULL,
  `variant_name` VARCHAR(50) NOT NULL,
  `unit_price` DECIMAL(18,2) NOT NULL,
  `quantity` DECIMAL(12,3) NOT NULL,
  `status` VARCHAR(20) NOT NULL,
  `split_from_item_id` BIGINT NULL,
  `note` VARCHAR(500) NOT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `order_item_modifiers` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `order_item_id` BIGINT NOT NULL,
  `option_id` BIGINT NULL,
  `option_name` VARCHAR(100) NOT NULL,
  `price_delta` DECIMAL(18,2) NOT NULL,
  `quantity` DECIMAL(12,3) NOT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `discounts` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `order_id` BIGINT NOT NULL,
  `order_item_id` BIGINT NULL,
  `discount_type` VARCHAR(20) NOT NULL,
  `value` DECIMAL(18,2) NOT NULL,
  `amount` DECIMAL(18,2) NOT NULL,
  `reason` VARCHAR(300) NOT NULL,
  `approved_by` BIGINT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `payments` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `order_id` BIGINT NOT NULL,
  `shift_id` BIGINT NOT NULL,
  `method` VARCHAR(20) NOT NULL,
  `amount` DECIMAL(18,2) NOT NULL,
  `status` VARCHAR(20) NOT NULL,
  `bank_account_id` BIGINT NULL,
  `confirmed_by` BIGINT NULL,
  `idempotency_key` VARCHAR(64) NOT NULL,
  `paid_at` DATETIME(6) NOT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `kitchen_tickets` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `order_id` BIGINT NOT NULL,
  `station_id` BIGINT NOT NULL,
  `ticket_no` VARCHAR(30) NOT NULL,
  `status` VARCHAR(20) NOT NULL,
  `idempotency_key` VARCHAR(64) NOT NULL,
  `sent_at` DATETIME(6) NOT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `kitchen_ticket_items` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `ticket_id` BIGINT NOT NULL,
  `order_item_id` BIGINT NOT NULL,
  `quantity` DECIMAL(12,3) NOT NULL,
  `status` VARCHAR(20) NOT NULL,
  `inventory_issued` BOOLEAN NOT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `units` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `code` VARCHAR(20) NOT NULL,
  `name` VARCHAR(50) NOT NULL,
  `unit_type` VARCHAR(30) NOT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `ingredients` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `store_id` BIGINT NOT NULL,
  `code` VARCHAR(30) NOT NULL,
  `name` VARCHAR(150) NOT NULL,
  `base_unit_id` BIGINT NOT NULL,
  `current_stock` DECIMAL(18,3) NOT NULL,
  `reorder_point` DECIMAL(18,3) NOT NULL,
  `row_version` BIGINT NOT NULL DEFAULT 1,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `unit_conversions` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `from_unit_id` BIGINT NOT NULL,
  `to_unit_id` BIGINT NOT NULL,
  `factor` DECIMAL(18,6) NOT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `recipes` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `variant_id` BIGINT NOT NULL,
  `version` INT NOT NULL,
  `is_active` BOOLEAN NOT NULL DEFAULT TRUE,
  `effective_from` DATETIME(6) NOT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `recipe_items` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `recipe_id` BIGINT NOT NULL,
  `ingredient_id` BIGINT NOT NULL,
  `quantity_required` DECIMAL(18,3) NOT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `stock_receipts` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `store_id` BIGINT NOT NULL,
  `receipt_no` VARCHAR(30) NOT NULL,
  `status` VARCHAR(20) NOT NULL,
  `received_by` BIGINT NOT NULL,
  `received_at` DATETIME(6) NOT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `stock_receipt_items` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `receipt_id` BIGINT NOT NULL,
  `ingredient_id` BIGINT NOT NULL,
  `quantity` DECIMAL(18,3) NOT NULL,
  `unit_cost` DECIMAL(18,2) NOT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `stock_counts` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `store_id` BIGINT NOT NULL,
  `count_no` VARCHAR(30) NOT NULL,
  `status` VARCHAR(20) NOT NULL,
  `counted_by` BIGINT NOT NULL,
  `approved_by` BIGINT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `stock_count_items` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `stock_count_id` BIGINT NOT NULL,
  `ingredient_id` BIGINT NOT NULL,
  `system_qty` DECIMAL(18,3) NOT NULL,
  `actual_qty` DECIMAL(18,3) NOT NULL,
  `difference_qty` DECIMAL(18,3) NOT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `inventory_transactions` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `ingredient_id` BIGINT NOT NULL,
  `transaction_type` VARCHAR(30) NOT NULL,
  `quantity_delta` DECIMAL(18,3) NOT NULL,
  `balance_after` DECIMAL(18,3) NOT NULL,
  `source_type` VARCHAR(40) NOT NULL,
  `source_id` BIGINT NOT NULL,
  `source_line_id` BIGINT NOT NULL,
  `created_by` BIGINT NOT NULL,
  `created_at` DATETIME(6) NOT NULL,
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `shifts` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `store_id` BIGINT NOT NULL,
  `opened_by` BIGINT NOT NULL,
  `closed_by` BIGINT NULL,
  `opening_cash` DECIMAL(18,2) NOT NULL,
  `expected_cash` DECIMAL(18,2) NOT NULL,
  `actual_cash` DECIMAL(18,2) NOT NULL,
  `difference_cash` DECIMAL(18,2) NOT NULL,
  `status` VARCHAR(20) NOT NULL,
  `opened_at` DATETIME(6) NOT NULL,
  `closed_at` DATETIME(6) NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `cash_movements` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `shift_id` BIGINT NOT NULL,
  `movement_type` VARCHAR(20) NOT NULL,
  `amount` DECIMAL(18,2) NOT NULL,
  `reason` VARCHAR(300) NOT NULL,
  `created_by` BIGINT NOT NULL,
  `created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `audit_logs` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `store_id` BIGINT NOT NULL,
  `user_id` BIGINT NULL,
  `action` VARCHAR(100) NOT NULL,
  `entity_type` VARCHAR(100) NOT NULL,
  `entity_id` VARCHAR(64) NOT NULL,
  `reason` VARCHAR(300) NOT NULL,
  `before_json` JSON NOT NULL,
  `after_json` JSON NOT NULL,
  `correlation_id` VARCHAR(64) NOT NULL,
  `created_at` DATETIME(6) NOT NULL,
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

CREATE TABLE `outbox_messages` (
  `id` CHAR(36) NOT NULL,
  `event_type` VARCHAR(150) NOT NULL,
  `payload_json` JSON NOT NULL,
  `occurred_at` DATETIME(6) NOT NULL,
  `processed_at` DATETIME(6) NULL,
  `retry_count` INT NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

ALTER TABLE `users` ADD CONSTRAINT `fk_users_store_id` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`);
ALTER TABLE `user_roles` ADD CONSTRAINT `fk_user_roles_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON UPDATE RESTRICT ON DELETE CASCADE;
ALTER TABLE `user_roles` ADD CONSTRAINT `fk_user_roles_role_id` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON UPDATE RESTRICT ON DELETE CASCADE;
ALTER TABLE `role_permissions` ADD CONSTRAINT `fk_role_permissions_role_id` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON UPDATE RESTRICT ON DELETE CASCADE;
ALTER TABLE `role_permissions` ADD CONSTRAINT `fk_role_permissions_permission_id` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON UPDATE RESTRICT ON DELETE CASCADE;
ALTER TABLE `areas` ADD CONSTRAINT `fk_areas_store_id` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`);
ALTER TABLE `dining_tables` ADD CONSTRAINT `fk_dining_tables_area_id` FOREIGN KEY (`area_id`) REFERENCES `areas` (`id`);
ALTER TABLE `bank_accounts` ADD CONSTRAINT `fk_bank_accounts_store_id` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`);
ALTER TABLE `categories` ADD CONSTRAINT `fk_categories_store_id` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`);
ALTER TABLE `products` ADD CONSTRAINT `fk_products_store_id` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`);
ALTER TABLE `products` ADD CONSTRAINT `fk_products_category_id` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`);
ALTER TABLE `products` ADD CONSTRAINT `fk_products_station_id` FOREIGN KEY (`station_id`) REFERENCES `stations` (`id`);
ALTER TABLE `product_variants` ADD CONSTRAINT `fk_product_variants_product_id` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`);
ALTER TABLE `modifier_options` ADD CONSTRAINT `fk_modifier_options_group_id` FOREIGN KEY (`group_id`) REFERENCES `modifier_groups` (`id`);
ALTER TABLE `product_modifier_groups` ADD CONSTRAINT `fk_product_modifier_groups_product_id` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON UPDATE RESTRICT ON DELETE CASCADE;
ALTER TABLE `product_modifier_groups` ADD CONSTRAINT `fk_product_modifier_groups_group_id` FOREIGN KEY (`group_id`) REFERENCES `modifier_groups` (`id`) ON UPDATE RESTRICT ON DELETE CASCADE;
ALTER TABLE `stations` ADD CONSTRAINT `fk_stations_store_id` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`);
ALTER TABLE `orders` ADD CONSTRAINT `fk_orders_store_id` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`);
ALTER TABLE `orders` ADD CONSTRAINT `fk_orders_table_id` FOREIGN KEY (`table_id`) REFERENCES `dining_tables` (`id`);
ALTER TABLE `orders` ADD CONSTRAINT `fk_orders_shift_id` FOREIGN KEY (`shift_id`) REFERENCES `shifts` (`id`);
ALTER TABLE `order_items` ADD CONSTRAINT `fk_order_items_order_id` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`);
ALTER TABLE `order_items` ADD CONSTRAINT `fk_order_items_variant_id` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`id`);
ALTER TABLE `order_item_modifiers` ADD CONSTRAINT `fk_order_item_modifiers_order_item_id` FOREIGN KEY (`order_item_id`) REFERENCES `order_items` (`id`) ON UPDATE RESTRICT ON DELETE CASCADE;
ALTER TABLE `order_item_modifiers` ADD CONSTRAINT `fk_order_item_modifiers_option_id` FOREIGN KEY (`option_id`) REFERENCES `modifier_options` (`id`) ON UPDATE RESTRICT ON DELETE CASCADE;
ALTER TABLE `discounts` ADD CONSTRAINT `fk_discounts_order_id` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`);
ALTER TABLE `discounts` ADD CONSTRAINT `fk_discounts_order_item_id` FOREIGN KEY (`order_item_id`) REFERENCES `order_items` (`id`);
ALTER TABLE `discounts` ADD CONSTRAINT `fk_discounts_approved_by` FOREIGN KEY (`approved_by`) REFERENCES `users` (`id`);
ALTER TABLE `payments` ADD CONSTRAINT `fk_payments_order_id` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`);
ALTER TABLE `payments` ADD CONSTRAINT `fk_payments_shift_id` FOREIGN KEY (`shift_id`) REFERENCES `shifts` (`id`);
ALTER TABLE `payments` ADD CONSTRAINT `fk_payments_bank_account_id` FOREIGN KEY (`bank_account_id`) REFERENCES `bank_accounts` (`id`);
ALTER TABLE `payments` ADD CONSTRAINT `fk_payments_confirmed_by` FOREIGN KEY (`confirmed_by`) REFERENCES `users` (`id`);
ALTER TABLE `kitchen_tickets` ADD CONSTRAINT `fk_kitchen_tickets_order_id` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`);
ALTER TABLE `kitchen_tickets` ADD CONSTRAINT `fk_kitchen_tickets_station_id` FOREIGN KEY (`station_id`) REFERENCES `stations` (`id`);
ALTER TABLE `kitchen_ticket_items` ADD CONSTRAINT `fk_kitchen_ticket_items_ticket_id` FOREIGN KEY (`ticket_id`) REFERENCES `kitchen_tickets` (`id`);
ALTER TABLE `kitchen_ticket_items` ADD CONSTRAINT `fk_kitchen_ticket_items_order_item_id` FOREIGN KEY (`order_item_id`) REFERENCES `order_items` (`id`);
ALTER TABLE `ingredients` ADD CONSTRAINT `fk_ingredients_store_id` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`);
ALTER TABLE `ingredients` ADD CONSTRAINT `fk_ingredients_base_unit_id` FOREIGN KEY (`base_unit_id`) REFERENCES `units` (`id`);
ALTER TABLE `unit_conversions` ADD CONSTRAINT `fk_unit_conversions_from_unit_id` FOREIGN KEY (`from_unit_id`) REFERENCES `units` (`id`);
ALTER TABLE `unit_conversions` ADD CONSTRAINT `fk_unit_conversions_to_unit_id` FOREIGN KEY (`to_unit_id`) REFERENCES `units` (`id`);
ALTER TABLE `recipes` ADD CONSTRAINT `fk_recipes_variant_id` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`id`);
ALTER TABLE `recipe_items` ADD CONSTRAINT `fk_recipe_items_recipe_id` FOREIGN KEY (`recipe_id`) REFERENCES `recipes` (`id`) ON UPDATE RESTRICT ON DELETE CASCADE;
ALTER TABLE `recipe_items` ADD CONSTRAINT `fk_recipe_items_ingredient_id` FOREIGN KEY (`ingredient_id`) REFERENCES `ingredients` (`id`) ON UPDATE RESTRICT ON DELETE CASCADE;
ALTER TABLE `stock_receipts` ADD CONSTRAINT `fk_stock_receipts_store_id` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`);
ALTER TABLE `stock_receipts` ADD CONSTRAINT `fk_stock_receipts_received_by` FOREIGN KEY (`received_by`) REFERENCES `users` (`id`);
ALTER TABLE `stock_receipt_items` ADD CONSTRAINT `fk_stock_receipt_items_receipt_id` FOREIGN KEY (`receipt_id`) REFERENCES `stock_receipts` (`id`);
ALTER TABLE `stock_receipt_items` ADD CONSTRAINT `fk_stock_receipt_items_ingredient_id` FOREIGN KEY (`ingredient_id`) REFERENCES `ingredients` (`id`);
ALTER TABLE `stock_counts` ADD CONSTRAINT `fk_stock_counts_store_id` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`);
ALTER TABLE `stock_counts` ADD CONSTRAINT `fk_stock_counts_counted_by` FOREIGN KEY (`counted_by`) REFERENCES `users` (`id`);
ALTER TABLE `stock_counts` ADD CONSTRAINT `fk_stock_counts_approved_by` FOREIGN KEY (`approved_by`) REFERENCES `users` (`id`);
ALTER TABLE `stock_count_items` ADD CONSTRAINT `fk_stock_count_items_stock_count_id` FOREIGN KEY (`stock_count_id`) REFERENCES `stock_counts` (`id`);
ALTER TABLE `stock_count_items` ADD CONSTRAINT `fk_stock_count_items_ingredient_id` FOREIGN KEY (`ingredient_id`) REFERENCES `ingredients` (`id`);
ALTER TABLE `inventory_transactions` ADD CONSTRAINT `fk_inventory_transactions_ingredient_id` FOREIGN KEY (`ingredient_id`) REFERENCES `ingredients` (`id`);
ALTER TABLE `inventory_transactions` ADD CONSTRAINT `fk_inventory_transactions_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`);
ALTER TABLE `shifts` ADD CONSTRAINT `fk_shifts_store_id` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`);
ALTER TABLE `shifts` ADD CONSTRAINT `fk_shifts_opened_by` FOREIGN KEY (`opened_by`) REFERENCES `users` (`id`);
ALTER TABLE `shifts` ADD CONSTRAINT `fk_shifts_closed_by` FOREIGN KEY (`closed_by`) REFERENCES `users` (`id`);
ALTER TABLE `cash_movements` ADD CONSTRAINT `fk_cash_movements_shift_id` FOREIGN KEY (`shift_id`) REFERENCES `shifts` (`id`);
ALTER TABLE `cash_movements` ADD CONSTRAINT `fk_cash_movements_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`);
ALTER TABLE `audit_logs` ADD CONSTRAINT `fk_audit_logs_store_id` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`);
ALTER TABLE `audit_logs` ADD CONSTRAINT `fk_audit_logs_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);
ALTER TABLE `stores` ADD CONSTRAINT `uq_stores_code` UNIQUE (`code`);
ALTER TABLE `users` ADD CONSTRAINT `uq_users_store_username` UNIQUE (`store_id`, `username`);
ALTER TABLE `roles` ADD CONSTRAINT `uq_roles_code` UNIQUE (`code`);
ALTER TABLE `permissions` ADD CONSTRAINT `uq_permissions_code` UNIQUE (`code`);
ALTER TABLE `dining_tables` ADD CONSTRAINT `uq_tables_area_code` UNIQUE (`area_id`, `code`);
ALTER TABLE `stations` ADD CONSTRAINT `uq_stations_store_code` UNIQUE (`store_id`, `code`);
ALTER TABLE `categories` ADD CONSTRAINT `uq_categories_store_name` UNIQUE (`store_id`, `name`);
ALTER TABLE `products` ADD CONSTRAINT `uq_products_store_code` UNIQUE (`store_id`, `code`);
ALTER TABLE `product_variants` ADD CONSTRAINT `uq_variants_product_name` UNIQUE (`product_id`, `name`);
ALTER TABLE `units` ADD CONSTRAINT `uq_units_code` UNIQUE (`code`);
ALTER TABLE `orders` ADD CONSTRAINT `uq_orders_store_no` UNIQUE (`store_id`, `order_no`);
ALTER TABLE `payments` ADD CONSTRAINT `uq_payments_idempotency` UNIQUE (`idempotency_key`);
ALTER TABLE `kitchen_tickets` ADD CONSTRAINT `uq_kitchen_idempotency` UNIQUE (`idempotency_key`);
ALTER TABLE `ingredients` ADD CONSTRAINT `uq_ingredients_store_code` UNIQUE (`store_id`, `code`);
ALTER TABLE `recipes` ADD CONSTRAINT `uq_recipes_variant_version` UNIQUE (`variant_id`, `version`);
ALTER TABLE `stock_receipts` ADD CONSTRAINT `uq_receipts_store_no` UNIQUE (`store_id`, `receipt_no`);
ALTER TABLE `stock_counts` ADD CONSTRAINT `uq_counts_store_no` UNIQUE (`store_id`, `count_no`);
ALTER TABLE `inventory_transactions` ADD CONSTRAINT `uq_inventory_source` UNIQUE (`ingredient_id`, `source_type`, `source_id`, `source_line_id`);
CREATE INDEX `ix_bank_accounts_active` ON `bank_accounts` (`store_id`, `is_active`);
CREATE INDEX `ix_orders_status_date` ON `orders` (`store_id`, `status`, `created_at`);
CREATE INDEX `ix_order_items_order_status` ON `order_items` (`order_id`, `status`);
CREATE INDEX `ix_kitchen_station_status` ON `kitchen_tickets` (`station_id`, `status`, `sent_at`);
CREATE INDEX `ix_inventory_ingredient_date` ON `inventory_transactions` (`ingredient_id`, `created_at`);
CREATE INDEX `ix_shifts_store_status` ON `shifts` (`store_id`, `status`, `opened_at`);
CREATE INDEX `ix_audit_entity_date` ON `audit_logs` (`store_id`, `entity_type`, `entity_id`, `created_at`);
CREATE INDEX `ix_outbox_pending` ON `outbox_messages` (`processed_at`, `occurred_at`);



-- Seed data tối thiểu
INSERT INTO `stores` (`code`,`name`,`timezone`,`is_active`) VALUES ('STORE01','Quán cà phê mô phỏng','Asia/Ho_Chi_Minh',TRUE);
INSERT INTO `roles` (`code`,`name`) VALUES ('ADMIN','Quản trị'),('MANAGER','Quản lý'),('CASHIER','Thu ngân'),('STAFF','Phục vụ'),('BARTENDER','Pha chế');
INSERT INTO `units` (`code`,`name`,`unit_type`) VALUES ('G','Gram','MASS'),('ML','Milliliter','VOLUME'),('PCS','Cái','COUNT');

-- Customer, checkout and fulfillment.
CREATE TABLE customers (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  email VARCHAR(254) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  full_name VARCHAR(120) NOT NULL,
  phone VARCHAR(25) NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB;
CREATE TABLE customer_addresses (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  customer_id BIGINT NOT NULL,
  recipient_name VARCHAR(120) NOT NULL,
  phone VARCHAR(25) NOT NULL,
  address_text VARCHAR(500) NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES customers(id)
) ENGINE=InnoDB;
CREATE TABLE carts (
  customer_id BIGINT PRIMARY KEY,
  row_version BIGINT NOT NULL DEFAULT 1,
  updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  FOREIGN KEY (customer_id) REFERENCES customers(id)
) ENGINE=InnoDB;
CREATE TABLE cart_items (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  customer_id BIGINT NOT NULL,
  variant_id BIGINT NOT NULL,
  quantity INT NOT NULL CHECK (quantity BETWEEN 1 AND 99),
  note VARCHAR(500) NOT NULL DEFAULT '',
  FOREIGN KEY (customer_id) REFERENCES carts(customer_id) ON DELETE CASCADE,
  FOREIGN KEY (variant_id) REFERENCES product_variants(id)
) ENGINE=InnoDB;
CREATE TABLE cart_item_options (
  cart_item_id BIGINT NOT NULL,
  option_id BIGINT NOT NULL,
  quantity INT NOT NULL CHECK (quantity BETWEEN 1 AND 10),
  PRIMARY KEY (cart_item_id, option_id),
  FOREIGN KEY (cart_item_id) REFERENCES cart_items(id) ON DELETE CASCADE,
  FOREIGN KEY (option_id) REFERENCES modifier_options(id)
) ENGINE=InnoDB;
CREATE TABLE promotions (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  store_id BIGINT NOT NULL,
  code VARCHAR(32) NOT NULL,
  kind VARCHAR(8) NOT NULL CHECK (kind IN ('FIXED','PERCENT')),
  value DECIMAL(18,2) NOT NULL CHECK (value > 0),
  min_subtotal DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (min_subtotal >= 0),
  max_discount DECIMAL(18,2) NULL CHECK (max_discount > 0),
  starts_at DATETIME(6) NOT NULL,
  ends_at DATETIME(6) NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  CHECK (ends_at > starts_at),
  CHECK (kind <> 'PERCENT' OR value <= 100),
  UNIQUE (store_id, code),
  FOREIGN KEY (store_id) REFERENCES stores(id)
) ENGINE=InnoDB;
CREATE TABLE delivery_zones (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  store_id BIGINT NOT NULL,
  name VARCHAR(120) NOT NULL,
  fee DECIMAL(18,2) NOT NULL CHECK (fee >= 0),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  UNIQUE (store_id, name),
  FOREIGN KEY (store_id) REFERENCES stores(id)
) ENGINE=InnoDB;
ALTER TABLE stores ADD COLUMN is_online_open BOOLEAN NOT NULL DEFAULT TRUE;
ALTER TABLE products ADD COLUMN description VARCHAR(1000) NULL,
  ADD COLUMN image_path VARCHAR(500) NULL, ADD COLUMN is_online_visible BOOLEAN NOT NULL DEFAULT TRUE;
ALTER TABLE modifier_options ADD COLUMN is_active BOOLEAN NOT NULL DEFAULT TRUE,
  ADD CONSTRAINT ck_option_price CHECK (price_delta >= 0);
ALTER TABLE modifier_groups ADD CONSTRAINT ck_modifier_cardinality
  CHECK (min_select >= 0 AND max_select >= min_select AND (is_required = (min_select > 0)));
ALTER TABLE product_variants ADD CONSTRAINT ck_variant_price CHECK (price >= 0);
ALTER TABLE orders DROP FOREIGN KEY fk_orders_shift_id;
ALTER TABLE orders MODIFY shift_id BIGINT NULL,
  ADD CONSTRAINT fk_orders_shift_id FOREIGN KEY (shift_id) REFERENCES shifts(id),
  ADD COLUMN customer_id BIGINT NULL,
  ADD COLUMN channel VARCHAR(8) NOT NULL DEFAULT 'POS',
  ADD COLUMN created_by BIGINT NULL,
  ADD COLUMN confirmed_by BIGINT NULL,
  ADD COLUMN confirmed_at DATETIME(6) NULL,
  ADD COLUMN completed_at DATETIME(6) NULL,
  ADD COLUMN decision_reason VARCHAR(300) NULL,
  ADD COLUMN expires_at DATETIME(6) NULL,
  ADD COLUMN active_table_id BIGINT GENERATED ALWAYS AS
    (CASE WHEN table_id IS NOT NULL AND status IN ('OPEN','READY') THEN table_id ELSE NULL END) STORED,
  ADD UNIQUE KEY uq_order_active_table (active_table_id),
  ADD KEY ix_online_queue (store_id, channel, status, created_at),
  ADD KEY ix_customer_orders (customer_id, created_at),
  ADD FOREIGN KEY (customer_id) REFERENCES customers(id),
  ADD FOREIGN KEY (created_by) REFERENCES users(id),
  ADD FOREIGN KEY (confirmed_by) REFERENCES users(id),
  ADD CONSTRAINT ck_order_type CHECK (order_type IN ('DINE_IN','TAKEAWAY','PICKUP','DELIVERY')),
  ADD CONSTRAINT ck_order_channel CHECK (
    (channel = 'POS' AND order_type IN ('DINE_IN','TAKEAWAY') AND customer_id IS NULL
      AND shift_id IS NOT NULL AND created_by IS NOT NULL AND (order_type = 'DINE_IN') = (table_id IS NOT NULL))
    OR (channel = 'ONLINE' AND order_type IN ('PICKUP','DELIVERY') AND customer_id IS NOT NULL AND table_id IS NULL)),
  ADD CONSTRAINT ck_order_status CHECK (status IN
    ('OPEN','PENDING','READY','OUT_FOR_DELIVERY','DELIVERY_FAILED','COMPLETED','REJECTED','CANCELLED','EXPIRED')),
  ADD CONSTRAINT ck_order_totals CHECK (subtotal >= 0 AND discount_total BETWEEN 0 AND subtotal AND grand_total >= 0);
CREATE TABLE online_order_details (
  order_id BIGINT PRIMARY KEY,
  recipient_name VARCHAR(120) NOT NULL,
  phone VARCHAR(25) NOT NULL,
  address_snapshot VARCHAR(500) NULL,
  zone_id BIGINT NULL,
  delivery_fee DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (delivery_fee >= 0),
  preferred_payment VARCHAR(10) NOT NULL CHECK (preferred_payment IN ('CASH','QR')),
  preferred_bank_account_id BIGINT NULL,
  requested_at DATETIME(6) NULL,
  courier_name VARCHAR(120) NULL,
  tracking_code VARCHAR(120) NULL,
  CHECK ((preferred_payment = 'QR') = (preferred_bank_account_id IS NOT NULL)),
  FOREIGN KEY (order_id) REFERENCES orders(id),
  FOREIGN KEY (zone_id) REFERENCES delivery_zones(id),
  FOREIGN KEY (preferred_bank_account_id) REFERENCES bank_accounts(id)
) ENGINE=InnoDB;
CREATE TABLE order_status_history (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  order_id BIGINT NOT NULL,
  from_status VARCHAR(20) NULL,
  to_status VARCHAR(20) NOT NULL,
  staff_id BIGINT NULL,
  reason VARCHAR(300) NULL,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  INDEX ix_history_order (order_id,id),
  FOREIGN KEY (order_id) REFERENCES orders(id),
  FOREIGN KEY (staff_id) REFERENCES users(id)
) ENGINE=InnoDB;
ALTER TABLE discounts ADD COLUMN promotion_id BIGINT NULL,
  ADD FOREIGN KEY (promotion_id) REFERENCES promotions(id);

-- Bill allocations are separate from preparation to avoid issuing stock twice.
ALTER TABLE order_items MODIFY quantity INT NOT NULL,
  ADD COLUMN voided_quantity INT NOT NULL DEFAULT 0,
  ADD CONSTRAINT ck_item_qty CHECK (quantity > 0 AND voided_quantity BETWEEN 0 AND quantity),
  ADD CONSTRAINT ck_item_price CHECK (unit_price >= 0);
ALTER TABLE order_item_modifiers DROP FOREIGN KEY fk_order_item_modifiers_option_id;
ALTER TABLE order_item_modifiers MODIFY quantity INT NOT NULL, MODIFY option_id BIGINT NOT NULL,
  ADD FOREIGN KEY (option_id) REFERENCES modifier_options(id),
  ADD UNIQUE (order_item_id, option_id),
  ADD CONSTRAINT ck_item_option_qty CHECK (quantity > 0 AND price_delta >= 0);
CREATE TABLE bills (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  order_id BIGINT NOT NULL,
  bill_no VARCHAR(40) NOT NULL UNIQUE,
  status VARCHAR(12) NOT NULL CHECK (status IN ('OPEN','PAID','CANCELLED')),
  subtotal DECIMAL(18,2) NOT NULL CHECK (subtotal >= 0),
  discount_amount DECIMAL(18,2) NOT NULL CHECK (discount_amount >= 0),
  delivery_fee DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (delivery_fee >= 0),
  total DECIMAL(18,2) AS (subtotal - discount_amount + delivery_fee) STORED,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  CHECK (discount_amount <= subtotal),
  UNIQUE (order_id,id),
  FOREIGN KEY (order_id) REFERENCES orders(id)
) ENGINE=InnoDB;
CREATE TABLE bill_items (
  bill_id BIGINT NOT NULL,
  order_item_id BIGINT NOT NULL,
  quantity INT NOT NULL CHECK (quantity > 0),
  PRIMARY KEY (bill_id,order_item_id),
  FOREIGN KEY (bill_id) REFERENCES bills(id),
  FOREIGN KEY (order_item_id) REFERENCES order_items(id)
) ENGINE=InnoDB;
ALTER TABLE payments ADD COLUMN bill_id BIGINT NOT NULL,
  MODIFY paid_at DATETIME(6) NULL,
  ADD COLUMN bank_reference VARCHAR(100) NULL,
  ADD COLUMN bank_account_snapshot JSON NULL,
  ADD COLUMN received_cash DECIMAL(18,2) NULL,
  ADD UNIQUE KEY uq_bank_transaction (bank_account_id,bank_reference),
  ADD FOREIGN KEY (order_id,bill_id) REFERENCES bills(order_id,id),
  ADD CONSTRAINT ck_payment_method CHECK (method IN ('CASH','QR')),
  ADD CONSTRAINT ck_payment_status CHECK (status IN ('PENDING','CONFIRMED','FAILED','CANCELLED')),
  ADD CONSTRAINT ck_payment_amount CHECK (amount > 0 AND (received_cash IS NULL OR received_cash >= amount)),
  ADD CONSTRAINT ck_payment_confirmed CHECK (status <> 'CONFIRMED' OR
    (paid_at IS NOT NULL AND confirmed_by IS NOT NULL AND
      ((method = 'QR' AND bank_account_id IS NOT NULL AND bank_reference IS NOT NULL) OR method = 'CASH')));
CREATE TABLE refunds (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  payment_id BIGINT NOT NULL,
  shift_id BIGINT NOT NULL,
  amount DECIMAL(18,2) NOT NULL CHECK (amount > 0),
  reason VARCHAR(300) NOT NULL,
  approved_by BIGINT NOT NULL,
  bank_reference VARCHAR(100) NULL,
  idempotency_key VARCHAR(64) NOT NULL UNIQUE,
  refunded_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  FOREIGN KEY (payment_id) REFERENCES payments(id),
  FOREIGN KEY (shift_id) REFERENCES shifts(id),
  FOREIGN KEY (approved_by) REFERENCES users(id)
) ENGINE=InnoDB;
ALTER TABLE kitchen_ticket_items MODIFY quantity INT NOT NULL,
  ADD COLUMN voided_quantity INT NOT NULL DEFAULT 0,
  ADD COLUMN recipe_id BIGINT NULL,
  ADD CONSTRAINT ck_ticket_item_qty CHECK (quantity > 0 AND voided_quantity BETWEEN 0 AND quantity),
  ADD FOREIGN KEY (recipe_id) REFERENCES recipes(id);
ALTER TABLE kitchen_tickets ADD UNIQUE KEY uq_ticket_no (ticket_no);
ALTER TABLE dining_tables ADD COLUMN seats INT NOT NULL DEFAULT 4 CHECK (seats > 0),
  ADD CONSTRAINT ck_table_status CHECK (status IN ('ACTIVE','INACTIVE'));
ALTER TABLE shifts ADD COLUMN active_store_id BIGINT GENERATED ALWAYS AS
  (CASE WHEN status = 'OPEN' THEN store_id ELSE NULL END) STORED,
  ADD UNIQUE KEY uq_open_shift (active_store_id),
  ADD CONSTRAINT ck_shift_status CHECK (status IN ('OPEN','CLOSED'));
CREATE TABLE idempotency_records (
  scope VARCHAR(120) NOT NULL,
  request_key VARCHAR(64) NOT NULL,
  request_hash BINARY(32) NOT NULL,
  response_status SMALLINT NOT NULL,
  response_body JSON NOT NULL,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (scope, request_key)
) ENGINE=InnoDB;
ALTER TABLE outbox_messages ADD COLUMN next_attempt_at DATETIME(6) NULL,
  ADD COLUMN last_error VARCHAR(500) NULL,
  ADD KEY ix_outbox_schedule (processed_at,next_attempt_at,occurred_at);

-- Stock: canonical units, purchase packaging, recipe quantities, batch output and append-only ledger.
CREATE TABLE suppliers (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  store_id BIGINT NOT NULL,
  code VARCHAR(30) NOT NULL,
  name VARCHAR(150) NOT NULL,
  phone VARCHAR(25) NULL,
  email VARCHAR(254) NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  UNIQUE (store_id,code),
  FOREIGN KEY (store_id) REFERENCES stores(id)
) ENGINE=InnoDB;
ALTER TABLE ingredients ADD COLUMN kind VARCHAR(16) NOT NULL DEFAULT 'RAW'
  CHECK (kind IN ('RAW','PREPARED','PACKAGING','RETAIL')),
  ADD COLUMN average_cost DECIMAL(20,6) NOT NULL DEFAULT 0 CHECK (average_cost >= 0),
  ADD COLUMN is_active BOOLEAN NOT NULL DEFAULT TRUE,
  ADD CONSTRAINT ck_stock_positive CHECK (current_stock >= 0 AND reorder_point >= 0);
ALTER TABLE unit_conversions ADD UNIQUE (from_unit_id,to_unit_id),
  ADD CONSTRAINT ck_unit_factor CHECK (factor > 0 AND from_unit_id <> to_unit_id);
CREATE TABLE ingredient_packages (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  ingredient_id BIGINT NOT NULL,
  name VARCHAR(80) NOT NULL,
  factor_to_base DECIMAL(18,6) NOT NULL CHECK (factor_to_base > 0),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  UNIQUE (ingredient_id,name),
  FOREIGN KEY (ingredient_id) REFERENCES ingredients(id)
) ENGINE=InnoDB;
ALTER TABLE recipes ADD COLUMN output_qty DECIMAL(18,3) NOT NULL DEFAULT 1
  CHECK (output_qty = 1),
  ADD COLUMN active_variant_id BIGINT GENERATED ALWAYS AS
    (CASE WHEN is_active THEN variant_id ELSE NULL END) STORED,
  ADD UNIQUE KEY uq_active_recipe (active_variant_id);
ALTER TABLE recipe_items ADD UNIQUE (recipe_id,ingredient_id),
  ADD CONSTRAINT ck_recipe_qty CHECK (quantity_required > 0);
CREATE TABLE variant_option_ingredients (
  variant_id BIGINT NOT NULL,
  option_id BIGINT NOT NULL,
  ingredient_id BIGINT NOT NULL,
  quantity_delta DECIMAL(18,3) NOT NULL CHECK (quantity_delta <> 0),
  PRIMARY KEY (variant_id,option_id,ingredient_id),
  FOREIGN KEY (variant_id) REFERENCES product_variants(id),
  FOREIGN KEY (option_id) REFERENCES modifier_options(id),
  FOREIGN KEY (ingredient_id) REFERENCES ingredients(id)
) ENGINE=InnoDB;
ALTER TABLE stock_receipts ADD COLUMN supplier_id BIGINT NULL,
  ADD COLUMN document_ref VARCHAR(100) NULL,
  ADD COLUMN posted_at DATETIME(6) NULL,
  ADD FOREIGN KEY (supplier_id) REFERENCES suppliers(id),
  ADD CONSTRAINT ck_receipt_status CHECK (status IN ('DRAFT','POSTED','CANCELLED'));
ALTER TABLE stock_receipt_items
  ADD COLUMN package_id BIGINT NULL,
  ADD COLUMN input_unit_label VARCHAR(80) NOT NULL,
  ADD COLUMN input_qty DECIMAL(18,3) NOT NULL CHECK (input_qty > 0),
  ADD COLUMN factor_snapshot DECIMAL(18,6) NOT NULL CHECK (factor_snapshot > 0),
  ADD COLUMN line_cost DECIMAL(18,2) NOT NULL CHECK (line_cost >= 0),
  MODIFY unit_cost DECIMAL(20,6) NOT NULL CHECK (unit_cost >= 0),
  ADD CONSTRAINT ck_receipt_qty CHECK (quantity > 0 AND quantity = ROUND(input_qty * factor_snapshot,3)),
  ADD FOREIGN KEY (package_id) REFERENCES ingredient_packages(id);
ALTER TABLE stock_counts ADD COLUMN approved_at DATETIME(6) NULL,
  ADD COLUMN reason VARCHAR(300) NULL,
  ADD CONSTRAINT ck_count_status CHECK (status IN ('DRAFT','POSTED','CANCELLED'));
ALTER TABLE stock_count_items ADD COLUMN snapshot_version BIGINT NOT NULL,
  ADD UNIQUE (stock_count_id,ingredient_id),
  ADD CONSTRAINT ck_count_qty CHECK (system_qty >= 0 AND actual_qty >= 0 AND difference_qty = actual_qty - system_qty);
CREATE TABLE stock_adjustments (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  ingredient_id BIGINT NOT NULL,
  quantity_delta DECIMAL(18,3) NOT NULL CHECK (quantity_delta <> 0),
  reason VARCHAR(300) NOT NULL,
  approved_by BIGINT NOT NULL,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  FOREIGN KEY (ingredient_id) REFERENCES ingredients(id),
  FOREIGN KEY (approved_by) REFERENCES users(id)
) ENGINE=InnoDB;
CREATE TABLE prep_recipes (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  output_ingredient_id BIGINT NOT NULL,
  version INT NOT NULL CHECK (version > 0),
  expected_output_qty DECIMAL(18,3) NOT NULL CHECK (expected_output_qty > 0),
  is_active BOOLEAN NOT NULL DEFAULT FALSE,
  active_output_id BIGINT GENERATED ALWAYS AS
    (CASE WHEN is_active THEN output_ingredient_id ELSE NULL END) STORED,
  UNIQUE (output_ingredient_id,version),
  UNIQUE (active_output_id),
  FOREIGN KEY (output_ingredient_id) REFERENCES ingredients(id)
) ENGINE=InnoDB;
CREATE TABLE prep_recipe_items (
  prep_recipe_id BIGINT NOT NULL,
  ingredient_id BIGINT NOT NULL,
  quantity_required DECIMAL(18,3) NOT NULL CHECK (quantity_required > 0),
  PRIMARY KEY (prep_recipe_id,ingredient_id),
  FOREIGN KEY (prep_recipe_id) REFERENCES prep_recipes(id),
  FOREIGN KEY (ingredient_id) REFERENCES ingredients(id)
) ENGINE=InnoDB;
CREATE TABLE prep_batches (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  prep_recipe_id BIGINT NOT NULL,
  multiplier DECIMAL(12,3) NOT NULL CHECK (multiplier > 0),
  actual_output_qty DECIMAL(18,3) NOT NULL CHECK (actual_output_qty > 0),
  input_cost DECIMAL(18,2) NOT NULL CHECK (input_cost >= 0),
  posted_by BIGINT NOT NULL,
  posted_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  FOREIGN KEY (prep_recipe_id) REFERENCES prep_recipes(id),
  FOREIGN KEY (posted_by) REFERENCES users(id)
) ENGINE=InnoDB;
CREATE TABLE prep_batch_inputs (
  batch_id BIGINT NOT NULL,
  ingredient_id BIGINT NOT NULL,
  actual_qty DECIMAL(18,3) NOT NULL CHECK (actual_qty > 0),
  PRIMARY KEY (batch_id,ingredient_id),
  FOREIGN KEY (batch_id) REFERENCES prep_batches(id),
  FOREIGN KEY (ingredient_id) REFERENCES ingredients(id)
) ENGINE=InnoDB;
CREATE TABLE kitchen_item_voids (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  kitchen_ticket_item_id BIGINT NOT NULL,
  quantity INT NOT NULL CHECK (quantity > 0),
  disposition VARCHAR(12) NOT NULL CHECK (disposition IN ('RESTOCK','WASTE')),
  reason VARCHAR(300) NOT NULL,
  approved_by BIGINT NOT NULL,
  created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  FOREIGN KEY (kitchen_ticket_item_id) REFERENCES kitchen_ticket_items(id),
  FOREIGN KEY (approved_by) REFERENCES users(id)
) ENGINE=InnoDB;
ALTER TABLE inventory_transactions
  ADD COLUMN cost_per_base DECIMAL(20,6) NOT NULL DEFAULT 0 CHECK (cost_per_base >= 0),
  ADD COLUMN reversal_of_id BIGINT NULL,
  ADD FOREIGN KEY (reversal_of_id) REFERENCES inventory_transactions(id),
  ADD CONSTRAINT ck_inventory_quantity CHECK (quantity_delta <> 0 AND balance_after >= 0);

CREATE VIEW v_inventory_reconciliation AS
SELECT i.id AS ingredient_id, i.code, u.code AS base_unit_code, i.current_stock,
       COALESCE(SUM(t.quantity_delta),0) AS ledger_stock,
       i.current_stock - COALESCE(SUM(t.quantity_delta),0) AS difference_qty
FROM ingredients i JOIN units u ON u.id = i.base_unit_id
LEFT JOIN inventory_transactions t ON t.ingredient_id = i.id
GROUP BY i.id,i.code,u.code,i.current_stock;

CREATE VIEW v_order_payment_totals AS
SELECT o.id AS order_id, o.grand_total,
       COALESCE(p.paid_total,0) AS paid_total, COALESCE(r.refunded_total,0) AS refunded_total,
       COALESCE(p.paid_total,0)-COALESCE(r.refunded_total,0) AS net_collected
FROM orders o
LEFT JOIN (SELECT order_id,SUM(amount) AS paid_total FROM payments WHERE status='CONFIRMED' GROUP BY order_id) p
ON p.order_id=o.id
LEFT JOIN (SELECT p.order_id,SUM(r.amount) AS refunded_total
  FROM refunds r JOIN payments p ON p.id=r.payment_id GROUP BY p.order_id) r
ON r.order_id=o.id;

-- Reference data required by the application.
START TRANSACTION;
INSERT INTO units (code,name,unit_type) VALUES ('KG','Kilogram','MASS'),('L','Lít','VOLUME');
INSERT INTO unit_conversions (from_unit_id,to_unit_id,factor)
SELECT id,(SELECT id FROM units WHERE code='G'),1000 FROM units WHERE code='KG'
UNION ALL SELECT id,(SELECT id FROM units WHERE code='ML'),1000 FROM units WHERE code='L';

INSERT INTO permissions(code,name) VALUES
('pos.order','Xử lý đơn POS'),('online.handle','Xử lý đơn online'),('kitchen.work','Điều phối pha chế'),
('payment.collect','Thu tiền'),('payment.refund','Hoàn tiền'),('order.void','Duyệt hủy món'),
('shift.operate','Mở, đóng ca và ghi thu chi'),('catalog.manage','Quản lý thực đơn và giá'),
('inventory.manage','Nhập, xuất, sơ chế và duyệt kiểm kho'),('store.manage','Thiết lập cửa hàng'),
('staff.manage','Quản lý tài khoản nhân viên'),('customer.manage','Tra cứu và quản lý khách hàng'),
('report.read','Xem báo cáo đối soát');
INSERT INTO role_permissions (role_id,permission_id)
SELECT r.id,p.id FROM roles r CROSS JOIN permissions p
WHERE r.code IN ('ADMIN','MANAGER')
OR (r.code='CASHIER' AND p.code IN ('pos.order','online.handle','payment.collect','shift.operate'))
OR (r.code='STAFF' AND p.code IN ('pos.order','online.handle'))
OR (r.code='BARTENDER' AND p.code='kitchen.work');

COMMIT;
