-- =====================================
-- XÓA DATABASE CŨ
-- =====================================

DROP DATABASE IF EXISTS Clinic_Appointment_System;

CREATE DATABASE Clinic_Appointment_System;

USE Clinic_Appointment_System;

-- =====================================
-- BẢNG DOCTORS
-- =====================================

CREATE TABLE Doctors (
    doctor_id INT PRIMARY KEY AUTO_INCREMENT,
    doctor_name VARCHAR(100) NOT NULL
);

-- =====================================
-- BẢNG APPOINTMENTS
-- =====================================

CREATE TABLE Appointments (
    appointment_id INT PRIMARY KEY AUTO_INCREMENT,

    doctor_id INT NOT NULL,

    patient_name VARCHAR(100) NOT NULL,

    appointment_time DATETIME NOT NULL,

    status VARCHAR(20) DEFAULT 'Pending',

    FOREIGN KEY (doctor_id)
    REFERENCES Doctors(doctor_id)
);

-- =====================================
-- THÊM DOCTORS
-- =====================================

INSERT INTO Doctors(doctor_name)
VALUES
('Nguyen Van A'),
('Tran Thi B');

-- =====================================
-- TRIGGER INSERT
-- =====================================

DELIMITER $$

CREATE TRIGGER trg_check_double_booking_insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN

    DECLARE total_conflict INT;

    SELECT COUNT(*)
    INTO total_conflict
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id
        AND appointment_time = NEW.appointment_time
        AND status <> 'Cancelled';

    IF total_conflict > 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Loi: Bac si da co lich hen vao khung gio nay';

    END IF;

END$$

DELIMITER ;

-- =====================================
-- TRIGGER UPDATE
-- =====================================

DELIMITER $$

CREATE TRIGGER trg_check_double_booking_update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN

    DECLARE total_conflict INT;

    SELECT COUNT(*)
    INTO total_conflict
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id
        AND appointment_time = NEW.appointment_time
        AND status <> 'Cancelled'
        AND appointment_id <> OLD.appointment_id;

    IF total_conflict > 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Loi: Bac si da co lich hen vao khung gio nay';

    END IF;

END$$

DELIMITER ;

-- =====================================
-- TEST 1
-- KHUNG GIỜ TRỐNG
-- THÀNH CÔNG
-- =====================================

INSERT INTO Appointments(
    doctor_id,
    patient_name,
    appointment_time,
    status
)
VALUES(
    1,
    'Le Van C',
    '2026-06-01 08:00:00',
    'Pending'
);

-- =====================================
-- TEST 2
-- TRÙNG GIỜ
-- BỊ CHẶN
-- =====================================

-- CHẠY RIÊNG ĐỂ THẤY LỖI

/*
INSERT INTO Appointments(
    doctor_id,
    patient_name,
    appointment_time,
    status
)
VALUES(
    1,
    'Pham Thi D',
    '2026-06-01 08:00:00',
    'Pending'
);
*/

-- =====================================
-- TEST 3
-- CA CANCELLED
-- ĐƯỢC PHÉP
-- =====================================

INSERT INTO Appointments(
    doctor_id,
    patient_name,
    appointment_time,
    status
)
VALUES(
    1,
    'Nguyen Van E',
    '2026-06-01 09:00:00',
    'Cancelled'
);

INSERT INTO Appointments(
    doctor_id,
    patient_name,
    appointment_time,
    status
)
VALUES(
    1,
    'Tran Thi F',
    '2026-06-01 09:00:00',
    'Pending'
);

-- =====================================
-- TEST 4
-- UPDATE STATUS
-- KHÔNG BỊ TRÙNG CHÍNH NÓ
-- =====================================

UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 1;

-- =====================================
-- XEM DỮ LIỆU
-- =====================================

SELECT * FROM Doctors;

SELECT * FROM Appointments;