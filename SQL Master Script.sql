-- 1. สร้างฐานข้อมูล (ถ้ายังไม่มี)
CREATE DATABASE IF NOT EXISTS drmyland DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE drmyland;

-- ==========================================
-- 🟢 ส่วนที่ 1: ผู้ใช้งานและลูกค้า
-- ==========================================

-- ตารางผู้ใช้งาน (Login)
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('admin', 'staff') DEFAULT 'staff',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- เพิ่ม User เริ่มต้น (admin/1234)
INSERT IGNORE INTO users (username, password, role) VALUES ('admin', '1234', 'admin');

-- ตารางลูกค้า
CREATE TABLE IF NOT EXISTS customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    points INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================
-- 🟢 ส่วนที่ 2: ระบบปลา (Fish System)
-- ==========================================

CREATE TABLE IF NOT EXISTS fish_species (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    buy_price DECIMAL(10,2) DEFAULT 0,
    sell_min DECIMAL(10,2) DEFAULT 0,
    sell_max DECIMAL(10,2) DEFAULT 0,
    can_take_out BOOLEAN DEFAULT TRUE,
    current_qty INT DEFAULT 0,
    current_weight DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE IF NOT EXISTS fish_log (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fish_id INT,
    weight DECIMAL(5,2),
    angler_name VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================
-- 🟢 ส่วนที่ 3: การเงินและ POS (Finance)
-- ==========================================

-- ตารางการเงิน (อัปเดต: มีสถานะ Void)
CREATE TABLE IF NOT EXISTS finance (
    id INT AUTO_INCREMENT PRIMARY KEY,
    type ENUM('income', 'expense') NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    description VARCHAR(255),
    status ENUM('completed', 'void') DEFAULT 'completed', -- สถานะบิล
    void_reason VARCHAR(255) DEFAULT NULL, -- เหตุผลที่ยกเลิก
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ตารางปิดยอดรายวัน
CREATE TABLE IF NOT EXISTS daily_closings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    closing_date DATE NOT NULL,
    total_income DECIMAL(10,2) DEFAULT 0,
    total_expense DECIMAL(10,2) DEFAULT 0,
    net_balance DECIMAL(10,2) DEFAULT 0,
    closed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ตารางสินค้า
CREATE TABLE IF NOT EXISTS products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category ENUM('ticket', 'bait', 'rental', 'service', 'fish', 'other') NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    description VARCHAR(255)
);

-- ตารางอุปกรณ์หมุนเวียน
CREATE TABLE IF NOT EXISTS equipment (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    total_qty INT DEFAULT 0,
    available_qty INT DEFAULT 0
);

-- ==========================================
-- 🟢 ส่วนที่ 4: ทรัพย์สิน (Assets)
-- ==========================================

CREATE TABLE IF NOT EXISTS assets (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category ENUM('outdoor', 'electrical', 'building', 'garden', 'other') NOT NULL,
    quantity INT DEFAULT 1,
    unit VARCHAR(20) DEFAULT 'ชิ้น',
    price_per_unit DECIMAL(10,2) DEFAULT 0,
    buy_date DATE,
    status ENUM('active', 'repair', 'disposed') DEFAULT 'active'
);

CREATE TABLE IF NOT EXISTS asset_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    asset_id INT,
    action_type ENUM('repair', 'dispose', 'maintenance') NOT NULL,
    cost DECIMAL(10,2) DEFAULT 0,
    description VARCHAR(255),
    log_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================
-- 🛠️ ข้อมูลเริ่มต้น (Seed Data)
-- ==========================================

INSERT IGNORE INTO fish_species (name, sell_min, sell_max) VALUES 
('ปลานิล', 80, 100), ('ปลาสวาย', 50, 70), ('ปลาบึก', 0, 0), ('ปลาช่อน', 160, 200);

INSERT IGNORE INTO products (name, category, price) VALUES 
('บัตร Semi-Buffet', 'ticket', 100),
('บัตร Full Buffet', 'ticket', 450),
('บัตรแมตช์แข่งขัน', 'ticket', 550),
('ขนมปัง/รำ (ถุง)', 'bait', 20),
('ขนมปัง/รำ (ถัง)', 'bait', 50),
('หัวเชื้อ', 'bait', 35),
('เหยื่อสด', 'bait', 40),
('ค่าเช่าคันเบ็ด (ชุดมาตรฐาน)', 'rental', 100),
('เงินมัดจำ: คันเบ็ด', 'ticket', 200),
('เงินมัดจำ: สวิง/กระชัง', 'ticket', 100);

INSERT IGNORE INTO equipment (name, total_qty, available_qty) VALUES 
('คันเบ็ดเช่า', 10, 10), ('สวิงตักปลา', 5, 5), ('กระชังใส่ปลา', 3, 3);

INSERT IGNORE INTO assets (name, category, quantity, price_per_unit, buy_date) VALUES 
('โต๊ะสนาม', 'outdoor', 5, 1000, CURDATE()),
('ร่มสนาม', 'outdoor', 5, 500, CURDATE());

-- คำสั่งพิเศษ: ตรวจสอบและเพิ่มคอลัมน์ status ให้ตาราง finance กรณีที่มีตารางอยู่แล้ว
SET @dbname = DATABASE();
SET @tablename = "finance";
SET @columnname = "status";
SET @preparedStatement = (SELECT IF(
  (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE (table_name = @tablename) AND (table_schema = @dbname) AND (column_name = @columnname)) > 0,
  "SELECT 1",
  "ALTER TABLE finance ADD COLUMN status ENUM('completed', 'void') DEFAULT 'completed', ADD COLUMN void_reason VARCHAR(255) DEFAULT NULL;"
));
PREPARE alterIfNotExists FROM @preparedStatement;
EXECUTE alterIfNotExists;
DEALLOCATE PREPARE alterIfNotExists;