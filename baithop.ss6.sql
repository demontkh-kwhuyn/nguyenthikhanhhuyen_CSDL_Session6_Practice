/*
Để một khách hàng có thể xuất hiện ở nhiều dòng (tương ứng với mỗi hạng sao khác nhau),
 ta cần thực hiện luồng gom nhóm như sau:
Quy tắc Grouping: Phải GROUP BY đồng thời cả user_id và star_rating.
Nếu chỉ group theo user_id: Chi tiêu khách sạn 3 sao và 5 sao sẽ bị cộng dồn thành một con số duy nhất.
Khi group theo cả hai: SQL sẽ tạo ra các "ngăn chứa" riêng biệt cho từng cặp (Khách A - 5 sao), (Khách A - 4 sao).
Data Flow: Users (1) <-> Bookings (N) <-> Hotels (1).
*/
DROP DATABASE IF EXISTS baiTapss6;
CREATE DATABASE baiTapss6;
USE baiTapss6;

-- khách hàng
CREATE TABLE Users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(255)
);

-- khách sạn
CREATE TABLE Hotels (
    id INT PRIMARY KEY AUTO_INCREMENT,
    hotel_name VARCHAR(255),
    star_rating INT 
);

-- đơn đặt phòng
CREATE TABLE Bookings (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    hotel_id INT,
    total_price DECIMAL(15, 2),
    status VARCHAR(50),
    FOREIGN KEY (user_id) REFERENCES Users(id),
    FOREIGN KEY (hotel_id) REFERENCES Hotels(id)
);

-- CHÈN DỮ LIỆU
INSERT INTO Users (full_name) 
VALUES 
	('Nguyễn Văn A'), 
	('Trần Thị B'), 
	('Lê Văn C');

INSERT INTO Hotels (hotel_name, star_rating) 
VALUES 
('Rex Hotel', 5), 
('Novotel', 4), 
('Hanoi Hotel', 3);

INSERT INTO Bookings (user_id, hotel_id, total_price, status) 
VALUES
(1, 1, 30000000, 'COMPLETED'), 
(1, 1, 25000000, 'COMPLETED'), 
(1, 2, 10000000, 'COMPLETED'),
(2, 2, 60000000, 'COMPLETED'),
(3, 1, 55000000, 'CANCELLED'), 
(3, 1, -5000000, 'COMPLETED'), 
(3, 1, 10000000, 'COMPLETED');

SELECT 
    u.full_name AS customer_name,
    h.star_rating,
    SUM(b.total_price) AS total_spent
FROM 
    Users u
JOIN 
    Bookings b ON u.id = b.user_id
JOIN 
    Hotels h ON b.hotel_id = h.id
WHERE 
    b.status = 'COMPLETED' 
    AND b.total_price > 0 -- Chống âm
GROUP BY 
    u.id,           -- Gom theo khách hàng
    h.star_rating   -- Gom theo hạng sao khách sạn
HAVING 
    total_spent > 50000000 -- điều kiện VIP
ORDER BY 
    h.star_rating DESC,    -- 5 sao lên đầu
    total_spent DESC;      -- Chi nhiều hơn đứng trên
