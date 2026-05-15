DROP DATABASE thikiemtracuoimon;
CREATE DATABASE thikiemtracuoimon;
USE insurance_management_db;
-- tao bang
CREATE TABLE Customers ( 
    customer_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL,
    join_date DATE NOT NULL DEFAULT (CURRENT_DATE)
);
CREATE TABLE Insurance_Packages (
    package_id VARCHAR(10) PRIMARY KEY,
    package_name VARCHAR(100) NOT NULL,
    max_limit DECIMAL(15,2) NOT NULL,
    base_premium DECIMAL(15,2) NOT NULL,

    CONSTRAINT chk_package_name
    CHECK (
        package_name LIKE '%Sức khỏe%'
        OR package_name LIKE '%Ô tô%'
        OR package_name LIKE '%Nhân thọ%'
        OR package_name LIKE '%Du lịch%'
        OR package_name LIKE '%Tai nạn%'
    ),

    CONSTRAINT chk_max_limit
    CHECK (max_limit > 0),

    CONSTRAINT chk_base_premium
    CHECK (base_premium > 0)
);
CREATE TABLE Policies (
    policy_id VARCHAR(10) PRIMARY KEY,
    customer_id VARCHAR(10) NOT NULL,
    package_id VARCHAR(10) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL,

    CONSTRAINT chk_policy_date
    CHECK (end_date > start_date),

    CONSTRAINT chk_policy_status
    CHECK (status IN ('Active', 'Expired', 'Cancelled')),

    CONSTRAINT fk_pol_customer
    FOREIGN KEY (customer_id)
    REFERENCES Customers(customer_id)
    ON UPDATE CASCADE
    ON DELETE NO ACTION,

    CONSTRAINT fk_pol_package
    FOREIGN KEY (package_id)
    REFERENCES Insurance_Packages(package_id)
    ON UPDATE CASCADE
    ON DELETE NO ACTION
);


CREATE TABLE Claims (
    claim_id VARCHAR(10) PRIMARY KEY,
    policy_id VARCHAR(10) NOT NULL,
    claim_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    claim_amount DECIMAL(15,2) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',

    CONSTRAINT chk_claim_amount
    CHECK (claim_amount > 0),

    CONSTRAINT chk_claim_status
    CHECK (status IN ('Pending', 'Approved', 'Rejected')),

    CONSTRAINT fk_claim_policy
    FOREIGN KEY (policy_id)
    REFERENCES Policies(policy_id)
    ON UPDATE CASCADE
    ON DELETE NO ACTION
);
CREATE TABLE Claim_Processing_Log (
    log_id VARCHAR(10) PRIMARY KEY,
    claim_id VARCHAR(10) NOT NULL,
    action_detail TEXT NOT NULL,
    recorded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    processor VARCHAR(50) NOT NULL,
    CONSTRAINT fk_log_claim
    FOREIGN KEY (claim_id)
    REFERENCES Claims(claim_id)
    ON UPDATE CASCADE
    ON DELETE NO ACTION
);
-- 1.2 chen du lieu
INSERT INTO Customers
(customer_id, full_name, phone_number, email, join_date)
VALUES
('C001', 'Nguyen Hoang Long', '0901112223', 'long.nh@gmail.com', '2024-01-15'),
('C002', 'Tran Thi Kim Anh', '0988877766', 'anh.tk@yahoo.com', '2024-03-10'),
('C003', 'Le Hoang Nam', '0903334445', 'nam.lh@outlook.com', '2025-05-20'),
('C004', 'Pham Minh Duc', '0355556667', 'duc.pm@gmail.com', '2025-08-12'),
('C005', 'Hoang Thu Thao', '0779998881', 'thao.ht@gmail.com', '2026-01-01');


INSERT INTO Insurance_Packages
(package_id, package_name, max_limit, base_premium)
VALUES
('PKG01', 'Bảo hiểm Sức khỏe Gold', 500000000, 5000000),
('PKG02', 'Bảo hiểm Ô tô Liberty', 1000000000, 15000000),
('PKG03', 'Bảo hiểm Nhân thọ An Bình', 2000000000, 25000000),
('PKG04', 'Bảo hiểm Du lịch Quốc tế', 100000000, 1000000),
('PKG05', 'Bảo hiểm Tai nạn 24/7', 200000000, 2500000);


INSERT INTO Policies
(policy_id, customer_id, package_id, start_date, end_date, status)
VALUES
('POL101', 'C001', 'PKG01', '2024-01-15', '2025-01-15', 'Expired'),
('POL102', 'C002', 'PKG02', '2024-03-10', '2026-03-10', 'Active'),
('POL103', 'C003', 'PKG03', '2025-05-20', '2035-05-20', 'Active'),
('POL104', 'C004', 'PKG04', '2025-08-12', '2025-09-12', 'Expired'),
('POL105', 'C005', 'PKG01', '2026-01-01', '2027-01-01', 'Active');

INSERT INTO Claims
(claim_id, policy_id, claim_date, claim_amount, status)
VALUES
('CLM901', 'POL102', '2024-06-15', 12000000, 'Approved'),
('CLM902', 'POL103', '2025-10-20', 50000000, 'Pending'),
('CLM903', 'POL101', '2024-11-05', 5500000, 'Approved'),
('CLM904', 'POL105', '2026-01-15', 2000000, 'Rejected'),
('CLM905', 'POL102', '2025-02-10', 120000000, 'Approved');

INSERT INTO Claim_Processing_Log
(log_id, claim_id, action_detail, recorded_at, processor)
VALUES
('L001', 'CLM901', 'Đã nhận hồ sơ hiện trường', '2024-06-15 09:00:00', 'Admin_01'),
('L002', 'CLM901', 'Chấp nhận bồi thường xe tai nạn', '2024-06-20 14:30:00', 'Admin_01'),
('L003', 'CLM902', 'Đang thẩm định hồ sơ bệnh án', '2025-10-21 10:00:00', 'Admin_02'),
('L004', 'CLM904', 'Từ chối do lỗi cố ý của khách hàng', '2026-01-16 16:00:00', 'Admin_03'),
('L005', 'CLM905', 'Đã thanh toán qua chuyển khoản', '2025-02-15 08:30:00', 'Accountant_01');
-- 1.3 cap nhat va xoa du lieu
-- cau 1
UPDATE Insurance_Packages
SET base_premium = base_premium * 1.15
WHERE max_limit > 500000000;
-- cau 2 
DELETE FROM Claim_Processing_Log
WHERE recorded_at < '2025-06-20';

SELECT *
FROM Policies
WHERE status = 'Active'
AND YEAR(end_date) = 2026;
-- CÂU 2
-- Khách hàng có tên chứa 'Hoang'
-- và tham gia từ năm 2025
SELECT full_name, email
FROM Customers
WHERE full_name LIKE '%Hoang%'
AND YEAR(join_date) >= 2025;

SELECT *
FROM Claims
ORDER BY claim_amount DESC
LIMIT 3 OFFSET 1;

SELECT
    c.full_name,
    ip.package_name,
    p.start_date,
    cl.claim_amount
FROM Policies p
LEFT JOIN Customers c
    ON p.customer_id = c.customer_id
LEFT JOIN Insurance_Packages ip
    ON p.package_id = ip.package_id
LEFT JOIN Claims cl
    ON p.policy_id = cl.policy_id;
-- CÂU 2
-- Tổng tiền bồi thường đã Approved theo khách hàng
SELECT
    c.customer_id,
    c.full_name,
    SUM(cl.claim_amount) AS total_approved_claim
FROM Customers c
INNER JOIN Policies p
    ON c.customer_id = p.customer_id
INNER JOIN Claims cl
    ON p.policy_id = cl.policy_id
WHERE cl.status = 'Approved'
GROUP BY c.customer_id, c.full_name
HAVING SUM(cl.claim_amount) > 50000000;
-- CÂU 3
-- Gói bảo hiểm có nhiều khách hàng đăng ký nhất
SELECT
    ip.package_id,
    ip.package_name,
    COUNT(p.customer_id) AS total_customers
FROM Insurance_Packages ip
INNER JOIN Policies p
    ON ip.package_id = p.package_id
GROUP BY ip.package_id, ip.package_name
ORDER BY total_customers DESC
LIMIT 1;
-- PHẦN 4: index & view 
-- CÂU 1
-- Tạo Composite Index
CREATE INDEX idx_policy_status_date
ON Policies(status, start_date);
-- CÂU 2
-- Tạo VIEW vw_customer_summary
CREATE VIEW vw_customer_summary AS
SELECT
    c.customer_id,
    c.full_name,
    COUNT(p.policy_id) AS total_policies,
    COALESCE(SUM(ip.base_premium), 0) AS total_premium
FROM Customers c
LEFT JOIN Policies p
    ON c.customer_id = p.customer_id
LEFT JOIN Insurance_Packages ip
    ON p.package_id = ip.package_id
GROUP BY c.customer_id, c.full_name;

-- Kiểm tra view
SELECT * FROM vw_customer_summary;
-- phần 5: trigger
-- câu 1
-- Trigger tự động ghi log khi claim Approved
DELIMITER $$

CREATE TRIGGER trg_after_claim_approved
AFTER UPDATE ON Claims
FOR EACH ROW
BEGIN

    IF NEW.status = 'Approved'
       AND OLD.status <> 'Approved' THEN

        INSERT INTO Claim_Processing_Log(log_id,claim_id,action_detail,recorded_at,processor)
        VALUES(NEW.claim_id,
            'Payment processed to customer',CURRENT_TIMESTAMP,'SYSTEM'
            );
    END IF;
END$$
DELIMITER ;
-- CÂU 2
-- Trigger ngăn xóa hợp đồng Active
DELIMITER $$

CREATE TRIGGER trg_prevent_delete_active_policy
BEFORE DELETE ON Policies
FOR EACH ROW
BEGIN
    IF OLD.status = 'Active' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot delete active policy';
    END IF;
END$$
DELIMITER ;
-- PHẦN 6: STORED PROCEDURE & TRANSACTION
DELIMITER $$
CREATE PROCEDURE sp_check_claim_limit(
    IN p_claim_id VARCHAR(10),
    OUT message VARCHAR(50)
)
BEGIN
    DECLARE v_claim_amount DECIMAL(15,2);
    DECLARE v_max_limit DECIMAL(15,2);
    -- Lấy claim_amount và max_limit
    SELECT
        cl.claim_amount,
        ip.max_limit
    INTO
        v_claim_amount,
        v_max_limit
    FROM Claims cl
    INNER JOIN Policies p
        ON cl.policy_id = p.policy_id
    INNER JOIN Insurance_Packages ip
        ON p.package_id = ip.package_id
    WHERE cl.claim_id = p_claim_id;

    -- So sánh hạn mức
    IF v_claim_amount > v_max_limit THEN
        SET message = 'Exceeded';
    ELSE
        SET message = 'Valid';
    END IF;
END$$
DELIMITER ;
CALL sp_check_claim_limit('CLM905', @msg);
SELECT @msg;
-- CÂU 2
-- Procedure hủy hợp đồng bằng Transaction
DELIMITER $$

CREATE PROCEDURE sp_cancel_policy(
    IN p_policy_id VARCHAR(10),
    IN p_claim_id VARCHAR(10),
    OUT message VARCHAR(100)
)
BEGIN
    DECLARE v_policy_count INT DEFAULT 0;
    DECLARE v_claim_count INT DEFAULT 0;
    -- Xử lý exception
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET message = 'Failed';
    END;
    START TRANSACTION;
    -- Kiểm tra policy tồn tại
    SELECT COUNT(*)
    INTO v_policy_count
    FROM Policies
    WHERE policy_id = p_policy_id;
    IF v_policy_count = 0 THEN
        ROLLBACK;
        SET message = 'Policy not found';
    ELSE
        -- Kiểm tra claim thuộc policy
        SELECT COUNT(*)
        INTO v_claim_count
        FROM Claims
        WHERE claim_id = p_claim_id
        AND policy_id = p_policy_id;
        IF v_claim_count = 0 THEN
            ROLLBACK;
            SET message = 'Invalid claim for policy';

        ELSE
            -- Cập nhật trạng thái hợp đồng
            UPDATE Policies
            SET status = 'Cancelled'
				WHERE policy_id = p_policy_id;
				-- Ghi log
				INSERT INTO Claim_Processing_Log
				(log_id,claim_id,action_detail,recorded_at,processor
				)
				VALUES
				(p_claim_id,'Customer requested cancellation',CURRENT_TIMESTAMP,'SYSTEM'
				);
			COMMIT;
			SET message = 'Cancelled successfully';
			END IF;
		END IF;
	END$$
	DELIMITER ;
CALL sp_cancel_policy('POL102', 'CLM901', @result);
SELECT @result;