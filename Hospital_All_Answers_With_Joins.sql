-- HOSPITAL PROJECT FULL SQL ANSWERS
CREATE DATABASE IF NOT EXISTS hospital;
USE hospital;

-- Creating supporting tables
CREATE TABLE IF NOT EXISTS Doctors (
    DoctorID INT PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    DepartmentID INT
);

CREATE TABLE IF NOT EXISTS Patients (
    PatientID INT PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS Billing (
    BillingID INT PRIMARY KEY AUTO_INCREMENT,
    AppointmentID INT,
    BillingAmount DECIMAL(10,2)
);

-- ================================
-- Q1. List the total number of appointments for each doctor.
-- Version 1: ID-based
SELECT DoctorID, COUNT(AppointmentID) AS Total_Appointments
FROM Appointments
GROUP BY DoctorID;

-- Version 2: With Doctor Names
SELECT d.FirstName, d.LastName, COUNT(a.AppointmentID) AS Total_Appointments
FROM Doctors d
INNER JOIN Appointments a ON d.DoctorID = a.DoctorID
GROUP BY d.FirstName, d.LastName
ORDER BY Total_Appointments ASC;


-- ================================
-- Q2. Find the doctor who had the maximum appointments in the last 30 days.
-- Version 1
SELECT DoctorID, COUNT(AppointmentID) AS Total_Appointments
FROM Appointments
WHERE AppointmentDate >= CURDATE() - INTERVAL 30 DAY
GROUP BY DoctorID
ORDER BY Total_Appointments DESC
LIMIT 1;

-- Version 2
SELECT d.FirstName, d.LastName, COUNT(a.AppointmentID) AS Total_Appointments
FROM Doctors d
JOIN Appointments a ON d.DoctorID = a.DoctorID
WHERE a.AppointmentDate >= CURDATE() - INTERVAL 30 DAY
GROUP BY d.FirstName, d.LastName
ORDER BY Total_Appointments DESC
LIMIT 1;


-- ================================
-- Q3. Show the average number of appointments per doctor per day.
-- Version 1
SELECT AVG(AppointmentCount) AS Avg_Appointments_Per_Day
FROM (
  SELECT DoctorID, AppointmentDate, COUNT(*) AS AppointmentCount
  FROM Appointments
  GROUP BY DoctorID, AppointmentDate
) AS DailyCounts;

-- Version 2
SELECT d.FirstName, d.LastName, ROUND(AVG(DailyCount),2) AS Avg_Appointments_Per_Day
FROM (
  SELECT a.DoctorID, a.AppointmentDate, COUNT(*) AS DailyCount
  FROM Appointments a
  GROUP BY a.DoctorID, a.AppointmentDate
) AS Sub
JOIN Doctors d ON d.DoctorID = Sub.DoctorID
GROUP BY d.FirstName, d.LastName;


-- ================================
-- Q4. Find all patients who had appointments with more than one doctor.
-- Version 1
SELECT PatientID
FROM Appointments
GROUP BY PatientID
HAVING COUNT(DISTINCT DoctorID) > 1;

-- Version 2
SELECT p.FirstName, p.LastName, COUNT(DISTINCT a.DoctorID) AS Total_Doctors
FROM Patients p
JOIN Appointments a ON p.PatientID = a.PatientID
GROUP BY p.FirstName, p.LastName
HAVING COUNT(DISTINCT a.DoctorID) > 1
ORDER BY Total_Doctors ASC;


-- ================================
-- Q5. Find the day with the maximum total appointments.
-- Version 1
SELECT AppointmentDate, COUNT(*) AS Total_Appointments
FROM Appointments
GROUP BY AppointmentDate
ORDER BY Total_Appointments DESC
LIMIT 1;

-- Version 2
SELECT a.AppointmentDate, COUNT(a.AppointmentID) AS Total_Appointments
FROM Appointments a
JOIN Doctors d ON a.DoctorID = d.DoctorID
GROUP BY a.AppointmentDate
ORDER BY Total_Appointments DESC
LIMIT 1;


-- ================================
-- Q6. Show the total number of patients treated by each doctor.
-- Version 1
SELECT a.DoctorID, COUNT(DISTINCT a.PatientID) AS Total_Patients
FROM Appointments a
JOIN Treatments t ON a.AppointmentID = t.AppointmentID
GROUP BY a.DoctorID;

-- Version 2
SELECT d.FirstName, d.LastName, COUNT(DISTINCT a.PatientID) AS Total_Patients
FROM Doctors d
JOIN Appointments a ON d.DoctorID = a.DoctorID
JOIN Treatments t ON a.AppointmentID = t.AppointmentID
GROUP BY d.FirstName, d.LastName;


-- ================================
-- Q7. Find the doctor who generated the highest billing amount.
-- Version 1
SELECT DoctorID, SUM(BillingAmount) AS Total_Billing
FROM Billing b
JOIN Appointments a ON b.AppointmentID = a.AppointmentID
GROUP BY DoctorID
ORDER BY Total_Billing DESC
LIMIT 1;

-- Version 2
SELECT d.FirstName, d.LastName, SUM(b.BillingAmount) AS Total_Billing
FROM Doctors d
JOIN Appointments a ON d.DoctorID = a.DoctorID
JOIN Billing b ON a.AppointmentID = b.AppointmentID
GROUP BY d.FirstName, d.LastName
ORDER BY Total_Billing DESC
LIMIT 1;


-- ================================
-- Q8. List doctors who have not had any appointments.
-- Version 1
SELECT DoctorID FROM Doctors
WHERE DoctorID NOT IN (SELECT DISTINCT DoctorID FROM Appointments);

-- Version 2
SELECT d.FirstName, d.LastName
FROM Doctors d
LEFT JOIN Appointments a ON d.DoctorID = a.DoctorID
WHERE a.DoctorID IS NULL;


-- ================================
-- Q9. Rank doctors by the total number of treatments performed.
-- Version 1
SELECT a.DoctorID, COUNT(t.TreatmentID) AS Total_Treatments,
       RANK() OVER (ORDER BY COUNT(t.TreatmentID) DESC) AS Rank_By_Treatment
FROM Appointments a
JOIN Treatments t ON a.AppointmentID = t.AppointmentID
GROUP BY a.DoctorID;

-- Version 2
SELECT d.FirstName, d.LastName, COUNT(t.TreatmentID) AS Total_Treatments,
       RANK() OVER (ORDER BY COUNT(t.TreatmentID) DESC) AS Rank_By_Treatment
FROM Doctors d
JOIN Appointments a ON d.DoctorID = a.DoctorID
JOIN Treatments t ON a.AppointmentID = t.AppointmentID
GROUP BY d.FirstName, d.LastName;


-- ================================
-- Q10. Find the doctor with the least average billing per appointment.
-- Version 1
SELECT DoctorID, AVG(BillingAmount) AS Avg_Billing
FROM Billing b
JOIN Appointments a ON b.AppointmentID = a.AppointmentID
GROUP BY DoctorID
ORDER BY Avg_Billing ASC
LIMIT 1;

-- Version 2
SELECT d.FirstName, d.LastName, AVG(b.BillingAmount) AS Avg_Billing
FROM Doctors d
JOIN Appointments a ON d.DoctorID = a.DoctorID
JOIN Billing b ON a.AppointmentID = b.AppointmentID
GROUP BY d.FirstName, d.LastName
ORDER BY Avg_Billing ASC
LIMIT 1;


-- ================================
-- Q11. Find the top 5 patients by total billing amount.
-- Version 1
SELECT PatientID, SUM(BillingAmount) AS Total_Billing
FROM Billing b
JOIN Appointments a ON b.AppointmentID = a.AppointmentID
GROUP BY PatientID
ORDER BY Total_Billing DESC
LIMIT 5;

-- Version 2
SELECT p.FirstName, p.LastName, SUM(b.BillingAmount) AS Total_Billing
FROM Patients p
JOIN Appointments a ON p.PatientID = a.PatientID
JOIN Billing b ON a.AppointmentID = b.AppointmentID
GROUP BY p.FirstName, p.LastName
ORDER BY Total_Billing DESC
LIMIT 5;


-- ================================
-- Q12. Show patients who had more than 3 appointments.
-- Version 1
SELECT PatientID, COUNT(AppointmentID) AS Total_Appointments
FROM Appointments
GROUP BY PatientID
HAVING Total_Appointments > 3;

-- Version 2
SELECT p.FirstName, p.LastName, COUNT(a.AppointmentID) AS Total_Appointments
FROM Patients p
JOIN Appointments a ON p.PatientID = a.PatientID
GROUP BY p.FirstName, p.LastName
HAVING COUNT(a.AppointmentID) > 3;


-- ================================
-- Q13. List patients who visited more than 1 department.
-- Version 1
SELECT p.PatientID
FROM Patients p
JOIN Appointments a ON p.PatientID = a.PatientID
JOIN Doctors d ON a.DoctorID = d.DoctorID
GROUP BY p.PatientID
HAVING COUNT(DISTINCT d.DepartmentID) > 1;

-- Version 2
SELECT p.FirstName, p.LastName, COUNT(DISTINCT d.DepartmentID) AS Total_Departments
FROM Patients p
JOIN Appointments a ON p.PatientID = a.PatientID
JOIN Doctors d ON a.DoctorID = d.DoctorID
GROUP BY p.FirstName, p.LastName
HAVING COUNT(DISTINCT d.DepartmentID) > 1;


-- ================================
-- Q14. Find patients who had an appointment but no treatment recorded.
-- Version 1
SELECT a.PatientID
FROM Appointments a
LEFT JOIN Treatments t ON a.AppointmentID = t.AppointmentID
WHERE t.TreatmentID IS NULL;

-- Version 2
SELECT p.FirstName, p.LastName
FROM Patients p
JOIN Appointments a ON p.PatientID = a.PatientID
LEFT JOIN Treatments t ON a.AppointmentID = t.AppointmentID
WHERE t.TreatmentID IS NULL;


-- ================================
-- Q15. Find patients who had a treatment but no billing record.
-- Version 1
SELECT DISTINCT a.PatientID
FROM Appointments a
JOIN Treatments t ON a.AppointmentID = t.AppointmentID
LEFT JOIN Billing b ON a.AppointmentID = b.AppointmentID
WHERE b.BillingID IS NULL;

-- Version 2
SELECT DISTINCT p.FirstName, p.LastName
FROM Patients p
JOIN Appointments a ON p.PatientID = a.PatientID
JOIN Treatments t ON a.AppointmentID = t.AppointmentID
LEFT JOIN Billing b ON a.AppointmentID = b.AppointmentID
WHERE b.BillingID IS NULL;


-- ================================
-- Q16. Show the most common treatment type.
SELECT TreatmentGiven, COUNT(*) AS Frequency
FROM Treatments
GROUP BY TreatmentGiven
ORDER BY Frequency DESC
LIMIT 1;


-- ================================
-- Q17. Find the average number of treatments per appointment.
SELECT AVG(TreatmentCount) AS Avg_Treatments_Per_Appointment
FROM (
  SELECT AppointmentID, COUNT(*) AS TreatmentCount
  FROM Treatments
  GROUP BY AppointmentID
) AS TreatmentStats;


-- ================================
-- Q18. List doctors who performed more than the average treatments per doctor.
SELECT a.DoctorID, COUNT(t.TreatmentID) AS Total_Treatments
FROM Appointments a
JOIN Treatments t ON a.AppointmentID = t.AppointmentID
GROUP BY a.DoctorID
HAVING Total_Treatments > (
  SELECT AVG(TreatmentCount)
  FROM (
    SELECT a2.DoctorID, COUNT(t2.TreatmentID) AS TreatmentCount
    FROM Appointments a2
    JOIN Treatments t2 ON a2.AppointmentID = t2.AppointmentID
    GROUP BY a2.DoctorID
  ) AS AvgTreatments
);

SELECT d.FirstName, d.LastName, COUNT(t.TreatmentID) AS Total_Treatments
FROM Doctors d
JOIN Appointments a ON d.DoctorID = a.DoctorID
JOIN Treatments t ON a.AppointmentID = t.AppointmentID
GROUP BY d.FirstName, d.LastName
HAVING COUNT(t.TreatmentID) > (
  SELECT AVG(TreatmentCount)
  FROM (
    SELECT a2.DoctorID, COUNT(t2.TreatmentID) AS TreatmentCount
    FROM Appointments a2
    JOIN Treatments t2 ON a2.AppointmentID = t2.AppointmentID
    GROUP BY a2.DoctorID
  ) AS AvgTreatments
);


-- ================================
-- Q19. Find the patients who received multiple treatments in the same appointment.
SELECT AppointmentID, PatientID
FROM Appointments a
JOIN Treatments t ON a.AppointmentID = t.AppointmentID
GROUP BY AppointmentID, PatientID
HAVING COUNT(t.TreatmentID) > 1;

SELECT p.FirstName, p.LastName, a.AppointmentID, COUNT(t.TreatmentID) AS Total_Treatments
FROM Patients p
JOIN Appointments a ON p.PatientID = a.PatientID
JOIN Treatments t ON a.AppointmentID = t.AppointmentID
GROUP BY p.FirstName, p.LastName, a.AppointmentID
HAVING COUNT(t.TreatmentID) > 1;


-- ================================
-- Q20. Find treatments that were performed by only one doctor.
SELECT t.TreatmentGiven
FROM Treatments t
JOIN Appointments a ON t.AppointmentID = a.AppointmentID
GROUP BY t.TreatmentGiven
HAVING COUNT(DISTINCT a.DoctorID) = 1;

SELECT t.TreatmentGiven, COUNT(DISTINCT a.DoctorID) AS Doctor_Count
FROM Treatments t
JOIN Appointments a ON t.AppointmentID = a.AppointmentID
JOIN Doctors d ON a.DoctorID = d.DoctorID
GROUP BY t.TreatmentGiven
HAVING COUNT(DISTINCT a.DoctorID) = 1;
