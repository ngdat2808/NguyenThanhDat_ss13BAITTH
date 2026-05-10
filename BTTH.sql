USE RikkeiClinicDB;


DELIMITER //
CREATE TRIGGER AutoDeductWallet 
BEFORE INSERT 
ON service_usages 
FOR EACH ROW
BEGIN
	-- TRa cứu và ghi nhận
	DECLARE v_actual_price DECIMAL(18,2);
    DECLARE v_wallet_status varchar(20);
    DECLARE v_wallet_balancePrice DECIMAL(18,2);
    
    SELECT price INTO v_actual_price
    FROM services
    WHERE service_id = NEW.service_id;
    
    SELECT balance , status INTO v_wallet_balancePrice, v_wallet_status
    FROM wallets
    WHERE patient_id = NEW.patient_id;
    
    IF v_wallet_status = 'Inactive' THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Thất bại: Ví trả trước đang bị khóa';
	END IF;
    
    IF v_wallet_balancePrice < v_actual_price THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'Thất bại: Số dư ví không đủ để thanh toán';
	END IF;
    
        -- gán tự động 
    SET NEW.actual_price = v_actual_price;
    
    UPDATE Wallets 
    SET balance = balance - v_actual_price
    WHERE patient_id = NEW.patient_id;
    
END //
DELIMITER ;


-- test Giao dịch hợp lệ (Ví có tiền, trạng thái Active)
INSERT INTO service_usages(patient_id, service_id)
VALUES 
(1, 1);


-- 2. test Thẻ khóa (Bệnh nhân có ví trạng thái Inactive)
INSERT INTO service_usages(patient_id, service_id)
VALUES 
(3, 3);


-- 3.Cháy ví (Bệnh nhân có số dư 50k, đòi khám dịch vụ 200k)
INSERT INTO service_usages(patient_id, service_id)
VALUES 
(2, 2);


SELECT * FROM services;
SELECT * FROM patients;
SELECT * FROM wallets;