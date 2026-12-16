-- Synthetic examples for the local classroom project.
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF DB_ID() <= 4
    THROW 50000, 'Select an empty user database such as PreMadeFoodDB.', 1;
IF OBJECT_ID('dbo.sys_role', 'U') IS NULL
    THROW 50002, 'Run 01-schema.sql before loading demo data.', 1;
IF EXISTS (SELECT 1 FROM dbo.sys_role)
    THROW 50003, 'The demo initializer requires tables without existing data.', 1;

BEGIN TRANSACTION;

/* =========================
   Seed data: master data
   ========================= */
INSERT INTO dbo.sys_role(role_id, role_name, permission_desc)
VALUES
('ROL001', N'Admin', N'Full access'),
('ROL002', N'Purchaser', N'Procurement management'),
('ROL003', N'WarehouseKeeper', N'Warehouse management'),
('ROL004', N'SalesClerk', N'Sales management');

;WITH n AS (
    SELECT TOP (20) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.all_objects
)
INSERT INTO dbo.sys_user(user_id, role_id, username, login_password, real_name, contact_phone)
SELECT
    CONCAT('USR', RIGHT('0000' + CAST(rn AS VARCHAR(4)), 4)),
    CONCAT('ROL', RIGHT('000' + CAST(((rn - 1) % 4) + 1 AS VARCHAR(3)), 3)),
    CONCAT('user', RIGHT('0000' + CAST(rn AS VARCHAR(4)), 4)),
    'Pass@123',
    CONCAT(N'User', rn),
    CONCAT('0000000', RIGHT('0000' + CAST(rn AS VARCHAR(4)), 4))
FROM n;

;WITH n AS (
    SELECT TOP (30) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.all_objects
)
INSERT INTO dbo.supplier(supplier_id, supplier_name, contact_person, contact_phone, address)
SELECT
    CONCAT('SUP', RIGHT('0000' + CAST(rn AS VARCHAR(4)), 4)),
    CONCAT(N'Supplier_', rn),
    CONCAT(N'Contact_', rn),
    CONCAT('0000000', RIGHT('0000' + CAST(rn AS VARCHAR(4)), 4)),
    CONCAT(N'City_', ((rn - 1) % 10) + 1, N'_Road_', rn)
FROM n;

;WITH n AS (
    SELECT TOP (120) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.ingredient(ingredient_id, ingredient_name, unit, category, shelf_life_days)
SELECT
    CONCAT('ING', RIGHT('0000' + CAST(rn AS VARCHAR(4)), 4)),
    CONCAT(N'Ingredient_', rn),
    CASE WHEN rn % 3 = 0 THEN N'kg' WHEN rn % 3 = 1 THEN N'box' ELSE N'pack' END,
    CASE WHEN rn % 4 = 0 THEN N'Meat'
         WHEN rn % 4 = 1 THEN N'Vegetable'
         WHEN rn % 4 = 2 THEN N'Seasoning'
         ELSE N'Other' END,
    30 + (rn % 180)
FROM n;

;WITH n AS (
    SELECT TOP (8) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.all_objects
)
INSERT INTO dbo.warehouse(warehouse_id, warehouse_name, warehouse_location, warehouse_capacity, temperature_type)
SELECT
    CONCAT('WAR', RIGHT('0000' + CAST(rn AS VARCHAR(4)), 4)),
    CONCAT(N'Warehouse_', rn),
    CONCAT(N'Zone_', ((rn - 1) % 4) + 1),
    5000 + rn * 800,
    CASE WHEN rn % 3 = 0 THEN 'FROZEN' WHEN rn % 3 = 1 THEN 'CHILLED' ELSE 'NORMAL' END
FROM n;

;WITH n AS (
    SELECT TOP (6) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.all_objects
)
INSERT INTO dbo.factory(factory_id, factory_name, factory_location, manager_name, contact_phone)
SELECT
    CONCAT('FAC', RIGHT('0000' + CAST(rn AS VARCHAR(4)), 4)),
    CONCAT(N'Factory_', rn),
    CONCAT(N'IndustrialPark_', rn),
    CONCAT(N'Manager_', rn),
    CONCAT('0000000', RIGHT('0000' + CAST(rn AS VARCHAR(4)), 4))
FROM n;

;WITH n AS (
    SELECT TOP (80) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.all_objects
)
INSERT INTO dbo.product(product_id, product_name, product_category, sales_price, shelf_life_days)
SELECT
    CONCAT('PRO', RIGHT('0000' + CAST(rn AS VARCHAR(4)), 4)),
    CONCAT(N'Product_', rn),
    CASE WHEN rn % 5 = 0 THEN N'StirFry'
         WHEN rn % 5 = 1 THEN N'Soup'
         WHEN rn % 5 = 2 THEN N'Snack'
         WHEN rn % 5 = 3 THEN N'RiceDish'
         ELSE N'NoodleDish' END,
    CAST(18 + (rn % 20) * 2.5 AS DECIMAL(12,2)),
    7 + (rn % 60)
FROM n;

;WITH n AS (
    SELECT TOP (40) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.all_objects
)
INSERT INTO dbo.store(store_id, store_name, store_address, store_manager, contact_phone)
SELECT
    CONCAT('STO', RIGHT('0000' + CAST(rn AS VARCHAR(4)), 4)),
    CONCAT(N'Store_', rn),
    CONCAT(N'BusinessDistrict_', ((rn - 1) % 8) + 1, N'_No.', rn),
    CONCAT(N'StoreMgr_', rn),
    CONCAT('0000000', RIGHT('0000' + CAST(rn AS VARCHAR(4)), 4))
FROM n;

/* =========================
   Seed data: recipe and production
   ========================= */
;WITH n AS (
    SELECT TOP (80) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.all_objects
)
INSERT INTO dbo.recipe(recipe_id, product_id, recipe_name, recipe_version)
SELECT
    CONCAT('REC', RIGHT('0000' + CAST(rn AS VARCHAR(4)), 4)),
    CONCAT('PRO', RIGHT('0000' + CAST(rn AS VARCHAR(4)), 4)),
    CONCAT(N'Recipe_', rn),
    'v1.0'
FROM n;

;WITH r AS (
    SELECT TOP (80) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS recipe_no
    FROM sys.all_objects
),
line_no AS (
    SELECT v.line_no
    FROM (VALUES (1),(2),(3),(4)) v(line_no)
)
INSERT INTO dbo.recipe_ingredient(recipe_id, ingredient_id, ingredient_qty)
SELECT
    CONCAT('REC', RIGHT('0000' + CAST(r.recipe_no AS VARCHAR(4)), 4)),
    CONCAT('ING', RIGHT('0000' + CAST((((r.recipe_no * 5 + line_no.line_no * 7) - 1) % 120) + 1 AS VARCHAR(4)), 4)),
    CAST(0.5 + (line_no.line_no * 0.35) + ((r.recipe_no % 7) * 0.1) AS DECIMAL(12,2))
FROM r
CROSS JOIN line_no;

;WITH n AS (
    SELECT TOP (500) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.work_order(work_order_id, factory_id, product_id, recipe_id, production_date, production_qty)
SELECT
    CONCAT('WO', RIGHT('000000' + CAST(rn AS VARCHAR(6)), 6)),
    CONCAT('FAC', RIGHT('0000' + CAST(((rn - 1) % 6) + 1 AS VARCHAR(4)), 4)),
    CONCAT('PRO', RIGHT('0000' + CAST(((rn * 3 - 1) % 80) + 1 AS VARCHAR(4)), 4)),
    CONCAT('REC', RIGHT('0000' + CAST(((rn * 3 - 1) % 80) + 1 AS VARCHAR(4)), 4)),
    DATEADD(DAY, -((rn % 365) + 1), CAST(GETDATE() AS DATE)),
    CAST(80 + (rn % 220) AS DECIMAL(12,2))
FROM n;

/* =========================
   Seed data: procurement
   ========================= */
;WITH n AS (
    SELECT TOP (300) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.purchase_order(purchase_order_id, supplier_id, order_date, order_total_amount, order_status)
SELECT
    CONCAT('PO', RIGHT('000000' + CAST(rn AS VARCHAR(6)), 6)),
    CONCAT('SUP', RIGHT('0000' + CAST(((rn - 1) % 30) + 1 AS VARCHAR(4)), 4)),
    DATEADD(DAY, -(rn % 300), CAST(GETDATE() AS DATE)),
    0,
    CASE WHEN rn % 7 = 0 THEN 'PENDING'
         WHEN rn % 7 = 1 THEN 'APPROVED'
         WHEN rn % 7 = 2 THEN 'CANCELLED'
         ELSE 'COMPLETED' END
FROM n;

;WITH o AS (
    SELECT TOP (300) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS order_no
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
),
line_no AS (
    SELECT v.line_no FROM (VALUES (1),(2),(3)) v(line_no)
)
INSERT INTO dbo.purchase_detail(purchase_detail_id, purchase_order_id, ingredient_id, purchase_qty, purchase_unit_price)
SELECT
    CONCAT('POD', RIGHT('000000' + CAST(((o.order_no - 1) * 3 + line_no.line_no) AS VARCHAR(6)), 6)),
    CONCAT('PO', RIGHT('000000' + CAST(o.order_no AS VARCHAR(6)), 6)),
    CONCAT('ING', RIGHT('0000' + CAST((((o.order_no * 13 + line_no.line_no * 11) - 1) % 120) + 1 AS VARCHAR(4)), 4)),
    CAST(20 + ((o.order_no + line_no.line_no) % 180) AS DECIMAL(12,2)),
    CAST(3 + ((o.order_no * line_no.line_no) % 40) * 1.15 AS DECIMAL(12,2))
FROM o
CROSS JOIN line_no;

UPDATE po
SET po.order_total_amount = d.total_amt
FROM dbo.purchase_order po
JOIN (
    SELECT purchase_order_id, SUM(purchase_qty * purchase_unit_price) AS total_amt
    FROM dbo.purchase_detail
    GROUP BY purchase_order_id
) d ON d.purchase_order_id = po.purchase_order_id;

/* =========================
   Seed data: warehouse and transfer
   ========================= */
;WITH n AS (
    SELECT TOP (500) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.inventory(inventory_id, warehouse_id, ingredient_id, stock_qty, production_date, expiry_date, safety_stock)
SELECT
    CONCAT('INV', RIGHT('000000' + CAST(rn AS VARCHAR(6)), 6)),
    CONCAT('WAR', RIGHT('0000' + CAST(((rn - 1) % 8) + 1 AS VARCHAR(4)), 4)),
    CONCAT('ING', RIGHT('0000' + CAST(((rn * 7 - 1) % 120) + 1 AS VARCHAR(4)), 4)),
    CAST(40 + (rn % 600) AS DECIMAL(12,2)),
    DATEADD(DAY, -(rn % 120), CAST(GETDATE() AS DATE)),
    DATEADD(DAY, 20 + (rn % 220), CAST(GETDATE() AS DATE)),
    CAST(15 + (rn % 50) AS DECIMAL(12,2))
FROM n;

;WITH n AS (
    SELECT TOP (180) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.transfer_order(transfer_order_id, source_warehouse_id, target_warehouse_id, transfer_date, transfer_type)
SELECT
    CONCAT('TO', RIGHT('000000' + CAST(rn AS VARCHAR(6)), 6)),
    CONCAT('WAR', RIGHT('0000' + CAST(((rn - 1) % 8) + 1 AS VARCHAR(4)), 4)),
    CONCAT('WAR', RIGHT('0000' + CAST(((rn + 3) % 8) + 1 AS VARCHAR(4)), 4)),
    DATEADD(DAY, -(rn % 180), CAST(GETDATE() AS DATE)),
    CASE WHEN rn % 3 = 0 THEN 'BALANCE'
         WHEN rn % 3 = 1 THEN 'EMERGENCY'
         ELSE 'REPLENISH' END
FROM n;

;WITH o AS (
    SELECT TOP (180) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS order_no
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
),
line_no AS (
    SELECT v.line_no FROM (VALUES (1),(2)) v(line_no)
)
INSERT INTO dbo.transfer_detail(transfer_detail_id, transfer_order_id, ingredient_id, transfer_qty)
SELECT
    CONCAT('TOD', RIGHT('000000' + CAST(((o.order_no - 1) * 2 + line_no.line_no) AS VARCHAR(6)), 6)),
    CONCAT('TO', RIGHT('000000' + CAST(o.order_no AS VARCHAR(6)), 6)),
    CONCAT('ING', RIGHT('0000' + CAST((((o.order_no * 9 + line_no.line_no * 5) - 1) % 120) + 1 AS VARCHAR(4)), 4)),
    CAST(5 + ((o.order_no + line_no.line_no) % 90) AS DECIMAL(12,2))
FROM o
CROSS JOIN line_no;

/* =========================
   Seed data: sales
   ========================= */
;WITH n AS (
    SELECT TOP (450) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.sales_order(sales_order_id, store_id, order_date, order_total_amount, order_status)
SELECT
    CONCAT('SO', RIGHT('000000' + CAST(rn AS VARCHAR(6)), 6)),
    CONCAT('STO', RIGHT('0000' + CAST(((rn - 1) % 40) + 1 AS VARCHAR(4)), 4)),
    DATEADD(DAY, -(rn % 150), CAST(GETDATE() AS DATE)),
    0,
    CASE WHEN rn % 9 = 0 THEN 'PENDING'
         WHEN rn % 9 = 1 THEN 'CANCELLED'
         WHEN rn % 9 = 2 THEN 'PAID'
         WHEN rn % 9 = 3 THEN 'SHIPPED'
         ELSE 'COMPLETED' END
FROM n;

;WITH o AS (
    SELECT TOP (450) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS order_no
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
),
line_no AS (
    SELECT v.line_no FROM (VALUES (1),(2),(3),(4)) v(line_no)
)
INSERT INTO dbo.sales_detail(sales_detail_id, sales_order_id, product_id, sales_qty, sales_unit_price)
SELECT
    CONCAT('SOD', RIGHT('000000' + CAST(((o.order_no - 1) * 4 + line_no.line_no) AS VARCHAR(6)), 6)),
    CONCAT('SO', RIGHT('000000' + CAST(o.order_no AS VARCHAR(6)), 6)),
    CONCAT('PRO', RIGHT('0000' + CAST((((o.order_no * 17 + line_no.line_no * 13) - 1) % 80) + 1 AS VARCHAR(4)), 4)),
    CAST(1 + ((o.order_no + line_no.line_no) % 12) AS DECIMAL(12,2)),
    CAST(18 + (((o.order_no * 2) + line_no.line_no) % 22) * 2.25 AS DECIMAL(12,2))
FROM o
CROSS JOIN line_no
WHERE line_no.line_no <= 2 + (o.order_no % 3);

UPDATE so
SET so.order_total_amount = d.total_amt
FROM dbo.sales_order so
JOIN (
    SELECT sales_order_id, SUM(sales_qty * sales_unit_price) AS total_amt
    FROM dbo.sales_detail
    GROUP BY sales_order_id
) d ON d.sales_order_id = so.sales_order_id;

/* =========================
   Validation queries
   ========================= */
SELECT 'sys_role' AS table_name, COUNT(*) AS row_count FROM dbo.sys_role
UNION ALL SELECT 'sys_user', COUNT(*) FROM dbo.sys_user
UNION ALL SELECT 'supplier', COUNT(*) FROM dbo.supplier
UNION ALL SELECT 'ingredient', COUNT(*) FROM dbo.ingredient
UNION ALL SELECT 'purchase_order', COUNT(*) FROM dbo.purchase_order
UNION ALL SELECT 'purchase_detail', COUNT(*) FROM dbo.purchase_detail
UNION ALL SELECT 'warehouse', COUNT(*) FROM dbo.warehouse
UNION ALL SELECT 'inventory', COUNT(*) FROM dbo.inventory
UNION ALL SELECT 'transfer_order', COUNT(*) FROM dbo.transfer_order
UNION ALL SELECT 'transfer_detail', COUNT(*) FROM dbo.transfer_detail
UNION ALL SELECT 'factory', COUNT(*) FROM dbo.factory
UNION ALL SELECT 'product', COUNT(*) FROM dbo.product
UNION ALL SELECT 'recipe', COUNT(*) FROM dbo.recipe
UNION ALL SELECT 'recipe_ingredient', COUNT(*) FROM dbo.recipe_ingredient
UNION ALL SELECT 'work_order', COUNT(*) FROM dbo.work_order
UNION ALL SELECT 'store', COUNT(*) FROM dbo.store
UNION ALL SELECT 'sales_order', COUNT(*) FROM dbo.sales_order
UNION ALL SELECT 'sales_detail', COUNT(*) FROM dbo.sales_detail;

SELECT
    (SELECT COUNT(*) FROM dbo.sys_role) +
    (SELECT COUNT(*) FROM dbo.sys_user) +
    (SELECT COUNT(*) FROM dbo.supplier) +
    (SELECT COUNT(*) FROM dbo.ingredient) +
    (SELECT COUNT(*) FROM dbo.purchase_order) +
    (SELECT COUNT(*) FROM dbo.purchase_detail) +
    (SELECT COUNT(*) FROM dbo.warehouse) +
    (SELECT COUNT(*) FROM dbo.inventory) +
    (SELECT COUNT(*) FROM dbo.transfer_order) +
    (SELECT COUNT(*) FROM dbo.transfer_detail) +
    (SELECT COUNT(*) FROM dbo.factory) +
    (SELECT COUNT(*) FROM dbo.product) +
    (SELECT COUNT(*) FROM dbo.recipe) +
    (SELECT COUNT(*) FROM dbo.recipe_ingredient) +
    (SELECT COUNT(*) FROM dbo.work_order) +
    (SELECT COUNT(*) FROM dbo.store) +
    (SELECT COUNT(*) FROM dbo.sales_order) +
    (SELECT COUNT(*) FROM dbo.sales_detail) AS total_tuple_count;

-- orphan checks (should return 0)
SELECT COUNT(*) AS orphan_purchase_detail
FROM dbo.purchase_detail d
LEFT JOIN dbo.purchase_order o ON o.purchase_order_id = d.purchase_order_id
WHERE o.purchase_order_id IS NULL;

SELECT COUNT(*) AS orphan_sales_detail
FROM dbo.sales_detail d
LEFT JOIN dbo.sales_order o ON o.sales_order_id = d.sales_order_id
WHERE o.sales_order_id IS NULL;

COMMIT TRANSACTION;
