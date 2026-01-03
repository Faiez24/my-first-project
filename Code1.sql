
-- إنشاء قاعدة البيانات واستخدامها (MySQL)
CREATE DATABASE IF NOT EXISTS clinic_appointments
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE clinic_appointments;

-- جدول العيادات
CREATE TABLE IF NOT EXISTS Clinic (
  clinic_id     INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(100) NOT NULL,
  city          VARCHAR(50)  NOT NULL,
  address       VARCHAR(200),
  phone         VARCHAR(20),
  CONSTRAINT uq_clinic_name_city UNIQUE (name, city)
);

-- جدول التخصصات
CREATE TABLE IF NOT EXISTS Specialty (
  specialty_id  INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(80) NOT NULL,
  CONSTRAINT uq_specialty_name UNIQUE (name)
);

-- جدول الأطباء
CREATE TABLE IF NOT EXISTS Doctor (
  doctor_id     INT AUTO_INCREMENT PRIMARY KEY,
  clinic_id     INT NOT NULL,
  full_name     VARCHAR(100) NOT NULL,
  email         VARCHAR(120),
  phone         VARCHAR(20),
  hire_date     DATE,
  CONSTRAINT uq_doctor_email UNIQUE (email),
  CONSTRAINT uq_doctor_phone UNIQUE (phone),
  CONSTRAINT fk_doctor_clinic
    FOREIGN KEY (clinic_id)
    REFERENCES Clinic(clinic_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

-- جدول المرضى
CREATE TABLE IF NOT EXISTS Patient (
  patient_id    INT AUTO_INCREMENT PRIMARY KEY,
  national_id   VARCHAR(20),
  full_name     VARCHAR(100) NOT NULL,
  date_of_birth DATE,
  email         VARCHAR(120),
  phone         VARCHAR(20),
  gender        CHAR(1),
  blood_type    VARCHAR(3),
  CONSTRAINT uq_patient_national_id UNIQUE (national_id),
  CONSTRAINT uq_patient_email UNIQUE (email),
  CONSTRAINT uq_patient_phone UNIQUE (phone),
  CONSTRAINT chk_gender CHECK (gender IN ('M','F')),
  CONSTRAINT chk_blood CHECK (blood_type IN ('A+','A-','B+','B-','AB+','AB-','O+','O-'))
);

-- جدول الخدمات الطبية
CREATE TABLE IF NOT EXISTS Service (
  service_id        INT AUTO_INCREMENT PRIMARY KEY,
  name              VARCHAR(100) NOT NULL,
  duration_minutes  SMALLINT NOT NULL,
  fee               DECIMAL(10,2) NOT NULL,
  CONSTRAINT uq_service_name UNIQUE (name),
  CONSTRAINT chk_duration CHECK (duration_minutes BETWEEN 10 AND 240),
  CONSTRAINT chk_fee CHECK (fee >= 0)
);

-- ربط الطبيب بالتخصص (متعدد لمتعدد)
CREATE TABLE IF NOT EXISTS DoctorSpecialty (
  doctor_id    INT NOT NULL,
  specialty_id INT NOT NULL,
  PRIMARY KEY (doctor_id, specialty_id),
  CONSTRAINT fk_ds_doctor
    FOREIGN KEY (doctor_id) REFERENCES Doctor(doctor_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_ds_specialty
    FOREIGN KEY (specialty_id) REFERENCES Specialty(specialty_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ربط العيادة بالخدمات التي تقدّمها
CREATE TABLE IF NOT EXISTS ClinicService (
  clinic_id  INT NOT NULL,
  service_id INT NOT NULL,
  PRIMARY KEY (clinic_id, service_id),
  CONSTRAINT fk_cs_clinic
    FOREIGN KEY (clinic_id) REFERENCES Clinic(clinic_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_cs_service
    FOREIGN KEY (service_id) REFERENCES Service(service_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

-- جدول المواعيد
CREATE TABLE IF NOT EXISTS Appointment (
  appointment_id   INT AUTO_INCREMENT PRIMARY KEY,
  clinic_id        INT NOT NULL,
  doctor_id        INT NOT NULL,
  patient_id       INT NOT NULL,
  service_id       INT NOT NULL,
  appointment_date DATE NOT NULL,
  start_time       TIME NOT NULL,
  status           VARCHAR(20) NOT NULL,
  notes            VARCHAR(300),
  CONSTRAINT uq_doctor_timeslot UNIQUE (doctor_id, appointment_date, start_time),
  CONSTRAINT chk_status CHECK (status IN ('Scheduled','Completed','Cancelled','NoShow','Rescheduled')),
  CONSTRAINT fk_appt_clinic
    FOREIGN KEY (clinic_id) REFERENCES Clinic(clinic_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_appt_doctor
    FOREIGN KEY (doctor_id) REFERENCES Doctor(doctor_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_appt_patient
    FOREIGN KEY (patient_id) REFERENCES Patient(patient_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_appt_service
    FOREIGN KEY (service_id) REFERENCES Service(service_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

-- جدول المدفوعات (اختياري لكل موعد دفعة واحدة فقط)
CREATE TABLE IF NOT EXISTS Payment (
  payment_id     INT AUTO_INCREMENT PRIMARY KEY,
  appointment_id INT NOT NULL,
  amount         DECIMAL(10,2) NOT NULL,
  method         VARCHAR(20) NOT NULL,
  paid_at        DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT uq_payment_appt UNIQUE (appointment_id),
  CONSTRAINT chk_amount CHECK (amount >= 0),
  CONSTRAINT chk_method CHECK (method IN ('Cash','Card','Online')),
  CONSTRAINT fk_payment_appt
    FOREIGN KEY (appointment_id) REFERENCES Appointment(appointment_id)
    ON UPDATE CASCADE ON DELETE CASCADE
);

-- فهارس مساعدة للأداء (MySQL لا يدعم CREATE INDEX IF NOT EXISTS)
-- إذا تم تنفيذ هذه الأوامر مسبقًا ستظهر أخطاء بوجود الفهرس، تجاهلها أو احذف الفهرس يدويًا قبل إعادة إنشائه.
CREATE INDEX ix_patient_name ON Patient(full_name);
CREATE INDEX ix_doctor_name  ON Doctor(full_name);
CREATE INDEX ix_appt_date    ON Appointment(appointment_date, status);
