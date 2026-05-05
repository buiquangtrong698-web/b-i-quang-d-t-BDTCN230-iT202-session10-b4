CREATE DATABASE b4_ss10;
USE b4_ss10;

-- 1. Tạo bảng Pharmacy_Inventory
DROP TABLE IF EXISTS Pharmacy_Inventory;
CREATE TABLE Pharmacy_Inventory (
    Inventory_ID INT AUTO_INCREMENT PRIMARY KEY,
    Drug_Name VARCHAR(255),
    Batch_Number VARCHAR(50),
    Expiry_Date DATE,
    Quantity INT
);

-- 2. Chèn dữ liệu mẫu (giả lập vài dòng, thực tế nên chèn hàng triệu dòng)
INSERT INTO Pharmacy_Inventory (Drug_Name, Batch_Number, Expiry_Date, Quantity) VALUES
('Paracetamol', 'B001', '2025-06-30', 100),
('Paracetamol', 'B002', '2024-12-31', 50),
('Amoxicillin', 'A001', '2023-11-15', 200),
('Ibuprofen', 'I001', '2025-01-01', 150);

-- 3. Tạo Index đơn lẻ
CREATE INDEX idx_drug_name ON Pharmacy_Inventory(Drug_Name);
CREATE INDEX idx_expiry_date ON Pharmacy_Inventory(Expiry_Date);

-- 4. Tạo Composite Index (Drug_Name + Expiry_Date)
CREATE INDEX idx_drug_expiry ON Pharmacy_Inventory(Drug_Name, Expiry_Date);

-- 5. Kiểm thử truy vấn
-- a) Truy vấn tìm theo tên thuốc + hạn sử dụng (sẽ dùng Composite Index)
EXPLAIN SELECT * 
FROM Pharmacy_Inventory
WHERE Drug_Name = 'Paracetamol' AND Expiry_Date < '2025-01-01';

-- b) Truy vấn LIKE '%keyword%' (Index sẽ bị vô hiệu hóa)
EXPLAIN SELECT * 
FROM Pharmacy_Inventory
WHERE Drug_Name LIKE '%cin%';

-- Giải thích: Khi dùng LIKE '%keyword%', MySQL không thể sử dụng B-Tree Index 
-- vì dấu % ở đầu khiến không xác định được điểm bắt đầu tìm kiếm.
-- 6. Giải pháp tối ưu LIKE '%keyword%'
-- a) Dùng FULLTEXT Index trên cột Drug_Name
ALTER TABLE Pharmacy_Inventory ADD FULLTEXT idx_fulltext_drug_name(Drug_Name);

-- b) Kiểm thử tìm kiếm bằng MATCH...AGAINST
EXPLAIN SELECT * 
FROM Pharmacy_Inventory
WHERE MATCH(Drug_Name) AGAINST('cin' IN NATURAL LANGUAGE MODE);

