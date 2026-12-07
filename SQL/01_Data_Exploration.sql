-- =============================================================
-- HEALTHCARE STAFFING ANALYTICS | DATA EXPLORATION
-- =============================================================
-- OBJECTIVE: Database setup, schema creation, sample data loading, table checks, record-count validation and initial candidate/status exploration.
-- NOTE: Original SQL statements are retained in their supplied order.
-- Review comments explain intent; no query logic has been silently rewritten.

CREATE DATABASE Healthcare_Staffing_Analytics;
use Healthcare_Staffing_Analytics;

-- PURPOSE: Create the Client table to store client master records.
CREATE TABLE Client (
    Client_ID INT PRIMARY KEY,
    Client_Name VARCHAR(255) NOT NULL,
    Client_location VARCHAR(255)
);

-- PURPOSE: Create the Candidates table to store candidate profiles and qualifications.
CREATE TABLE Candidates (
    Candidate_ID INT PRIMARY KEY,
    Candidate_Name VARCHAR(100) NOT NULL,
    Candidate_Title VARCHAR(100) NOT NULL,
    Years_Experience DECIMAL(4,1) NOT NULL,
    Location_Preference VARCHAR(100) NOT NULL,
    Pay_Expectation DECIMAL(10,2) NOT NULL,
    License_Certification VARCHAR(255) NOT NULL,
    Education VARCHAR(100) NOT NULL
);

-- PURPOSE: Create the Recruiters table to store recruiter details.
CREATE TABLE Recruiters (
    Recruiter_ID INT PRIMARY KEY,
    Recruiter_Name VARCHAR(100) NOT NULL,
    Recruiter_Email VARCHAR(150) UNIQUE,
    Recruiter_Status VARCHAR(20) NOT NULL,
    Joining_Date DATE
);

-- PURPOSE: Create the Job_Orders table to store client job requirements.
CREATE TABLE Job_Orders (
    Job_ID INT PRIMARY KEY,
    Client_ID INT NOT NULL,
    Job_Title VARCHAR(100) NOT NULL,
    Job_Description VARCHAR(1000),
    Posted_Date DATE NOT NULL,
    Start_Date DATE NOT NULL,
    End_Date DATE NOT NULL,
    Client_Pay_Rate DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (Client_ID) REFERENCES Client(Client_ID)
);

-- PURPOSE: Create the Submissions table to track candidate submissions against job orders.
CREATE TABLE Submissions (
    Submission_ID INT PRIMARY KEY,
    Candidate_ID INT NOT NULL,
    Job_ID INT NOT NULL,
    Recruiter_ID INT NOT NULL,
    Submission_Date DATE NOT NULL,
    Submission_Status VARCHAR(50) NOT NULL,
    Comments VARCHAR(500),

    FOREIGN KEY (Candidate_ID) REFERENCES Candidates(Candidate_ID),
    FOREIGN KEY (Job_ID) REFERENCES Job_Orders(Job_ID),
    FOREIGN KEY (Recruiter_ID) REFERENCES Recruiters(Recruiter_ID)
);

-- PURPOSE: Create the Interviews table to track interview stages and outcomes.
CREATE TABLE Interviews (
    Interview_ID INT PRIMARY KEY,
    Submission_ID INT NOT NULL,
    Interview_Type VARCHAR(50) NOT NULL,
    Interview_Date DATE NOT NULL,
    Interview_Status VARCHAR(20) NOT NULL,
    Rejection_Reason VARCHAR(100),

    FOREIGN KEY (Submission_ID)
        REFERENCES Submissions(Submission_ID)
);

-- PURPOSE: Create the Placements table to store placement and financial details.
CREATE TABLE Placements (
    Placement_ID INT PRIMARY KEY,
    Submission_ID INT NOT NULL UNIQUE,
    Placement_Date DATE NOT NULL,
    Placement_Status VARCHAR(50) NOT NULL,
    Start_Date DATE NOT NULL,
    End_Date DATE NOT NULL,
    Pay_Rate DECIMAL(10,2) NOT NULL,
    Bill_Rate DECIMAL(10,2) NOT NULL,

    FOREIGN KEY (Submission_ID)
        REFERENCES Submissions(Submission_ID)
);

-- PURPOSE: Verify that all seven tables were created.
SHOW TABLES;

-- PURPOSE: Inspect the structure of all seven tables.
DESCRIBE Client;
DESCRIBE Candidates;
DESCRIBE Recruiters;
DESCRIBE Job_Orders;
DESCRIBE Submissions;
DESCRIBE Interviews;
DESCRIBE Placements;

-- PURPOSE: Insert client master records.
INSERT INTO Client
(Client_ID, Client_Name, Client_Location)
VALUES
(1, 'Sunrise Medical Center', 'New York, NY'),
(2, 'Green Valley Hospital', 'Texas, TX'),
(3, 'CarePoint Health', 'New Jersey, NJ'),
(4, 'Metro General Hospital', 'California, CA'),
(5, 'Pioneer Healthcare Group', 'Florida, FL');

-- PURPOSE: Insert job order records associated with clients.
INSERT INTO Job_Orders
(Job_ID, Client_ID, Job_Title, Job_Description,
 Posted_Date, Start_Date, End_Date, Client_Pay_Rate)
VALUES
(301, 1, 'RN ICU', 'ICU Registered Nurse - Night Shift', '2026-10-01', '2026-12-01', '2027-06-01', 85.00),
(302, 2, 'RN ER', 'Emergency Room Registered Nurse', '2026-10-05', '2026-12-10', '2027-06-10', 78.00),
(303, 3, 'CT Technologist', 'CT Scan Technologist - Contract', '2026-10-08', '2026-12-15', '2027-06-15', 65.00),
(304, 4, 'MRI Technologist', 'MRI Technologist - Day Shift', '2026-10-10', '2026-12-20', '2027-06-20', 72.00),
(305, 5, 'Respiratory Therapist', 'Respiratory Therapist - ICU', '2026-10-12', '2026-12-05', '2027-06-05', 60.00),
(306, 2, 'Surgical Technologist', 'Surgical Tech - Operating Room', '2026-10-15', '2026-12-12', '2027-06-12', 55.00),
(307, 1, 'LPN', 'Licensed Practical Nurse', '2026-10-18', '2026-12-18', '2027-06-18', 48.00),
(308, 5, 'CNA', 'Certified Nursing Assistant', '2026-10-20', '2026-12-22', '2027-06-22', 35.00);

-- PURPOSE: Insert recruiter master records.
Insert Into Recruiters (Recruiter_ID, Recruiter_Name, Recruiter_Email, Recruiter_Status,Joining_Date)
      Values(201,'Alex Johnson','alex@staffing.com','Active','2022-03-15');
      Insert Into Recruiters (Recruiter_ID, Recruiter_Name, Recruiter_Email, Recruiter_Status,Joining_Date)
           Values (202, 'Maria Smith', 'maria@staffing.com', 'Active', '2023-06-10'),
(203, 'Daniel Lee', 'daniel@staffing.com', 'Active', '2021-11-20'),
(204, 'Sophia Clark', 'sophia@staffing.com', 'Inactive', '2020-08-05');

-- PURPOSE: Insert candidate profiles and qualifications.
INSERT INTO Candidates
(Candidate_ID, Candidate_Name, Candidate_Title, Years_Experience,
 Location_Preference, Pay_Expectation, License_Certification, Education)
VALUES
(101, 'John Miller', 'RN ICU', 6.5, 'New York', 48.00, 'BLS, ACLS, RN License', 'BSN'),
(102, 'Sarah Wilson', 'RN ER', 4.0, 'Texas', 42.00, 'BLS, ACLS, RN License', 'BSN'),
(103, 'Michael Brown', 'CT Technologist', 5.5, 'New Jersey', 38.00, 'ARRT, BLS', 'Associate Degree'),
(104, 'Emily Davis', 'MRI Technologist', 7.0, 'California', 45.00, 'ARRT, BLS', 'Bachelor Degree'),
(105, 'David Garcia', 'Respiratory Therapist', 3.5, 'Florida', 36.00, 'RRT, BLS, ACLS', 'Associate Degree'),
(106, 'Jessica Taylor', 'Surgical Technologist', 4.5, 'Texas', 32.00, 'BLS, CST', 'Associate Degree'),
(107, 'Robert Anderson', 'LPN', 8.0, 'New York', 30.00, 'LPN License, BLS', 'Diploma'),
(108, 'Amanda Thomas', 'CNA', 2.5, 'Florida', 22.00, 'CNA Certification, BLS', 'High School');

-- PURPOSE: Record candidate submissions against job orders.
INSERT INTO Submissions
(Submission_ID, Candidate_ID, Job_ID, Recruiter_ID,
 Submission_Date, Submission_Status, Comments)
VALUES
(401, 101, 301, 201, '2026-10-21', 'Interview', 'ICU experience verified'),
(402, 102, 302, 202, '2026-10-22', 'Interview', 'ER experience verified'),
(403, 103, 303, 203, '2026-10-23', 'Submitted', 'ARRT certification verified'),
(404, 104, 304, 201, '2026-10-24', 'Rejected', 'Client rejected profile'),
(405, 105, 305, 202, '2026-10-25', 'Interview', 'RRT certification verified'),
(406, 106, 306, 203, '2026-10-26', 'Submitted', 'CST certification verified'),
(407, 107, 307, 201, '2026-10-27', 'Placed', 'Selected by client'),
(408, 108, 308, 202, '2026-10-28', 'Withdrawn', 'Candidate withdrew'),
(409, 101, 302, 203, '2026-10-29', 'Submitted', 'Additional ER opportunity'),
(410, 102, 301, 201, '2026-10-30', 'Rejected', 'Insufficient ICU experience'),
(411, 103, 303, 202, '2026-10-31', 'Interview', 'Second application recorded'),
(412, 105, 305, 203, '2026-11-01', 'Submitted', 'Profile resubmitted');

-- PURPOSE: Record interview stages and outcomes.
INSERT INTO Interviews
(Interview_ID, Submission_ID, Interview_Type,
 Interview_Date, Interview_Status, Rejection_Reason)
VALUES
(501, 401, 'Initial Screening', '2026-10-23', 'Selected', NULL),
(502, 401, 'Client Interview', '2026-10-25', 'Selected', NULL),
(503, 402, 'Initial Screening', '2026-10-24', 'Selected', NULL),
(504, 402, 'Client Interview', '2026-10-27', 'Rejected', 'Lack of relevant experience'),
(505, 405, 'Initial Screening', '2026-10-28', 'Selected', NULL),
(506, 411, 'Initial Screening', '2026-11-03', 'Rejected', 'Client requirement mismatch'),
(507, 407, 'Client Interview', '2026-10-30', 'Selected', NULL);

-- PURPOSE: Record successful placements and financial details.
INSERT INTO Placements
(Placement_ID, Submission_ID, Placement_Date, Placement_Status,
 Start_Date, End_Date, Pay_Rate, Bill_Rate)
VALUES
(601, 407, '2026-11-02', 'Active', '2026-12-18', '2027-06-18', 32.00, 48.00),
(602, 401, '2026-11-05', 'Active', '2026-12-01', '2027-06-01', 65.00, 85.00),
(603, 405, '2026-11-08', 'Active', '2026-12-05', '2027-06-05', 45.00, 60.00);

-- PURPOSE: Review sample records loaded into the
-- Submissions, Interviews and Candidates tables.
SELECT * FROM submissions;
SELECT * FROM interviews;
SELECT * FROM candidates;

-- PURPOSE: Validate the total number of records inserted
-- into each table to confirm sample data availability.
SELECT 'Client' AS Table_Name, COUNT(*) AS Total_Records FROM Client
UNION ALL
SELECT 'Candidates', COUNT(*) FROM Candidates
UNION ALL
SELECT 'Recruiters', COUNT(*) FROM Recruiters
UNION ALL
SELECT 'Job_Orders', COUNT(*) FROM Job_Orders
UNION ALL
SELECT 'Submissions', COUNT(*) FROM Submissions
UNION ALL
SELECT 'Interviews', COUNT(*) FROM Interviews
UNION ALL
SELECT 'Placements', COUNT(*) FROM Placements;

-- PURPOSE: Identify candidates who have submissions
-- but have never been associated with an interview.
SELECT
    C.Candidate_ID,
    C.Candidate_Name
FROM Candidates C
WHERE EXISTS (
    SELECT 1
    FROM Submissions S
    WHERE S.Candidate_ID = C.Candidate_ID
)
AND NOT EXISTS (
    SELECT 1
    FROM Submissions S1
    JOIN Interviews I1
        ON I1.Submission_ID = S1.Submission_ID
    WHERE S1.Candidate_ID = C.Candidate_ID
);

-- PURPOSE: Identify all distinct submission statuses
-- available in the recruitment pipeline.
Select Distinct Submission_status
from Submissions
order by Submission_status;
