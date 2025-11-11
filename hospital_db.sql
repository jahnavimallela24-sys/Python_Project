DROP DATABASE IF EXISTS HospitalDB;
CREATE DATABASE HospitalDB;
USE HospitalDB;

-- STEP 2: Create Tables

CREATE TABLE Patient (
  Patient_ID INT PRIMARY KEY AUTO_INCREMENT,
  Name VARCHAR(50) NOT NULL,
  Gender VARCHAR(10),
  Age INT,
  Address VARCHAR(100),
  Phone VARCHAR(15)
) ENGINE=InnoDB;

CREATE TABLE Doctor (
  Doctor_ID INT PRIMARY KEY AUTO_INCREMENT,
  Name VARCHAR(50) NOT NULL,
  Specialization VARCHAR(50),
  Phone VARCHAR(15),
  Experience INT
) ENGINE=InnoDB;

CREATE TABLE Appointment (
  App_ID INT PRIMARY KEY AUTO_INCREMENT,
  Patient_ID INT,
  Doctor_ID INT,
  Date DATE,
  Time TIME,
  Reason VARCHAR(100),
  FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
  FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID)
) ENGINE=InnoDB;

CREATE TABLE Room (
  Room_No INT PRIMARY KEY,
  Room_Type VARCHAR(20),
  Status VARCHAR(20),
  Patient_ID INT,
  FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID)
) ENGINE=InnoDB;

CREATE TABLE Bill (
  Bill_ID INT PRIMARY KEY AUTO_INCREMENT,
  Patient_ID INT,
  Doctor_Fee DECIMAL(10,2),
  Room_Charge DECIMAL(10,2),
  Medicine_Cost DECIMAL(10,2),
  Total_Amount DECIMAL(10,2),
  FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID)
) ENGINE=InnoDB;

-- STEP 3: Insert Data

INSERT INTO Patient (Name, Gender, Age, Address, Phone) VALUES
('Rohan Sharma', 'Male', 30, 'Delhi', '9876543210'),
('Priya Singh', 'Female', 25, 'Mumbai', '9898989898'),
('Amit Verma', 'Male', 40, 'Kolkata', '9811122233'),
('Neha Gupta', 'Female', 32, 'Pune', '9822233344');

INSERT INTO Doctor (Name, Specialization, Phone, Experience) VALUES
('Dr. Mehta', 'Cardiologist', '9999000011', 10),
('Dr. Kapoor', 'Dermatologist', '9999000022', 7),
('Dr. Reddy', 'Orthopedic', '9999000033', 12),
('Dr. Sharma', 'Pediatrician', '9999000044', 9);

INSERT INTO Appointment (Patient_ID, Doctor_ID, Date, Time, Reason) VALUES
(1, 1, '2025-10-20', '10:00:00', 'Chest Pain'),
(2, 2, '2025-10-21', '11:00:00', 'Skin Rash'),
(3, 3, '2025-10-22', '09:30:00', 'Joint Pain'),
(4, 4, '2025-10-23', '15:00:00', 'Fever');

INSERT INTO Room (Room_No, Room_Type, Status, Patient_ID) VALUES
(101, 'General', 'Occupied', 1),
(102, 'Private', 'Available', NULL),
(103, 'ICU', 'Occupied', 3),
(104, 'Private', 'Available', NULL);

INSERT INTO Bill (Patient_ID, Doctor_Fee, Room_Charge, Medicine_Cost, Total_Amount) VALUES
(1, 800.00, 1200.00, 500.00, 2500.00),
(2, 700.00, 0.00, 350.00, 1050.00),
(3, 1000.00, 2000.00, 600.00, 3600.00);

-- STEP 4: Queries 
SELECT * FROM Patient;
SELECT * FROM Doctor;

-- Show Appointments with Doctor and Patient names
SELECT a.App_ID, p.Name AS Patient, d.Name AS Doctor, a.Date, a.Time, a.Reason
FROM Appointment a
JOIN Patient p ON a.Patient_ID = p.Patient_ID
JOIN Doctor d ON a.Doctor_ID = d.Doctor_ID;

-- Show all Available Rooms
SELECT Room_No, Room_Type, Status
FROM Room
WHERE Status = 'Available';

--  Show Billing details for each Patient
SELECT p.Name, b.Doctor_Fee, b.Room_Charge, b.Medicine_Cost, b.Total_Amount
FROM Bill b
JOIN Patient p ON b.Patient_ID = p.Patient_ID;

-- Calculate Total Hospital Revenue
SELECT SUM(Total_Amount) AS Total_Revenue FROM Bill;

--  Show how many Patients each Doctor has
SELECT d.Name AS Doctor, COUNT(a.Patient_ID) AS Total_Patients
FROM Appointment a
JOIN Doctor d ON a.Doctor_ID = d.Doctor_ID
GROUP BY d.Name;

--  Find Patients admitted in ICU
SELECT p.Name, r.Room_No, r.Room_Type
FROM Room r
JOIN Patient p ON r.Patient_ID = p.Patient_ID
WHERE r.Room_Type = 'ICU';

--  Find Patients older than 30 years
SELECT Name, Age, Address FROM Patient WHERE Age > 30;

--  Find the Doctor with the most experience
SELECT Name, Specialization, Experience
FROM Doctor
WHERE Experience = (SELECT MAX(Experience) FROM Doctor);
