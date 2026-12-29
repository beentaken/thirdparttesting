USE mysql_test;

CREATE TABLE IF NOT EXISTS employees (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    department VARCHAR(100)
);

INSERT INTO employees (name, department)
VALUES
    ('John', 'IT'),
    ('Mary', 'HR');

-- Test data for the two MySQL problems (rebuilt from the screenshots)
CREATE DATABASE IF NOT EXISTS hr_test;
USE hr_test;

-- ===== Problem 1: Combining Successful and Failed Transactions =====
DROP TABLE IF EXISTS transactions;
CREATE TABLE transactions (
  id INT PRIMARY KEY,
  amount DECIMAL(6,2),
  status ENUM('success','failure'),
  failure_reason VARCHAR(255)
);
INSERT INTO transactions (id, amount, status, failure_reason) VALUES
(16, 924.85, 'failure', NULL),
(19, 882.20, 'failure', NULL),
(18, 274.07, 'failure', NULL),
(14, 810.33, 'failure', 'Expired card'),
(10, 789.97, 'failure', 'Expired card'),
(9,  450.28, 'failure', 'Expired card'),
(8,  815.06, 'failure', 'Insufficient funds'),
(5,  451.85, 'failure', 'Insufficient funds'),
(1,  880.08, 'failure', 'Invalid card number'),
(2,  573.41, 'failure', 'Invalid card number'),
(4,  695.50, 'failure', 'Transaction declined'),
(3,  671.20, 'failure', 'Transaction declined'),
(20, 61.06,  'failure', 'Transaction declined'),
(12, 837.35, 'success', NULL),
(7,  731.64, 'success', NULL),
(17, 596.57, 'success', NULL),
(11, 517.17, 'success', NULL),
(6,  305.49, 'success', NULL),
(13, 124.52, 'success', NULL),
(15, 117.88, 'success', NULL);
-- Expected:
-- failure | 13 | 8279.86 | Expired card,Transaction declined,Unknown,Insufficient funds,Invalid card number
-- success |  7 | 3230.62 | N/A

-- ===== Problem 2: E-commerce Warehouse Stock & Returns =====
DROP TABLE IF EXISTS returns;
DROP TABLE IF EXISTS stocks;
DROP TABLE IF EXISTS products;
CREATE TABLE products (id INT PRIMARY KEY, title VARCHAR(255) UNIQUE);
CREATE TABLE stocks  (product_id INT, quantity INT, FOREIGN KEY (product_id) REFERENCES products(id));
CREATE TABLE returns (product_id INT, dt VARCHAR(19), FOREIGN KEY (product_id) REFERENCES products(id));

INSERT INTO products VALUES (1,'Sleek Widget'),(2,'Gizmo Deluxe'),(3,'Techy Gadget');
INSERT INTO stocks VALUES (1,80),(2,56),(3,13);
INSERT INTO returns VALUES
(1,'2023-07-28 14:58:52'),(1,'2023-07-30 05:48:25'),(1,'2023-07-12 00:51:37'),
(1,'2023-07-26 06:48:08'),(1,'2023-07-21 02:42:05'),(1,'2023-07-18 00:50:34'),
(2,'2023-07-25 00:42:58'),(2,'2023-07-02 00:51:43'),(2,'2023-07-08 14:55:06'),
(2,'2023-07-07 15:46:06'),(3,'2023-07-23 20:28:16'),
(1,'2023-06-25 06:09:15'),(1,'2023-06-16 22:17:02'),(1,'2023-08-01 23:44:05'),
(2,'2023-08-13 01:02:59'),(2,'2023-08-01 14:44:02'),(2,'2023-06-21 23:10:35'),
(3,'2023-06-28 22:27:09'),(3,'2023-08-07 03:26:07'),(3,'2023-08-12 02:28:19');
-- Expected:
-- 1 | Sleek Widget | 80 | 6
-- 2 | Gizmo Deluxe | 56 | 4
-- 3 | Techy Gadget | 13 | 1
-- The app user from .env (MYSQL_USER) only gets mysql_test automatically; give it hr_test too
GRANT ALL PRIVILEGES ON hr_test.* TO 'mysqluser'@'%';
FLUSH PRIVILEGES;
