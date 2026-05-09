
-- Create DB + Use

CREATE DATABASE IF NOT EXISTS SileenSystem;
USE SileenSystem;


-- Reset (Drop)

SET FOREIGN_KEY_CHECKS = 0;

-- Drop tables (children -> parents)
DROP TABLE IF EXISTS customer_user_accounts;
DROP TABLE IF EXISTS returns;
DROP TABLE IF EXISTS sale_items;
DROP TABLE IF EXISTS invoices;
DROP TABLE IF EXISTS sales_orders;

DROP TABLE IF EXISTS stock_movements;
DROP TABLE IF EXISTS purchase_order_items;
DROP TABLE IF EXISTS purchase_orders;

DROP TABLE IF EXISTS stock_items;     -- boutique items
DROP TABLE IF EXISTS items;           -- original items
DROP TABLE IF EXISTS categories;

DROP TABLE IF EXISTS warehouses;
DROP TABLE IF EXISTS customers;

DROP TABLE IF EXISTS user_accounts;
DROP TABLE IF EXISTS staff;
DROP TABLE IF EXISTS managers;
DROP TABLE IF EXISTS branches;

SET FOREIGN_KEY_CHECKS = 1;


-- (A) Original System Tables



-- 1) Branches

CREATE TABLE branches (
  branch_id       INT AUTO_INCREMENT PRIMARY KEY,
  name            VARCHAR(100) NOT NULL,
  location        VARCHAR(200) NOT NULL,
  contact_person  VARCHAR(100)
);


-- 2) Warehouses

CREATE TABLE warehouses (
  warehouse_id  INT AUTO_INCREMENT PRIMARY KEY,
  branch_id     INT NOT NULL,
  name          VARCHAR(100) NOT NULL,
  location      VARCHAR(200) NOT NULL,
  capacity      INT,
  FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
    ON UPDATE CASCADE
    ON DELETE NO ACTION
);


-- 3) Managers

CREATE TABLE managers (
  manager_id    INT AUTO_INCREMENT PRIMARY KEY,
  branch_id     INT NOT NULL,
  name          VARCHAR(100) NOT NULL,
  role          VARCHAR(50),
  email         VARCHAR(150),
  phone_number  VARCHAR(30),
  FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
    ON UPDATE CASCADE
    ON DELETE NO ACTION
);


-- 4) Staff

CREATE TABLE staff (
  staff_id     INT AUTO_INCREMENT PRIMARY KEY,
  branch_id    INT NOT NULL,
  manager_id   INT,
  name         VARCHAR(100) NOT NULL,
  role         VARCHAR(50),
  phone        VARCHAR(30),
  email        VARCHAR(150),
  FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
    ON UPDATE CASCADE
    ON DELETE NO ACTION,
  FOREIGN KEY (manager_id) REFERENCES managers(manager_id)
    ON UPDATE CASCADE
    ON DELETE SET NULL
);


-- 5) User Accounts (Admin / Customer)

CREATE TABLE user_accounts (
  user_id       INT AUTO_INCREMENT PRIMARY KEY,
  staff_id      INT,
  username      VARCHAR(50) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role          VARCHAR(20) NOT NULL,  -- Admin / Customer
  FOREIGN KEY (staff_id) REFERENCES staff(staff_id)
    ON UPDATE CASCADE
    ON DELETE SET NULL
);


-- 6) Purchase Orders (NO warehouse_id)

CREATE TABLE purchase_orders (
  purchase_order_id  INT AUTO_INCREMENT PRIMARY KEY,
  staff_id           INT,
  order_date         DATE NOT NULL,
  total_amount       DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  status             VARCHAR(30) NOT NULL,
  FOREIGN KEY (staff_id) REFERENCES staff(staff_id)
    ON UPDATE CASCADE
    ON DELETE SET NULL
);


-- 7) Categories

CREATE TABLE categories (
  category_id   INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(100) NOT NULL,
  description   VARCHAR(255),
  image_path    VARCHAR(255)
);


-- 8) Items (Original)

CREATE TABLE items (
  item_id        INT AUTO_INCREMENT PRIMARY KEY,
  name           VARCHAR(150) NOT NULL,
  unit_price     DECIMAL(12,2) NOT NULL,
  stock_quantity INT NOT NULL DEFAULT 0,
  category_id    INT,
  FOREIGN KEY (category_id) REFERENCES categories(category_id)
    ON UPDATE CASCADE
    ON DELETE SET NULL
);


-- 9) Purchase Order Items (Ternary)

CREATE TABLE purchase_order_items (
  purchase_order_id INT NOT NULL,
  item_id           INT NOT NULL,
  warehouse_id      INT NOT NULL,
  quantity          INT NOT NULL,
  unit_price        DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (purchase_order_id, item_id, warehouse_id),
  FOREIGN KEY (purchase_order_id) REFERENCES purchase_orders(purchase_order_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  FOREIGN KEY (item_id) REFERENCES items(item_id)
    ON UPDATE CASCADE
    ON DELETE NO ACTION,
  FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
    ON UPDATE CASCADE
    ON DELETE NO ACTION
);




-- (B) Boutique Tables (Sales side)



-- 11) Customers

CREATE TABLE customers (
  customer_id          INT AUTO_INCREMENT PRIMARY KEY,
  name                 VARCHAR(255) NOT NULL,
  contact_information  VARCHAR(255),
  address              TEXT,
  email                VARCHAR(255) UNIQUE
);


-- 12) Customer <-> User Accounts (N:M)

CREATE TABLE customer_user_accounts (
  customer_id INT NOT NULL,
  user_id     INT NOT NULL,
  PRIMARY KEY (customer_id, user_id),
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  FOREIGN KEY (user_id) REFERENCES user_accounts(user_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE
);


-- 13) Stock Items (Boutique)  (uses same categories + warehouses)

CREATE TABLE stock_items (
  item_id        INT AUTO_INCREMENT PRIMARY KEY,
  name           VARCHAR(255) NOT NULL,
  description    TEXT,
  unit_price     DECIMAL(10,2) NOT NULL,
  stock_quantity INT NOT NULL DEFAULT 0,
  import_date    DATE,
  category_id    INT,
  warehouse_id   INT,
  image_path     VARCHAR(255),
  FOREIGN KEY (category_id) REFERENCES categories(category_id)
    ON UPDATE CASCADE
    ON DELETE SET NULL,
  FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
    ON UPDATE CASCADE
    ON DELETE SET NULL
);


-- 14) Stock Movements (Moved here to reference stock_items)

CREATE TABLE stock_movements (
  movement_id     INT AUTO_INCREMENT PRIMARY KEY,
  item_id         INT NOT NULL,
  warehouse_id    INT NOT NULL,
  movement_type   VARCHAR(10) NOT NULL,      -- IN / OUT
  quantity        INT NOT NULL,
  movement_date   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  reference_type  VARCHAR(30),
  reference_id    INT,
  FOREIGN KEY (item_id) REFERENCES stock_items(item_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  FOREIGN KEY (warehouse_id) REFERENCES warehouses(warehouse_id)
    ON UPDATE CASCADE
    ON DELETE NO ACTION
);


-- 14) Sales Orders (with branch_id + staff_id)

CREATE TABLE sales_orders (
  sales_order_id  INT AUTO_INCREMENT PRIMARY KEY,
  customer_id     INT,
  branch_id       INT NOT NULL,
  staff_id        INT,
  order_date      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status          VARCHAR(50) NOT NULL DEFAULT 'Pending',
  total_amount    DECIMAL(10,2) NOT NULL DEFAULT 0.00,

  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
    ON UPDATE CASCADE
    ON DELETE SET NULL,

  FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
    ON UPDATE CASCADE
    ON DELETE NO ACTION,

  FOREIGN KEY (staff_id) REFERENCES staff(staff_id)
    ON UPDATE CASCADE
    ON DELETE SET NULL
) AUTO_INCREMENT=11001;


-- 15) Invoices (1:1 with SalesOrders)

CREATE TABLE invoices (
  invoice_id      INT AUTO_INCREMENT PRIMARY KEY,
  sales_order_id  INT UNIQUE,
  invoice_date    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  amount          DECIMAL(10,2) NOT NULL,
  tax             DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  payment_status  VARCHAR(50) NOT NULL DEFAULT 'Unpaid',
  FOREIGN KEY (sales_order_id) REFERENCES sales_orders(sales_order_id)
    ON UPDATE CASCADE
    ON DELETE NO ACTION
) AUTO_INCREMENT=5001;


-- 16) Sale Items

CREATE TABLE sale_items (
  sale_item_id    INT AUTO_INCREMENT PRIMARY KEY,
  sales_order_id  INT NOT NULL,
  item_id         INT NOT NULL, -- references stock_items
  quantity        INT NOT NULL,
  unit_price      DECIMAL(10,2) NOT NULL,
  discount        DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  FOREIGN KEY (sales_order_id) REFERENCES sales_orders(sales_order_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  FOREIGN KEY (item_id) REFERENCES stock_items(item_id)
    ON UPDATE CASCADE
    ON DELETE NO ACTION
);


-- 17) Returns

CREATE TABLE returns (
  return_id      INT AUTO_INCREMENT PRIMARY KEY,
  sales_order_id INT NOT NULL,
  item_id        INT NOT NULL, -- references stock_items
  return_date    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  quantity       INT NOT NULL,
  reason         TEXT,
  status         VARCHAR(50) NOT NULL DEFAULT 'Requested',
  FOREIGN KEY (sales_order_id) REFERENCES sales_orders(sales_order_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  FOREIGN KEY (item_id) REFERENCES stock_items(item_id)
    ON UPDATE CASCADE
    ON DELETE NO ACTION
);


-- Insert Data: Branches

INSERT INTO branches (name, location, contact_person) VALUES
('Ramallah Branch', 'Ramallah', 'Saleh'),
('Nablus Branch', 'Nablus', 'Anwar');


-- Insert Data: Warehouses

INSERT INTO warehouses (branch_id, name, location, capacity) VALUES
(1, 'Main Warehouse', 'Ramallah', 1000),
(2, 'North Warehouse', 'Nablus', 700);


-- Insert Data: Managers

INSERT INTO managers (branch_id, name, role, email, phone_number) VALUES
(1, 'Saleh Manager', 'Branch Manager', 'saleh.manager@company.com', '0599001122'),
(2, 'Anwar Manager', 'Branch Manager', 'anwar.manager@company.com', '0599887766');


-- Insert Data: Staff

INSERT INTO staff (branch_id, manager_id, name, role, phone, email) VALUES
(1, 1, 'Saleh', 'Admin', '0599111111', 'saleh@company.com'),
(2, 2, 'Anwar', 'Admin', '0599222222', 'anwar@company.com');


-- Insert Data: User Accounts (ONLY 2 Admins)

INSERT INTO user_accounts (staff_id, username, password_hash, role) VALUES
(1, 'saleh', 'hash_saleh_123', 'Admin'),
(2, 'anwar', 'hash_anwar_123', 'Admin');


-- Insert Data: Customers

INSERT INTO customers (name, contact_information, address, email) VALUES
('Ahmad Ali', '0599001122', 'Ramallah', 'ahmad@example.com'),
('Sara Hasan', '0599887766', 'Nablus', 'sara@example.com'),
('Omar Khaled', '0566778899', 'Hebron', 'omar@example.com');


-- Insert Data: Link Customers <-> User Accounts (N:M)
INSERT INTO customer_user_accounts (customer_id, user_id) VALUES
(1, 1),
(2, 2);


-- Insert Data: Categories

INSERT INTO categories (name, description, image_path) VALUES
('Dresses', 'Modest long women dresses', 'images/categories/dress_cat.png'),
('Skirts', 'Long and modest skirts', 'images/categories/skirt.png'),
('Blouses', 'Long sleeve women blouses', 'images/categories/blouse.png'),
('Pants', 'Wide and modest pants', 'images/categories/pants.png'),
('Hijabs', 'Hijabs and scarves', 'images/categories/hijab.png'),
('Jackets', 'Long jackets and coats', 'images/categories/jacket.png'),
('Accessories', 'Women fashion accessories', 'images/categories/accessory.png');


-- Insert Data: Items (Original items table)

INSERT INTO items (name, unit_price, stock_quantity, category_id) VALUES
('Long Modest Dress', 180.00, 0, 1),
('Wide Fabric Skirt', 120.00, 0, 2),
('Cotton Long Sleeve Blouse', 90.00, 0, 3),
('Wide Fabric Pants', 110.00, 0, 4),
('Chiffon Hijab', 40.00, 0, 5),
('Long Winter Jacket', 250.00, 0, 6),
('Women Handbag', 150.00, 0, 7);


-- Insert Data: Purchase Orders

INSERT INTO purchase_orders (staff_id, order_date, total_amount, status) VALUES
(1, '2024-01-10', 1000.00, 'Completed'),
(2, '2024-02-05', 800.00, 'Completed');


-- Insert Data: Purchase Order Items (Ternary)

INSERT IGNORE INTO purchase_order_items (purchase_order_id, item_id, warehouse_id, quantity, unit_price) VALUES
(1, 1, 1, 5, 180.00),
(1, 5, 1, 10, 40.00),
(2, 3, 2, 8, 90.00),
(2, 6, 2, 4, 250.00);


-- Insert Data: Stock Items (Boutique Products)

INSERT INTO stock_items (name, description, stock_quantity, unit_price, category_id, image_path, import_date, warehouse_id) VALUES
-- Skirt Products (category_id = 1) - Note: Categories IDs might be shifted based on insertion order, assuming Skirts=2 based on previous inserts
('Pleated Midi Skirt', 'Elegant black pleated midi skirt', 15, 89.99, 2, 'images/products/skirt_1.png', '2024-03-01', 1),
('A-Line Long Skirt', 'Classic beige A-line long skirt', 12, 79.99, 2, 'images/products/skirt_2.png', '2024-03-02', 1),
('Pencil Skirt', 'Professional black pencil skirt', 20, 65.00, 2, 'images/products/skirt_1.png', '2024-03-03', 1),

-- Dress Products (category_id = 2) - Assuming Dresses=1
('Silk Evening Dress', 'Premium silk evening dress in soft pink', 10, 250.00, 1, 'images/products/dress_1.png', '2024-03-04', 1),
('Emerald Green Dress', 'Elegant emerald green satin dress', 8, 280.00, 1, 'images/products/green_dress.png', '2024-03-05', 1),
('Classic Beige Dress', 'Timeless beige long dress', 15, 199.00, 1, 'images/products/dress_1.png', '2024-03-06', 1),

-- Hijab Products (category_id = 3) - Assuming Hijabs=5 from lines 381
('Chiffon Premium Hijab', 'Soft cream chiffon hijab', 50, 35.00, 5, 'images/products/hijab_1.png', '2024-03-07', 2),
('Jersey Cotton Hijab', 'Comfortable dusty rose jersey hijab', 40, 28.00, 5, 'images/products/hijab_1.png', '2024-03-08', 2),
('Silk Blend Hijab', 'Luxurious silk blend hijab in beige', 30, 55.00, 5, 'images/products/hijab_1.png', '2024-03-09', 2),

-- Jacket Products (category_id = 4) - Assuming Jackets=6
('Wool Blazer', 'Classic beige wool blazer', 8, 189.00, 6, 'images/products/jacket_1.png', '2024-03-10', 2),
('Leather Jacket', 'Trendy black leather jacket', 6, 250.00, 6, 'images/products/jacket_1.png', '2024-03-11', 2),
('Trench Coat', 'Elegant camel trench coat', 10, 220.00, 6, 'images/products/jacket_1.png', '2024-03-12', 2),

-- Accessory Products (category_id = 5) - Assuming Accessories=7
('Gold Hoop Earrings', 'Elegant gold hoop earrings', 25, 45.00, 7, 'images/products/accessory_1.png', '2024-03-13', 1),
('Designer Handbag', 'Premium beige leather handbag', 5, 350.00, 7, 'images/products/accessory_1.png', '2024-03-14', 1),
('Pearl Necklace', 'Classic freshwater pearl necklace', 15, 125.00, 7, 'images/products/accessory_1.png', '2024-03-15', 1);


-- Transaction Data (Sample with Auto-Increment IDs)


-- 1. Stock Movements (Initial stock in)
INSERT INTO stock_movements (item_id, warehouse_id, movement_type, quantity, movement_date, reference_type, reference_id) VALUES
(1, 1, 'IN', 5, NOW(), 'InitialStock', 1),
(5, 1, 'IN', 10, NOW(), 'InitialStock', 1),
(3, 2, 'IN', 8, NOW(), 'InitialStock', 2),
(6, 2, 'IN', 4, NOW(), 'InitialStock', 2);


-- Transaction Data (Sample with Auto-Increment IDs)


-- 1. Stock Movements (Initial stock in)
INSERT INTO stock_movements (item_id, warehouse_id, movement_type, quantity, movement_date, reference_type, reference_id) VALUES
(1, 1, 'IN', 5, NOW(), 'InitialStock', 1),
(5, 1, 'IN', 10, NOW(), 'InitialStock', 1),
(3, 2, 'IN', 8, NOW(), 'InitialStock', 2),
(6, 2, 'IN', 4, NOW(), 'InitialStock', 2);

-- 2. Sales Orders (Starting at 11001)
INSERT INTO sales_orders (sales_order_id, customer_id, branch_id, staff_id, status, total_amount) VALUES
(11001, 1, 1, 1, 'Completed', 310.00),
(11002, 2, 2, 2, 'Pending', 100.00),
(11003, 3, 2, 2, 'Completed', 144.00);

-- 3. Invoices (Starting at 5001)
INSERT INTO invoices (invoice_id, sales_order_id, amount, tax, payment_status) VALUES
(5001, 11001, 310.00, 46.50, 'Paid'),
(5002, 11002, 100.00, 15.00, 'Unpaid'),
(5003, 11003, 144.00, 21.60, 'Paid');

-- 4. Sale Items (Linked to 11001, 11002, 11003)
INSERT INTO sale_items (sales_order_id, item_id, quantity, unit_price, discount) VALUES
(11001, 1, 1, 220.00, 0.00),
(11001, 5, 2, 45.00, 0.00),
(11002, 3, 1, 100.00, 0.00),
(11003, 7, 1, 160.00, 10.00);

-- 5. Returns (Linked to 11001, 11003)
INSERT INTO returns (sales_order_id, item_id, quantity, reason, status) VALUES
(11001, 5, 1, 'Color not suitable', 'Requested'),
(11003, 7, 1, 'Size not suitable', 'Approved');



-- Quick Check

SELECT * FROM user_accounts;

SELECT 1 FROM customer_user_accounts
WHERE user_id = 3 AND customer_id = (
    SELECT customer_id FROM sales_orders WHERE sales_order_id = 11001
);

-- Query 7: (Best Sellers) - GROUP BY + SUM + INNER JOIN
-- Used in: Home Page (Featured Products)
SELECT s.item_id, s.name, s.image_path, s.unit_price,
       SUM(si.quantity) AS total_sold
FROM stock_items s
INNER JOIN sale_items si ON s.item_id = si.item_id
GROUP BY s.item_id, s.name, s.image_path, s.unit_price
ORDER BY total_sold DESC
LIMIT 4;

SELECT * FROM stock_items;
SELECT * FROM sales_orders;
SELECT * FROM sale_items;
SELECT * FROM items;
SELECT * FROM stock_movements;
SELECT * FROM Warehouses;
SELECT * FROM categories;
SELECT * FROM Invoices;
SELECT * FROM returns;