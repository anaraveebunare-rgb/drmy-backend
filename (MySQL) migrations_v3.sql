-- 1. สร้างฐานข้อมูล (ถ้ายังไม่มี)
CREATE DATABASE IF NOT EXISTS drmyland DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE drmyland;

-- 2. ตารางผู้ใช้งาน (สำหรับ Login)
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('admin', 'staff') DEFAULT 'staff',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- เพิ่ม User เริ่มต้น: admin / รหัส 1234
INSERT IGNORE INTO users (username, password, role) VALUES ('admin', '1234', 'admin');

-- 3. ตารางพันธุ์ปลา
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

-- 4. ตารางบันทึกการตกปลา
CREATE TABLE IF NOT EXISTS fish_log (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fish_id INT,
    weight DECIMAL(5,2),
    angler_name VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 5. ตารางลูกค้า
CREATE TABLE IF NOT EXISTS customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 6. ตารางการเงิน (รายรับ-รายจ่าย)
CREATE TABLE IF NOT EXISTS finance (
    id INT AUTO_INCREMENT PRIMARY KEY,
    type ENUM('income', 'expense') NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    description VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 7. ตารางสรุปยอดปิดวัน
CREATE TABLE IF NOT EXISTS daily_closings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    closing_date DATE NOT NULL,
    total_income DECIMAL(10,2) DEFAULT 0,
    total_expense DECIMAL(10,2) DEFAULT 0,
    net_balance DECIMAL(10,2) DEFAULT 0,
    closed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 8. ตารางสินค้าและบริการ (POS)
CREATE TABLE IF NOT EXISTS products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category ENUM('ticket', 'bait', 'rental', 'service', 'other') NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    description VARCHAR(255)
);

-- 9. ตารางอุปกรณ์ (Asset ที่หมุนเวียน เช่น เบ็ดเช่า)
CREATE TABLE IF NOT EXISTS equipment (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    total_qty INT DEFAULT 0,
    available_qty INT DEFAULT 0
);

-- 10. ตารางทรัพย์สินถาวร (โต๊ะ, เก้าอี้, แอร์)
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

-- =============================================
-- ข้อมูลเริ่มต้น (Seed Data)
-- =============================================

-- ปลา
INSERT IGNORE INTO fish_species (name, sell_min, sell_max) VALUES 
('ปลานิล', 80, 100), ('ปลาสวาย', 50, 70), ('ปลาบึก', 0, 0);

-- สินค้า
INSERT IGNORE INTO products (name, category, price) VALUES 
('บัตร Semi-Buffet', 'ticket', 100),
('บัตร Full Buffet', 'ticket', 450),
('ขนมปัง/รำ (ถุง)', 'bait', 20),
('หัวเชื้อ', 'bait', 35),
('ค่าเช่าคันเบ็ด (ชุดมาตรฐาน)', 'rental', 100),
('เงินมัดจำ: คันเบ็ด', 'ticket', 200),
('ยืมสวิงตักปลา (ฟรี)', 'rental', 0);

-- อุปกรณ์เช่า
INSERT IGNORE INTO equipment (name, total_qty, available_qty) VALUES 
('คันเบ็ดเช่า', 10, 10), ('สวิง', 5, 5);

-- ทรัพย์สิน
INSERT IGNORE INTO assets (name, category, quantity, price_per_unit, buy_date) VALUES 
('โต๊ะสนาม', 'outdoor', 5, 1000, CURDATE()),
('ร่มสนาม', 'outdoor', 5, 500, CURDATE());