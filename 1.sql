USE rikkeiclinicdb;
-- Phần A: Phân tích lỗi
-- 1. Câu lệnh UPDATE để tái hiện lỗi

UPDATE Appointments
SET appointment_date = '2024-01-01 08:00:00'
WHERE appointment_id = 104;

-- 2. Giải thích lỗi logic
-- OLD.appointment_date là giá trị cũ trước khi UPDATE.
-- NEW.appointment_date là giá trị mới sau khi UPDATE.

-- Trong trigger cũ, hệ thống lại kiểm tra:
-- OLD.appointment_date < NOW()
-- Điều này chỉ kiểm tra lịch cũ có ở quá khứ hay không, thay vì kiểm tra ngày mới mà người dùng đang cập nhật
-- Vì vậy người dùng vẫn có thể đổi lịch sang một thời điểm quá khứ mà không bị chặn.

-- Phần B: Sửa chữa mã nguồn
-- 1. Xóa trigger cũ
DROP TRIGGER IF EXISTS PreventPastAppointments;
-- 2. Tạo lại trigger đúng logic
DELIMITER //

CREATE TRIGGER PreventPastAppointments
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF NEW.appointment_date < NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Khong the dat lich kham vao thoi diem trong qua khu!';
    END IF;
END //

DELIMITER ;