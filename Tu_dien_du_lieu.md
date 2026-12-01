# Từ điển dữ liệu

Schema coffee_shop_webapi gồm 59 bảng và 2 view. Các mô tả cột lấy theo DDL. PK, UNIQUE, CHECK và quy tắc đổi trạng thái xem kèm SQL và đặc tả.

## stores

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| code | VARCHAR(20) NOT NULL |
| name | VARCHAR(150) NOT NULL |
| timezone | VARCHAR(50) NOT NULL |
| is_active | BOOLEAN NOT NULL DEFAULT TRUE |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |
| is_online_open | BOOLEAN  NOT NULL DEFAULT TRUE |


## users

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| store_id | BIGINT NOT NULL |
| username | VARCHAR(50) NOT NULL |
| password_hash | VARCHAR(255) NOT NULL |
| full_name | VARCHAR(120) NOT NULL |
| status | VARCHAR(20) NOT NULL |
| row_version | BIGINT NOT NULL DEFAULT 1 |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |

- store_id → stores (id)

## roles

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| code | VARCHAR(50) NOT NULL |
| name | VARCHAR(100) NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |


## permissions

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| code | VARCHAR(100) NOT NULL |
| name | VARCHAR(150) NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |


## user_roles

| Cột | Kiểu và thuộc tính |
|---|---|
| user_id | BIGINT NOT NULL |
| role_id | BIGINT NOT NULL |

- user_id → users (id)
- role_id → roles (id)

## role_permissions

| Cột | Kiểu và thuộc tính |
|---|---|
| role_id | BIGINT NOT NULL |
| permission_id | BIGINT NOT NULL |

- role_id → roles (id)
- permission_id → permissions (id)

## areas

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| store_id | BIGINT NOT NULL |
| name | VARCHAR(100) NOT NULL |
| sort_order | INT NOT NULL |
| is_active | BOOLEAN NOT NULL DEFAULT TRUE |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |

- store_id → stores (id)

## dining_tables

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| area_id | BIGINT NOT NULL |
| code | VARCHAR(20) NOT NULL |
| name | VARCHAR(80) NOT NULL |
| status | VARCHAR(20) NOT NULL |
| row_version | BIGINT NOT NULL DEFAULT 1 |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |
| seats | INT  NOT NULL DEFAULT 4 |

- area_id → areas (id)

## bank_accounts

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| store_id | BIGINT NOT NULL |
| bank_name | VARCHAR(100) NOT NULL |
| account_no | VARCHAR(50) NOT NULL |
| account_name | VARCHAR(150) NOT NULL |
| qr_image_path | VARCHAR(500) NOT NULL |
| is_active | BOOLEAN NOT NULL DEFAULT TRUE |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |

- store_id → stores (id)

## categories

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| store_id | BIGINT NOT NULL |
| name | VARCHAR(100) NOT NULL |
| sort_order | INT NOT NULL |
| is_active | BOOLEAN NOT NULL DEFAULT TRUE |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |

- store_id → stores (id)

## products

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| store_id | BIGINT NOT NULL |
| category_id | BIGINT NOT NULL |
| code | VARCHAR(30) NOT NULL |
| name | VARCHAR(150) NOT NULL |
| station_id | BIGINT NOT NULL |
| is_sellable | BOOLEAN NOT NULL DEFAULT TRUE |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |
| description | VARCHAR(1000)  NULL |
| image_path | VARCHAR(500)  NULL |
| is_online_visible | BOOLEAN  NOT NULL DEFAULT TRUE |

- store_id → stores (id)
- category_id → categories (id)
- station_id → stations (id)

## product_variants

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| product_id | BIGINT NOT NULL |
| name | VARCHAR(50) NOT NULL |
| price | DECIMAL(18,2) NOT NULL |
| is_active | BOOLEAN NOT NULL DEFAULT TRUE |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |

- product_id → products (id)

## modifier_groups

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| name | VARCHAR(100) NOT NULL |
| min_select | INT NOT NULL |
| max_select | INT NOT NULL |
| is_required | BOOLEAN NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |


## modifier_options

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| group_id | BIGINT NOT NULL |
| name | VARCHAR(100) NOT NULL |
| price_delta | DECIMAL(18,2) NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |
| is_active | BOOLEAN  NOT NULL DEFAULT TRUE |

- group_id → modifier_groups (id)

## product_modifier_groups

| Cột | Kiểu và thuộc tính |
|---|---|
| product_id | BIGINT NOT NULL |
| group_id | BIGINT NOT NULL |

- product_id → products (id)
- group_id → modifier_groups (id)

## stations

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| store_id | BIGINT NOT NULL |
| code | VARCHAR(30) NOT NULL |
| name | VARCHAR(100) NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |

- store_id → stores (id)

## orders

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| store_id | BIGINT NOT NULL |
| table_id | BIGINT NULL |
| shift_id | BIGINT  NULL |
| order_no | VARCHAR(30) NOT NULL |
| order_type | VARCHAR(20) NOT NULL |
| status | VARCHAR(20) NOT NULL |
| subtotal | DECIMAL(18,2) NOT NULL |
| discount_total | DECIMAL(18,2) NOT NULL |
| grand_total | DECIMAL(18,2) NOT NULL |
| row_version | BIGINT NOT NULL DEFAULT 1 |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |
| customer_id | BIGINT  NULL |
| channel | VARCHAR(8)  NOT NULL DEFAULT 'POS' |
| created_by | BIGINT  NULL |
| confirmed_by | BIGINT  NULL |
| confirmed_at | DATETIME(6)  NULL |
| completed_at | DATETIME(6)  NULL |
| decision_reason | VARCHAR(300)  NULL |
| expires_at | DATETIME(6)  NULL |
| active_table_id | BIGINT  GENERATED ALWAYS AS |

- store_id → stores (id)
- table_id → dining_tables (id)
- shift_id → shifts (id)
- customer_id → customers (id)
- created_by → users (id)
- confirmed_by → users (id)

## order_items

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| order_id | BIGINT NOT NULL |
| variant_id | BIGINT NOT NULL |
| product_name | VARCHAR(150) NOT NULL |
| variant_name | VARCHAR(50) NOT NULL |
| unit_price | DECIMAL(18,2) NOT NULL |
| quantity | INT  NOT NULL |
| status | VARCHAR(20) NOT NULL |
| split_from_item_id | BIGINT NULL |
| note | VARCHAR(500) NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |
| voided_quantity | INT  NOT NULL DEFAULT 0 |

- order_id → orders (id)
- variant_id → product_variants (id)

## order_item_modifiers

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| order_item_id | BIGINT NOT NULL |
| option_id | BIGINT  NOT NULL |
| option_name | VARCHAR(100) NOT NULL |
| price_delta | DECIMAL(18,2) NOT NULL |
| quantity | INT  NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |

- order_item_id → order_items (id)
- option_id → modifier_options (id)

## discounts

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| order_id | BIGINT NOT NULL |
| order_item_id | BIGINT NULL |
| discount_type | VARCHAR(20) NOT NULL |
| value | DECIMAL(18,2) NOT NULL |
| amount | DECIMAL(18,2) NOT NULL |
| reason | VARCHAR(300) NOT NULL |
| approved_by | BIGINT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |
| promotion_id | BIGINT  NULL |

- order_id → orders (id)
- order_item_id → order_items (id)
- approved_by → users (id)
- promotion_id → promotions (id)

## payments

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| order_id | BIGINT NOT NULL |
| shift_id | BIGINT NOT NULL |
| method | VARCHAR(20) NOT NULL |
| amount | DECIMAL(18,2) NOT NULL |
| status | VARCHAR(20) NOT NULL |
| bank_account_id | BIGINT NULL |
| confirmed_by | BIGINT NULL |
| idempotency_key | VARCHAR(64) NOT NULL |
| paid_at | DATETIME(6)  NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |
| bill_id | BIGINT  NOT NULL |
| bank_reference | VARCHAR(100)  NULL |
| bank_account_snapshot | JSON  NULL |
| received_cash | DECIMAL(18,2)  NULL |

- order_id → orders (id)
- shift_id → shifts (id)
- bank_account_id → bank_accounts (id)
- confirmed_by → users (id)
- order_id,bill_id → bills (order_id,id)

## kitchen_tickets

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| order_id | BIGINT NOT NULL |
| station_id | BIGINT NOT NULL |
| ticket_no | VARCHAR(30) NOT NULL |
| status | VARCHAR(20) NOT NULL |
| idempotency_key | VARCHAR(64) NOT NULL |
| sent_at | DATETIME(6) NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |

- order_id → orders (id)
- station_id → stations (id)

## kitchen_ticket_items

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| ticket_id | BIGINT NOT NULL |
| order_item_id | BIGINT NOT NULL |
| quantity | INT  NOT NULL |
| status | VARCHAR(20) NOT NULL |
| inventory_issued | BOOLEAN NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |
| voided_quantity | INT  NOT NULL DEFAULT 0 |
| recipe_id | BIGINT  NULL |

- ticket_id → kitchen_tickets (id)
- order_item_id → order_items (id)
- recipe_id → recipes (id)

## units

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| code | VARCHAR(20) NOT NULL |
| name | VARCHAR(50) NOT NULL |
| unit_type | VARCHAR(30) NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |


## ingredients

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| store_id | BIGINT NOT NULL |
| code | VARCHAR(30) NOT NULL |
| name | VARCHAR(150) NOT NULL |
| base_unit_id | BIGINT NOT NULL |
| current_stock | DECIMAL(18,3) NOT NULL |
| reorder_point | DECIMAL(18,3) NOT NULL |
| row_version | BIGINT NOT NULL DEFAULT 1 |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |
| kind | VARCHAR(16)  NOT NULL DEFAULT 'RAW' |
| average_cost | DECIMAL(20,6)  NOT NULL DEFAULT 0 |
| is_active | BOOLEAN  NOT NULL DEFAULT TRUE |

- store_id → stores (id)
- base_unit_id → units (id)

## unit_conversions

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| from_unit_id | BIGINT NOT NULL |
| to_unit_id | BIGINT NOT NULL |
| factor | DECIMAL(18,6) NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |

- from_unit_id → units (id)
- to_unit_id → units (id)

## recipes

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| variant_id | BIGINT NOT NULL |
| version | INT NOT NULL |
| is_active | BOOLEAN NOT NULL DEFAULT TRUE |
| effective_from | DATETIME(6) NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |
| output_qty | DECIMAL(18,3)  NOT NULL DEFAULT 1 |
| active_variant_id | BIGINT  GENERATED ALWAYS AS |

- variant_id → product_variants (id)

## recipe_items

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| recipe_id | BIGINT NOT NULL |
| ingredient_id | BIGINT NOT NULL |
| quantity_required | DECIMAL(18,3) NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |

- recipe_id → recipes (id)
- ingredient_id → ingredients (id)

## stock_receipts

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| store_id | BIGINT NOT NULL |
| receipt_no | VARCHAR(30) NOT NULL |
| status | VARCHAR(20) NOT NULL |
| received_by | BIGINT NOT NULL |
| received_at | DATETIME(6) NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |
| supplier_id | BIGINT  NULL |
| document_ref | VARCHAR(100)  NULL |
| posted_at | DATETIME(6)  NULL |

- store_id → stores (id)
- received_by → users (id)
- supplier_id → suppliers (id)

## stock_receipt_items

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| receipt_id | BIGINT NOT NULL |
| ingredient_id | BIGINT NOT NULL |
| quantity | DECIMAL(18,3) NOT NULL |
| unit_cost | DECIMAL(20,6)  NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |
| package_id | BIGINT  NULL |
| input_unit_label | VARCHAR(80)  NOT NULL |
| input_qty | DECIMAL(18,3)  NOT NULL |
| factor_snapshot | DECIMAL(18,6)  NOT NULL |
| line_cost | DECIMAL(18,2)  NOT NULL |

- receipt_id → stock_receipts (id)
- ingredient_id → ingredients (id)
- package_id → ingredient_packages (id)

## stock_counts

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| store_id | BIGINT NOT NULL |
| count_no | VARCHAR(30) NOT NULL |
| status | VARCHAR(20) NOT NULL |
| counted_by | BIGINT NOT NULL |
| approved_by | BIGINT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |
| approved_at | DATETIME(6)  NULL |
| reason | VARCHAR(300)  NULL |

- store_id → stores (id)
- counted_by → users (id)
- approved_by → users (id)

## stock_count_items

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| stock_count_id | BIGINT NOT NULL |
| ingredient_id | BIGINT NOT NULL |
| system_qty | DECIMAL(18,3) NOT NULL |
| actual_qty | DECIMAL(18,3) NOT NULL |
| difference_qty | DECIMAL(18,3) NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |
| snapshot_version | BIGINT  NOT NULL |

- stock_count_id → stock_counts (id)
- ingredient_id → ingredients (id)

## inventory_transactions

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| ingredient_id | BIGINT NOT NULL |
| transaction_type | VARCHAR(30) NOT NULL |
| quantity_delta | DECIMAL(18,3) NOT NULL |
| balance_after | DECIMAL(18,3) NOT NULL |
| source_type | VARCHAR(40) NOT NULL |
| source_id | BIGINT NOT NULL |
| source_line_id | BIGINT NOT NULL |
| created_by | BIGINT NOT NULL |
| created_at | DATETIME(6) NOT NULL |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |
| cost_per_base | DECIMAL(20,6)  NOT NULL DEFAULT 0 |
| reversal_of_id | BIGINT  NULL |

- ingredient_id → ingredients (id)
- created_by → users (id)
- reversal_of_id → inventory_transactions (id)

## shifts

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| store_id | BIGINT NOT NULL |
| opened_by | BIGINT NOT NULL |
| closed_by | BIGINT NULL |
| opening_cash | DECIMAL(18,2) NOT NULL |
| expected_cash | DECIMAL(18,2) NOT NULL |
| actual_cash | DECIMAL(18,2) NOT NULL |
| difference_cash | DECIMAL(18,2) NOT NULL |
| status | VARCHAR(20) NOT NULL |
| opened_at | DATETIME(6) NOT NULL |
| closed_at | DATETIME(6) NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |
| active_store_id | BIGINT  GENERATED ALWAYS AS |

- store_id → stores (id)
- opened_by → users (id)
- closed_by → users (id)

## cash_movements

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| shift_id | BIGINT NOT NULL |
| movement_type | VARCHAR(20) NOT NULL |
| amount | DECIMAL(18,2) NOT NULL |
| reason | VARCHAR(300) NOT NULL |
| created_by | BIGINT NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |

- shift_id → shifts (id)
- created_by → users (id)

## audit_logs

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT NOT NULL AUTO_INCREMENT |
| store_id | BIGINT NOT NULL |
| user_id | BIGINT NULL |
| action | VARCHAR(100) NOT NULL |
| entity_type | VARCHAR(100) NOT NULL |
| entity_id | VARCHAR(64) NOT NULL |
| reason | VARCHAR(300) NOT NULL |
| before_json | JSON NOT NULL |
| after_json | JSON NOT NULL |
| correlation_id | VARCHAR(64) NOT NULL |
| created_at | DATETIME(6) NOT NULL |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |

- store_id → stores (id)
- user_id → users (id)

## outbox_messages

| Cột | Kiểu và thuộc tính |
|---|---|
| id | CHAR(36) NOT NULL |
| event_type | VARCHAR(150) NOT NULL |
| payload_json | JSON NOT NULL |
| occurred_at | DATETIME(6) NOT NULL |
| processed_at | DATETIME(6) NULL |
| retry_count | INT NOT NULL |
| next_attempt_at | DATETIME(6)  NULL |
| last_error | VARCHAR(500)  NULL |


## customers

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT PRIMARY KEY AUTO_INCREMENT |
| email | VARCHAR(254) NOT NULL UNIQUE |
| password_hash | VARCHAR(255) NOT NULL |
| full_name | VARCHAR(120) NOT NULL |
| phone | VARCHAR(25) NULL |
| is_active | BOOLEAN NOT NULL DEFAULT TRUE |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |


## customer_addresses

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT PRIMARY KEY AUTO_INCREMENT |
| customer_id | BIGINT NOT NULL |
| recipient_name | VARCHAR(120) NOT NULL |
| phone | VARCHAR(25) NOT NULL |
| address_text | VARCHAR(500) NOT NULL |

- customer_id → customers (id)

## carts

| Cột | Kiểu và thuộc tính |
|---|---|
| customer_id | BIGINT PRIMARY KEY |
| row_version | BIGINT NOT NULL DEFAULT 1 |
| updated_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) |

- customer_id → customers (id)

## cart_items

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT PRIMARY KEY AUTO_INCREMENT |
| customer_id | BIGINT NOT NULL |
| variant_id | BIGINT NOT NULL |
| quantity | INT NOT NULL CHECK (quantity BETWEEN 1 AND 99) |
| note | VARCHAR(500) NOT NULL DEFAULT '' |

- customer_id → carts (customer_id)
- variant_id → product_variants (id)

## cart_item_options

| Cột | Kiểu và thuộc tính |
|---|---|
| cart_item_id | BIGINT NOT NULL |
| option_id | BIGINT NOT NULL |
| quantity | INT NOT NULL CHECK (quantity BETWEEN 1 AND 10) |

- cart_item_id → cart_items (id)
- option_id → modifier_options (id)

## promotions

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT PRIMARY KEY AUTO_INCREMENT |
| store_id | BIGINT NOT NULL |
| code | VARCHAR(32) NOT NULL |
| kind | VARCHAR(8) NOT NULL CHECK (kind IN ('FIXED','PERCENT')) |
| value | DECIMAL(18,2) NOT NULL CHECK (value > 0) |
| min_subtotal | DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (min_subtotal >= 0) |
| max_discount | DECIMAL(18,2) NULL CHECK (max_discount > 0) |
| starts_at | DATETIME(6) NOT NULL |
| ends_at | DATETIME(6) NOT NULL |
| is_active | BOOLEAN NOT NULL DEFAULT TRUE |

- store_id → stores (id)

## delivery_zones

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT PRIMARY KEY AUTO_INCREMENT |
| store_id | BIGINT NOT NULL |
| name | VARCHAR(120) NOT NULL |
| fee | DECIMAL(18,2) NOT NULL CHECK (fee >= 0) |
| is_active | BOOLEAN NOT NULL DEFAULT TRUE |

- store_id → stores (id)

## online_order_details

| Cột | Kiểu và thuộc tính |
|---|---|
| order_id | BIGINT PRIMARY KEY |
| recipient_name | VARCHAR(120) NOT NULL |
| phone | VARCHAR(25) NOT NULL |
| address_snapshot | VARCHAR(500) NULL |
| zone_id | BIGINT NULL |
| delivery_fee | DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (delivery_fee >= 0) |
| preferred_payment | VARCHAR(10) NOT NULL CHECK (preferred_payment IN ('CASH','QR')) |
| preferred_bank_account_id | BIGINT NULL |
| requested_at | DATETIME(6) NULL |
| courier_name | VARCHAR(120) NULL |
| tracking_code | VARCHAR(120) NULL |

- order_id → orders (id)
- zone_id → delivery_zones (id)
- preferred_bank_account_id → bank_accounts (id)

## order_status_history

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT PRIMARY KEY AUTO_INCREMENT |
| order_id | BIGINT NOT NULL |
| from_status | VARCHAR(20) NULL |
| to_status | VARCHAR(20) NOT NULL |
| staff_id | BIGINT NULL |
| reason | VARCHAR(300) NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |

- order_id → orders (id)
- staff_id → users (id)

## bills

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT PRIMARY KEY AUTO_INCREMENT |
| order_id | BIGINT NOT NULL |
| bill_no | VARCHAR(40) NOT NULL UNIQUE |
| status | VARCHAR(12) NOT NULL CHECK (status IN ('OPEN','PAID','CANCELLED')) |
| subtotal | DECIMAL(18,2) NOT NULL CHECK (subtotal >= 0) |
| discount_amount | DECIMAL(18,2) NOT NULL CHECK (discount_amount >= 0) |
| delivery_fee | DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (delivery_fee >= 0) |
| total | DECIMAL(18,2) AS (subtotal - discount_amount + delivery_fee) STORED |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |

- order_id → orders (id)

## bill_items

| Cột | Kiểu và thuộc tính |
|---|---|
| bill_id | BIGINT NOT NULL |
| order_item_id | BIGINT NOT NULL |
| quantity | INT NOT NULL CHECK (quantity > 0) |

- bill_id → bills (id)
- order_item_id → order_items (id)

## refunds

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT PRIMARY KEY AUTO_INCREMENT |
| payment_id | BIGINT NOT NULL |
| shift_id | BIGINT NOT NULL |
| amount | DECIMAL(18,2) NOT NULL CHECK (amount > 0) |
| reason | VARCHAR(300) NOT NULL |
| approved_by | BIGINT NOT NULL |
| bank_reference | VARCHAR(100) NULL |
| idempotency_key | VARCHAR(64) NOT NULL UNIQUE |
| refunded_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |

- payment_id → payments (id)
- shift_id → shifts (id)
- approved_by → users (id)

## idempotency_records

| Cột | Kiểu và thuộc tính |
|---|---|
| scope | VARCHAR(120) NOT NULL |
| request_key | VARCHAR(64) NOT NULL |
| request_hash | BINARY(32) NOT NULL |
| response_status | SMALLINT NOT NULL |
| response_body | JSON NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |


## suppliers

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT PRIMARY KEY AUTO_INCREMENT |
| store_id | BIGINT NOT NULL |
| code | VARCHAR(30) NOT NULL |
| name | VARCHAR(150) NOT NULL |
| phone | VARCHAR(25) NULL |
| email | VARCHAR(254) NULL |
| is_active | BOOLEAN NOT NULL DEFAULT TRUE |

- store_id → stores (id)

## ingredient_packages

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT PRIMARY KEY AUTO_INCREMENT |
| ingredient_id | BIGINT NOT NULL |
| name | VARCHAR(80) NOT NULL |
| factor_to_base | DECIMAL(18,6) NOT NULL CHECK (factor_to_base > 0) |
| is_active | BOOLEAN NOT NULL DEFAULT TRUE |

- ingredient_id → ingredients (id)

## variant_option_ingredients

| Cột | Kiểu và thuộc tính |
|---|---|
| variant_id | BIGINT NOT NULL |
| option_id | BIGINT NOT NULL |
| ingredient_id | BIGINT NOT NULL |
| quantity_delta | DECIMAL(18,3) NOT NULL CHECK (quantity_delta <> 0) |

- variant_id → product_variants (id)
- option_id → modifier_options (id)
- ingredient_id → ingredients (id)

## stock_adjustments

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT PRIMARY KEY AUTO_INCREMENT |
| ingredient_id | BIGINT NOT NULL |
| quantity_delta | DECIMAL(18,3) NOT NULL CHECK (quantity_delta <> 0) |
| reason | VARCHAR(300) NOT NULL |
| approved_by | BIGINT NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |

- ingredient_id → ingredients (id)
- approved_by → users (id)

## prep_recipes

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT PRIMARY KEY AUTO_INCREMENT |
| output_ingredient_id | BIGINT NOT NULL |
| version | INT NOT NULL CHECK (version > 0) |
| expected_output_qty | DECIMAL(18,3) NOT NULL CHECK (expected_output_qty > 0) |
| is_active | BOOLEAN NOT NULL DEFAULT FALSE |
| active_output_id | BIGINT GENERATED ALWAYS AS |

- output_ingredient_id → ingredients (id)

## prep_recipe_items

| Cột | Kiểu và thuộc tính |
|---|---|
| prep_recipe_id | BIGINT NOT NULL |
| ingredient_id | BIGINT NOT NULL |
| quantity_required | DECIMAL(18,3) NOT NULL CHECK (quantity_required > 0) |

- prep_recipe_id → prep_recipes (id)
- ingredient_id → ingredients (id)

## prep_batches

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT PRIMARY KEY AUTO_INCREMENT |
| prep_recipe_id | BIGINT NOT NULL |
| multiplier | DECIMAL(12,3) NOT NULL CHECK (multiplier > 0) |
| actual_output_qty | DECIMAL(18,3) NOT NULL CHECK (actual_output_qty > 0) |
| input_cost | DECIMAL(18,2) NOT NULL CHECK (input_cost >= 0) |
| posted_by | BIGINT NOT NULL |
| posted_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |

- prep_recipe_id → prep_recipes (id)
- posted_by → users (id)

## prep_batch_inputs

| Cột | Kiểu và thuộc tính |
|---|---|
| batch_id | BIGINT NOT NULL |
| ingredient_id | BIGINT NOT NULL |
| actual_qty | DECIMAL(18,3) NOT NULL CHECK (actual_qty > 0) |

- batch_id → prep_batches (id)
- ingredient_id → ingredients (id)

## kitchen_item_voids

| Cột | Kiểu và thuộc tính |
|---|---|
| id | BIGINT PRIMARY KEY AUTO_INCREMENT |
| kitchen_ticket_item_id | BIGINT NOT NULL |
| quantity | INT NOT NULL CHECK (quantity > 0) |
| disposition | VARCHAR(12) NOT NULL CHECK (disposition IN ('RESTOCK','WASTE')) |
| reason | VARCHAR(300) NOT NULL |
| approved_by | BIGINT NOT NULL |
| created_at | DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) |

- kitchen_ticket_item_id → kitchen_ticket_items (id)
- approved_by → users (id)
