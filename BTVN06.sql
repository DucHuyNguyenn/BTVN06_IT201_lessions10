-- =========================================
-- THAO TÁC 1: THIẾT KẾ TẦNG DỮ LIỆU
-- =========================================

CREATE DATABASE er_management_db;
USE er_management_db;

-- Bảng Patients
CREATE TABLE Patients (
    Patient_ID CHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Bảng Vitals_Logs
CREATE TABLE Vitals_Logs (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID CHAR(5),
    Heart_Rate INT CHECK (Heart_Rate > 0),
    Blood_Pressure VARCHAR(20),
    Record_Time DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_patient
        FOREIGN KEY (Patient_ID)
        REFERENCES Patients(Patient_ID)
);

-- =========================================
-- THAO TÁC 2: TỐI ƯU HÓA TRUY VẤN
-- Composite Index
-- =========================================

CREATE INDEX idx_patient_recordtime
ON Vitals_Logs(Patient_ID, Record_Time);

-- =========================================
-- THAO TÁC 3: XÂY DỰNG DASHBOARD HIỂN THỊ
-- =========================================

CREATE VIEW ER_Dashboard_View AS
SELECT 
    p.Patient_ID,
    p.Full_Name,
    p.Admission_Time,

    -- Nếu chưa có dữ liệu thì hiển thị Pending
    COALESCE(v.Heart_Rate, 'Pending') AS Heart_Rate,

    COALESCE(v.Blood_Pressure, 'Pending') AS Blood_Pressure,

    v.Record_Time,

    CASE
        WHEN v.Heart_Rate > 120 
             OR v.Heart_Rate < 50
        THEN 'CRITICAL'

        WHEN v.Heart_Rate IS NULL
        THEN 'Pending'

        ELSE 'STABLE'
    END AS Urgency_Level

FROM Patients p

LEFT JOIN (
    
    -- Lấy bản ghi mới nhất của từng bệnh nhân
    
    SELECT vl1.*
    FROM Vitals_Logs vl1
    JOIN (
        SELECT 
            Patient_ID,
            MAX(Record_Time) AS Latest_Time
        FROM Vitals_Logs
        GROUP BY Patient_ID
    ) vl2
    ON vl1.Patient_ID = vl2.Patient_ID
    AND vl1.Record_Time = vl2.Latest_Time

) v
ON p.Patient_ID = v.Patient_ID;

-- =========================================
-- DỮ LIỆU MẪU
-- =========================================

INSERT INTO Patients(Patient_ID, Full_Name)
VALUES
('BN001', 'Nguyen Van A'),
('BN002', 'Tran Thi B'),
('BN003', 'Le Van C');

INSERT INTO Vitals_Logs(Patient_ID, Heart_Rate, Blood_Pressure)
VALUES
('BN001', 130, '150/90'),
('BN001', 110, '130/85'),
('BN002', 45, '90/60');

-- =========================================
-- KIỂM TRA VIEW
-- =========================================

SELECT * FROM ER_Dashboard_View;

-- =========================================
-- THAO TÁC 4: KIỂM TRA TÍNH BẢO MẬT
-- =========================================

-- Thử UPDATE trực tiếp vào View

UPDATE ER_Dashboard_View
SET Heart_Rate = 100
WHERE Patient_ID = 'BN001';

-- Hoặc thử INSERT

INSERT INTO ER_Dashboard_View
VALUES ('BN004', 'Pham Van D');

-- MySQL thường sẽ báo lỗi vì:
-- View chứa JOIN + Subquery => không update được
-- => Dashboard chỉ dùng để xem dữ liệu (Read-only)