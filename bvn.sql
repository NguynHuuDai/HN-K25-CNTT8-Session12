CREATE DATABASE IF NOT EXISTS HotelManagement;
USE HotelManagement;

CREATE TABLE Guests (
    guest_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    points INT DEFAULT 0 CHECK (points >= 0)
);

CREATE TABLE Guest_Profiles (
    profile_id INT PRIMARY KEY,
    guest_id INT NOT NULL,
    address VARCHAR(255),
    birthday DATE,
    national_id VARCHAR(50) UNIQUE NOT NULL,
    FOREIGN KEY (guest_id) REFERENCES Guests(guest_id)
);

CREATE TABLE Rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    room_name VARCHAR(50) NOT NULL,
    room_type ENUM('Standard', 'Deluxe', 'Suite') NOT NULL,
    price_per_night DECIMAL(15, 2) NOT NULL CHECK (price_per_night > 0),
    room_status ENUM('Available', 'Occupied', 'Maintenance') DEFAULT 'Available'
);

CREATE TABLE Bookings (
    booking_id INT PRIMARY KEY,
    guest_id INT NOT NULL,
    room_id INT,
    check_in_date DATETIME NOT NULL,
    check_out_date DATETIME NOT NULL,
    total_charge DECIMAL(15, 2) NOT NULL,
    booking_status ENUM('Pending', 'Completed', 'Cancelled') DEFAULT 'Pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (guest_id) REFERENCES Guests(guest_id),
    FOREIGN KEY (room_id) REFERENCES Rooms(room_id)
);

CREATE TABLE Room_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    action_type ENUM('Check-in', 'Check-out', 'Maintenance', 'Cancelled') NOT NULL,
    change_note TEXT,
    logged_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (room_id) REFERENCES Rooms(room_id)
);

INSERT INTO Guests (guest_id, full_name, email, phone, points) VALUES
(1, 'Nguyen Van A', 'anv@gmail.com', '901234567', 150),
(2, 'Tran Thi B', 'btt@gmail.com', '912345678', 500),
(3, 'Le Van C', 'cle@yahoo.com', '922334455', 0),
(4, 'Pham Minh D', 'dpham@hotmail.com', '933445566', 1000),
(5, 'Hoang Anh E', 'ehoang@gmail.com', '944556677', 20);

INSERT INTO Guest_Profiles (profile_id, guest_id, address, birthday, national_id) VALUES
(101, 1, '123 Le Loi, Q1, HCM', '1990-05-15', '1234'),
(102, 2, '456 Nguyen Hue, Q1, HCM', '1985-10-20', '2345'),
(103, 3, '789 Phan Chu Trinh, Da Nang', '1995-12-01', '3456'),
(104, 4, '101 Hoang Hoa Tham, Ha Noi', '1988-03-25', '4567'),
(105, 5, '202 Tran Hung Dao, Can Tho', '2000-07-10', '5678');

INSERT INTO Rooms (room_id, room_name, room_type, price_per_night, room_status) VALUES
(1, 'Room 101', 'Standard', 1000000.00, 'Available'),
(2, 'Room 202', 'Deluxe', 500000.00, 'Occupied'),
(3, 'Room 303', 'Suite', 5000000.00, 'Available'),
(4, 'Room 104', 'Standard', 0.01, 'Occupied'),
(5, 'Room 205', 'Deluxe', 2000000.00, 'Maintenance');

INSERT INTO Bookings (booking_id, guest_id, room_id, check_in_date, check_out_date, total_charge, booking_status) VALUES
(1001, 1, 1, '2023-11-15 10:30:00', '2023-11-18 12:00:00', 35500000.00, 'Completed'),
(1002, 2, 2, '2023-12-01 14:20:00', '2023-12-04 12:00:00', 28000000.00, 'Completed'),
(1003, 1, 3, '2024-01-10 09:15:00', '2024-01-11 12:00:00', 500000.00, 'Pending'),
(1004, 3, 4, '2023-05-20 16:45:00', '2023-05-22 12:00:00', 7000000.00, 'Cancelled'),
(1005, 4, 5, '2024-01-18 11:00:00', '2024-01-20 12:00:00', 1200000.00, 'Completed');

INSERT INTO Room_Log (log_id, room_id, action_type, change_note, logged_at) VALUES
(1, 1, 'Check-in', 'Guest checked in', '2013-10-01 00:00:00'),
(2, 1, 'Check-out', 'Guest checked out', '2023-11-15 00:00:00'),
(3, 4, 'Maintenance', 'Room reported as damaged', '2023-11-20 00:00:00'),
(4, 2, 'Check-in', 'New guest arrival', '2013-11-25 00:00:00'),
(5, 3, 'Maintenance', 'Schedule maintenance', '2023-12-01 00:00:00');
SET sql_safe_updates = 0;
UPDATE Guests 
SET points = points + 200 
WHERE email LIKE '%@gmail.com';

DELETE FROM Room_Log 
WHERE logged_at < '2023-11-10 00:00:00';

SELECT room_name, price_per_night, room_status 
FROM Rooms 
WHERE price_per_night > 1000000 OR room_status = 'Maintenance' OR room_type = 'Suite';

SELECT full_name, email 
FROM Guests 
WHERE email LIKE '%@gmail.com' AND points BETWEEN 50 AND 300;

SELECT booking_id, guest_id, check_in_date, check_out_date, total_charge, booking_status
FROM Bookings 
ORDER BY total_charge DESC 
LIMIT 3 OFFSET 1;

SELECT 
    g.full_name,
    gp.national_id,
    b.booking_id,
    b.check_in_date,
    b.total_charge
FROM Bookings b
JOIN Guests g ON b.guest_id = g.guest_id
JOIN Guest_Profiles gp ON g.guest_id = gp.guest_id;

SELECT 
    g.guest_id,
    g.full_name,
    SUM(b.total_charge) AS total_payment
FROM Bookings b
JOIN Guests g ON b.guest_id = g.guest_id
WHERE b.booking_status = 'Completed'
GROUP BY g.guest_id, g.full_name
HAVING SUM(b.total_charge) > 20000000;

SELECT r.* FROM Rooms r
WHERE r.room_id IN (
    SELECT DISTINCT room_id 
    FROM Bookings 
    WHERE booking_status = 'Completed'
)
ORDER BY r.price_per_night DESC 
LIMIT 1;

CREATE INDEX idx_booking_status_date ON Bookings (booking_status, created_at);

CREATE VIEW vw_guest_booking_stats AS
SELECT 
    g.full_name AS guest_name,
    COUNT(b.booking_id) AS total_bookings,
    SUM(CASE WHEN b.booking_status <> 'Cancelled' THEN b.total_charge ELSE 0 END) AS total_paid_amount
FROM Guests g
LEFT JOIN Bookings b ON g.guest_id = b.guest_id
GROUP BY g.guest_id, g.full_name;

DELIMITER //
CREATE PROCEDURE sp_get_all_rooms()
BEGIN
    SELECT * FROM Rooms;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_get_room_by_id(IN p_room_id INT)
BEGIN
    SELECT * FROM Rooms WHERE room_id = p_room_id;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_add_room(
    IN p_room_name VARCHAR(50),
    IN p_room_type VARCHAR(20),
    IN p_price_per_night DECIMAL(15,2),
    IN p_room_status VARCHAR(20)
)
BEGIN
    INSERT INTO Rooms (room_name, room_type, price_per_night, room_status)
    VALUES (p_room_name, p_room_type, p_price_per_night, p_room_status);
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_update_room(
    IN p_room_id INT,
    IN p_room_name VARCHAR(50),
    IN p_room_type VARCHAR(20),
    IN p_price_per_night DECIMAL(15,2),
    IN p_room_status VARCHAR(20)
)
BEGIN
    UPDATE Rooms 
    SET room_name = p_room_name,
        room_type = p_room_type,
        price_per_night = p_price_per_night,
        room_status = p_room_status
    WHERE room_id = p_room_id;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_delete_room(IN p_room_id INT)
BEGIN
    DECLARE v_count INT;
    SELECT COUNT(*) INTO v_count FROM Bookings WHERE room_id = p_room_id;
    IF v_count = 0 THEN
        DELETE FROM Rooms WHERE room_id = p_room_id;
    END IF;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_get_room_status(
    IN p_room_id INT,
    OUT p_message VARCHAR(100)
)
BEGIN
    DECLARE v_status VARCHAR(20);
    SELECT room_status INTO v_status FROM Rooms WHERE room_id = p_room_id;
    IF v_status = 'Available' THEN
        SET p_message = 'Phòng trống';
    ELSEIF v_status = 'Occupied' THEN
        SET p_message = 'Đang có khách';
    ELSEIF v_status = 'Maintenance' THEN
        SET p_message = 'Bảo trì';
    ELSE
        SET p_message = 'Không xác định';
    END IF;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_cancel_booking(IN p_booking_id INT)
BEGIN
    DECLARE v_room_id INT;
    
    SELECT room_id INTO v_room_id FROM Bookings WHERE booking_id = p_booking_id;
    
    UPDATE Bookings 
    SET booking_status = 'Cancelled' 
    WHERE booking_id = p_booking_id;
    
    UPDATE Rooms 
    SET room_status = 'Available' 
    WHERE room_id = v_room_id;
    
    INSERT INTO Room_Log (room_id, action_type, change_note, logged_at)
    VALUES (v_room_id, 'Cancelled', CONCAT('Hủy đặt phòng số: ', p_booking_id), NOW());
END //
DELIMITER ;