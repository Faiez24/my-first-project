
-- Sample data & queries for clinic_appointments (MySQL)
-- Run after creating schema via clinic_project_script_fixed.sql

USE clinic_appointments;

-- Optional: clear existing data (respect FK order)
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE Payment;
TRUNCATE TABLE Appointment;
TRUNCATE TABLE ClinicService;
TRUNCATE TABLE DoctorSpecialty;
TRUNCATE TABLE Service;
TRUNCATE TABLE Patient;
TRUNCATE TABLE Doctor;
TRUNCATE TABLE Specialty;
TRUNCATE TABLE Clinic;
SET FOREIGN_KEY_CHECKS = 1;

-- Insert Clinics
INSERT INTO Clinic (name, city, address, phone) VALUES
('عيادة الشفاء', 'مكة', 'حي الجامعة، شارع 10', '012-5550001'),
('عيادة الندى', 'جدة', 'حي الروضة، شارع الخليج', '012-5550002');

-- Insert Specialties
INSERT INTO Specialty (name) VALUES
('باطنة'),
('أسنان'),
('أطفال'),
('عيون');

-- Insert Doctors (linked to clinics)
INSERT INTO Doctor (clinic_id, full_name, email, phone, hire_date) VALUES
(1, 'د. محمد الزهراني', 'mzahrani@example.com', '0500000001', '2022-03-01'),
(1, 'د. ليلى القحطاني', 'lqahtani@example.com', '0500000002', '2021-09-15'),
(2, 'د. أحمد الغامدي', 'agamdi@example.com', '0500000003', '2023-01-10');

-- Link Doctor to Specialty (M:N)
INSERT INTO DoctorSpecialty (doctor_id, specialty_id) VALUES
(1, 1), -- محمد: باطنة
(2, 2), -- ليلى: أسنان
(2, 4), -- ليلى: عيون
(3, 3); -- أحمد: أطفال

-- Insert Services
INSERT INTO Service (name, duration_minutes, fee) VALUES
('استشارة باطنة', 30, 150.00),
('تنظيف أسنان', 45, 200.00),
('كشف أطفال', 30, 120.00),
('فحص نظر', 20, 100.00);

-- Map Clinic to offered Services (M:N)
INSERT INTO ClinicService (clinic_id, service_id) VALUES
(1, 1), (1, 2), (1, 4),
(2, 2), (2, 3);

-- Insert Patients
INSERT INTO Patient (national_id, full_name, date_of_birth, email, phone, gender, blood_type) VALUES
('1020304050', 'فايز المالكي',        '2002-05-12', 'faiz@example.com',  '0551111111', 'M', 'O+'),
('2233445566', 'أميرة الحربي',        '1998-11-03', 'amira@example.com', '0552222222', 'F', 'A+'),
('3344556677', 'سالم الغامدي',         '1989-07-20', 'salem@example.com', '0553333333', 'M', 'B-'),
('4455667788', 'رزان الشمراني',        '2005-02-01', 'razan@example.com', '0554444444', 'F', 'AB+');

-- Insert Appointments (ensure no doctor timeslot conflicts)
INSERT INTO Appointment (clinic_id, doctor_id, patient_id, service_id, appointment_date, start_time, status, notes) VALUES
(1, 1, 1, 1, '2025-12-20', '10:00:00', 'Scheduled', 'أول زيارة'),
(1, 2, 2, 2, '2025-12-20', '11:00:00', 'Scheduled', 'حاجة لتنظيف عميق'),
(2, 3, 3, 3, '2025-12-21', '09:30:00', 'Scheduled', 'فحص دوري'),
(1, 2, 4, 4, '2025-12-21', '12:00:00', 'Scheduled', 'فحص نظر سريع'),
(1, 1, 2, 1, '2025-12-22', '10:30:00', 'Scheduled', 'متابعة');

-- Insert Payments (optional, one per appointment)
INSERT INTO Payment (appointment_id, amount, method, paid_at) VALUES
(1, 150.00, 'Card',    '2025-12-20 10:45:00'),
(2, 200.00, 'Cash',    '2025-12-20 11:30:00'),
(3, 120.00, 'Online',  '2025-12-21 09:50:00');

-- =====================
-- Useful SELECT queries
-- =====================

-- 1) List all appointments with doctor, patient, clinic, and service names
SELECT a.appointment_id,
       c.name      AS clinic_name,
       d.full_name AS doctor_name,
       p.full_name AS patient_name,
       s.name      AS service_name,
       a.appointment_date,
       a.start_time,
       a.status
FROM Appointment a
JOIN Clinic   c ON a.clinic_id = c.clinic_id
JOIN Doctor   d ON a.doctor_id = d.doctor_id
JOIN Patient  p ON a.patient_id = p.patient_id
JOIN Service  s ON a.service_id = s.service_id
ORDER BY a.appointment_date, a.start_time;

-- 2) Appointments including payment info (if exists)
SELECT a.appointment_id,
       pmt.amount, pmt.method, pmt.paid_at,
       a.status, s.name AS service_name
FROM Appointment a
LEFT JOIN Payment pmt ON pmt.appointment_id = a.appointment_id
JOIN Service s ON s.service_id = a.service_id
ORDER BY a.appointment_id;

-- 3) Count of appointments per doctor
SELECT d.full_name AS doctor_name,
       COUNT(*)    AS total_appointments
FROM Appointment a
JOIN Doctor d ON d.doctor_id = a.doctor_id
GROUP BY d.full_name
ORDER BY total_appointments DESC;

-- 4) Appointments by status
SELECT status, COUNT(*) AS total
FROM Appointment
GROUP BY status;

-- 5) Top services by demand
SELECT s.name AS service_name, COUNT(*) AS times_booked
FROM Appointment a
JOIN Service s ON s.service_id = a.service_id
GROUP BY s.name
ORDER BY times_booked DESC;

-- 6) Doctors and their specialties
SELECT d.full_name AS doctor_name,
       GROUP_CONCAT(sp.name ORDER BY sp.name SEPARATOR ', ') AS specialties
FROM Doctor d
JOIN DoctorSpecialty ds ON ds.doctor_id = d.doctor_id
JOIN Specialty sp ON sp.specialty_id = ds.specialty_id
GROUP BY d.full_name;

-- 7) Services offered per clinic
SELECT c.name AS clinic_name,
       GROUP_CONCAT(s.name ORDER BY s.name SEPARATOR ', ') AS services
FROM Clinic c
JOIN ClinicService cs ON cs.clinic_id = c.clinic_id
JOIN Service s ON s.service_id = cs.service_id
GROUP BY c.name;

-- 8) Next 7 days appointments
SELECT a.appointment_id, a.appointment_date, a.start_time,
       d.full_name AS doctor_name, p.full_name AS patient_name
FROM Appointment a
JOIN Doctor d ON d.doctor_id = a.doctor_id
JOIN Patient p ON p.patient_id = a.patient_id
WHERE a.appointment_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 7 DAY)
ORDER BY a.appointment_date, a.start_time;

-- 9) Total revenue from payments per clinic
SELECT c.name AS clinic_name, SUM(pmt.amount) AS total_revenue
FROM Payment pmt
JOIN Appointment a ON a.appointment_id = pmt.appointment_id
JOIN Clinic c ON c.clinic_id = a.clinic_id
GROUP BY c.name;

-- 10) Check for potential time conflicts per doctor (none should exist if UNIQUE is enforced)
SELECT d.full_name AS doctor_name, a.appointment_date, a.start_time, COUNT(*) AS cnt
FROM Appointment a
JOIN Doctor d ON d.doctor_id = a.doctor_id
GROUP BY d.full_name, a.appointment_date, a.start_time
HAVING COUNT(*) > 1;

-- End of file
