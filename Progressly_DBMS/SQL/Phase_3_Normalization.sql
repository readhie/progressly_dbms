
-- PROGRESSLY DATABASE - PHASE 3
-- NORMALIZATION
CREATE DATABASE IF NOT EXISTS ProgresslyDB;

USE ProgresslyDB;
-- 1. USER TABLE

CREATE TABLE `User` (
    User_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Username VARCHAR(50) NOT NULL UNIQUE,
    Email VARCHAR(254) NOT NULL UNIQUE,
    Password_Hash VARCHAR(255) NOT NULL,
    Account_Creation_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Account_Status ENUM('Active','Suspended','Deactivated')
        NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB;

-- 2. PROFILE TABLE\

CREATE TABLE Profile (
    Profile_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    User_ID BIGINT UNSIGNED NOT NULL UNIQUE,
    First_Name VARCHAR(80) NOT NULL,
    Middle_Name VARCHAR(80),
    Last_Name VARCHAR(80) NOT NULL,
    Profile_Bio TEXT,
    Profile_Photo VARCHAR(2048),
    Location VARCHAR(150),
    Education VARCHAR(255),
    Career_Interest VARCHAR(255),
    Contact_Email VARCHAR(254),
    Profile_Creation_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (User_ID) REFERENCES `User`(User_ID)
) ENGINE=InnoDB;

-- 3. PROFILE SOCIAL LINK TABLE

CREATE TABLE ProfileSocialLink (
    SocialLink_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Profile_ID BIGINT UNSIGNED NOT NULL,
    Social_Link VARCHAR(700) NOT NULL,

    UNIQUE (Profile_ID, Social_Link),

    FOREIGN KEY (Profile_ID) REFERENCES Profile(Profile_ID)
) ENGINE=InnoDB;

-- 4. PRIVACY SETTING TABLE

CREATE TABLE PrivacySetting (
    Privacy_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    User_ID BIGINT UNSIGNED NOT NULL UNIQUE,
    Default_Visibility ENUM('Private','Connections','Public')
        NOT NULL DEFAULT 'Private',
    Profile_Visibility ENUM('Private','Connections','Public')
        NOT NULL DEFAULT 'Public',
    Skills_Visibility ENUM('Private','Connections','Public')
        NOT NULL DEFAULT 'Public',
    Projects_Visibility ENUM('Private','Connections','Public')
        NOT NULL DEFAULT 'Public',
    Achievements_Visibility ENUM('Private','Connections','Public')
        NOT NULL DEFAULT 'Public',
    Journal_Visibility ENUM('Private','Connections','Public')
        NOT NULL DEFAULT 'Private',
    Updated_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (User_ID) REFERENCES `User`(User_ID)
) ENGINE=InnoDB;

-- 5. SKILL TABLE

CREATE TABLE Skill (
    Skill_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Skill_Name VARCHAR(100) NOT NULL UNIQUE,
    Skill_Category VARCHAR(100) NOT NULL,
    Skill_Description TEXT,
    Skill_Status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB;

-- 6. USER SKILL TABLE

CREATE TABLE UserSkill (
    UserSkill_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    User_ID BIGINT UNSIGNED NOT NULL,
    Skill_ID BIGINT UNSIGNED NOT NULL,
    Proficiency_Level ENUM('Beginner','Intermediate','Advanced','Expert')
        NOT NULL,
    Experience_Months SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    Date_Added DATE NOT NULL DEFAULT (CURRENT_DATE),
    Last_Updated DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    UNIQUE (User_ID, Skill_ID),

    FOREIGN KEY (User_ID) REFERENCES `User`(User_ID),
    FOREIGN KEY (Skill_ID) REFERENCES Skill(Skill_ID),

    CHECK (Experience_Months >= 0)
) ENGINE=InnoDB;

-- 7. PROJECT TABLE

CREATE TABLE Project (
    Project_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    User_ID BIGINT UNSIGNED NOT NULL,
    Project_Title VARCHAR(200) NOT NULL,
    Project_Description TEXT,
    Start_Date DATE,
    End_Date DATE,
    Project_URL VARCHAR(2048),
    Project_Status ENUM('Planned','Ongoing','Completed','Archived')
        NOT NULL DEFAULT 'Planned',
    Project_Type VARCHAR(100),

    FOREIGN KEY (User_ID) REFERENCES `User`(User_ID),

    CHECK (
        End_Date IS NULL OR
        Start_Date IS NULL OR
        End_Date >= Start_Date
    )
) ENGINE=InnoDB;

-- 8. PROJECT SKILL TABLE

CREATE TABLE ProjectSkill (
    ProjectSkill_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Project_ID BIGINT UNSIGNED NOT NULL,
    Skill_ID BIGINT UNSIGNED NOT NULL,
    Usage_Description TEXT,
    Skill_Contribution_Level ENUM('Low','Medium','High','Primary'),

    UNIQUE (Project_ID, Skill_ID),

    FOREIGN KEY (Project_ID) REFERENCES Project(Project_ID),
    FOREIGN KEY (Skill_ID) REFERENCES Skill(Skill_ID)
) ENGINE=InnoDB;

-- 9. JOURNAL ENTRY TABLE

CREATE TABLE JournalEntry (
    Journal_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    User_ID BIGINT UNSIGNED NOT NULL,
    Entry_Title VARCHAR(200) NOT NULL,
    Entry_Content TEXT NOT NULL,
    Entry_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Mood VARCHAR(40),
    Visibility_Status ENUM('Private','Connections','Public')
        NOT NULL DEFAULT 'Private',
    Last_Updated DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (User_ID) REFERENCES `User`(User_ID)
) ENGINE=InnoDB;

-- 10. LEARNING GOAL TABLE

CREATE TABLE LearningGoal (
    Goal_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    User_ID BIGINT UNSIGNED NOT NULL,
    Goal_Title VARCHAR(200) NOT NULL,
    Goal_Description TEXT,
    Start_Date DATE NOT NULL DEFAULT (CURRENT_DATE),
    Target_Date DATE,
    Goal_Status ENUM('Not Started','In Progress','Completed','Cancelled')
        NOT NULL DEFAULT 'Not Started',
    Target_Value DECIMAL(10,2),
    Current_Value DECIMAL(10,2) NOT NULL DEFAULT 0,

    FOREIGN KEY (User_ID) REFERENCES `User`(User_ID),

    CHECK (Target_Date IS NULL OR Target_Date >= Start_Date),
    CHECK (Current_Value >= 0 AND
           (Target_Value IS NULL OR Target_Value >= 0))
) ENGINE=InnoDB;

-- 11. GOAL PROGRESS TABLE
CREATE TABLE GoalProgress (
    Progress_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Goal_ID BIGINT UNSIGNED NOT NULL,
    Progress_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Progress_Value DECIMAL(10,2) NOT NULL,
    Progress_Note TEXT,

    FOREIGN KEY (Goal_ID) REFERENCES LearningGoal(Goal_ID),

    CHECK (Progress_Value >= 0)
) ENGINE=InnoDB;

-- 12. ACHIEVEMENT TABLE

CREATE TABLE Achievement (
    Achievement_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    User_ID BIGINT UNSIGNED NOT NULL,
    Achievement_Title VARCHAR(200) NOT NULL,
    Achievement_Description TEXT,
    Achievement_Type VARCHAR(100) NOT NULL,
    Issuing_Organization VARCHAR(200),
    Achievement_Date DATE,
    Verification_URL VARCHAR(2048),

    FOREIGN KEY (User_ID) REFERENCES `User`(User_ID)
) ENGINE=InnoDB;


-- ==========================================
-- INSERT SAMPLE DATA
-- ==========================================

INSERT INTO `User`
(User_ID, Username, Email, Password_Hash, Account_Status)
VALUES
(1,'riya_dev','riya@example.com','demo_hash_1','Active'),
(2,'arjun_ai','arjun@example.com','demo_hash_2','Active');


INSERT INTO Profile
(Profile_ID, User_ID, First_Name, Middle_Name, Last_Name,
 Education, Career_Interest)
VALUES
(1,1,'Riya',NULL,'Sharma','B.Tech CSE','Web Development'),
(2,2,'Arjun','K','Mehta','B.Tech CSE AI/ML','Machine Learning');


INSERT INTO ProfileSocialLink
(SocialLink_ID, Profile_ID, Social_Link)
VALUES
(1,1,'https://github.com/riya-demo'),
(2,1,'https://linkedin.com/in/riya-demo'),
(3,2,'https://github.com/arjun-demo');


INSERT INTO PrivacySetting (Privacy_ID, User_ID)
VALUES (1,1),(2,2);


INSERT INTO Skill
(Skill_ID, Skill_Name, Skill_Category, Skill_Description)
VALUES
(1,'Java','Programming','Object-oriented programming language'),
(2,'React','Web Development','Frontend UI library'),
(3,'Python','Programming','General-purpose programming language');


INSERT INTO UserSkill
(UserSkill_ID, User_ID, Skill_ID, Proficiency_Level, Experience_Months)
VALUES
(1,1,1,'Intermediate',8),
(2,1,2,'Beginner',3),
(3,2,3,'Advanced',18);


INSERT INTO Project
(Project_ID, User_ID, Project_Title, Project_Description,
 Start_Date, End_Date, Project_Status, Project_Type)
VALUES
(1,1,'Progress Tracker','A student growth tracking application',
 '2026-08-01',NULL,'Ongoing','Web Application'),
(2,2,'Student Predictor','A machine learning mini project',
 '2026-07-10','2026-09-20','Completed','Machine Learning');


INSERT INTO ProjectSkill
(ProjectSkill_ID, Project_ID, Skill_ID,
 Usage_Description, Skill_Contribution_Level)
VALUES
(1,1,2,'Built reusable frontend components','Primary'),
(2,2,3,'Implemented data preprocessing','High');


INSERT INTO JournalEntry
(Journal_ID, User_ID, Entry_Title, Entry_Content, Mood)
VALUES
(1,1,'First project milestone','Completed the dashboard layout.','Happy'),
(2,2,'Learning reflection','Practised model evaluation metrics.','Focused');


INSERT INTO LearningGoal
(Goal_ID, User_ID, Goal_Title, Goal_Description,
 Start_Date, Target_Date, Goal_Status, Target_Value, Current_Value)
VALUES
(1,1,'Learn React','Complete core React topics',
 '2026-10-01','2026-12-15','In Progress',20,8),
(2,2,'Build ML portfolio','Complete two ML projects',
 '2026-09-01','2027-01-31','In Progress',2,1);


INSERT INTO GoalProgress
(Progress_ID, Goal_ID, Progress_Date, Progress_Value, Progress_Note)
VALUES
(1,1,'2026-10-15 18:00:00',4,'Completed components and props'),
(2,1,'2026-11-01 18:00:00',8,'Practised hooks'),
(3,2,'2026-10-20 17:00:00',1,'Completed first project');


INSERT INTO Achievement
(Achievement_ID, User_ID, Achievement_Title,
 Achievement_Type, Issuing_Organization, Achievement_Date)
VALUES
(1,1,'Web Development Internship','Internship',
 'SkillCraft Technologies','2026-10-10'),
(2,2,'Python Fundamentals','Course',
 'Example Learning','2026-09-15');

-- VERIFICATION QUERIES

-- A. Display all tables
SHOW TABLES;


-- B. Inspect table structures
DESCRIBE `User`;
DESCRIBE Profile;
DESCRIBE UserSkill;
DESCRIBE ProjectSkill;
DESCRIBE GoalProgress;


-- C. User profile and privacy settings
SELECT u.User_ID, u.Username, p.First_Name, p.Last_Name,
       ps.Profile_Visibility, ps.Journal_Visibility
FROM `User` u
JOIN Profile p ON p.User_ID = u.User_ID
JOIN PrivacySetting ps ON ps.User_ID = u.User_ID;


-- D. User skills
SELECT u.Username, s.Skill_Name,
       us.Proficiency_Level, us.Experience_Months
FROM `User` u
JOIN UserSkill us ON us.User_ID = u.User_ID
JOIN Skill s ON s.Skill_ID = us.Skill_ID;


-- E. Projects and skills
SELECT p.Project_Title, s.Skill_Name,
       ps.Skill_Contribution_Level, ps.Usage_Description
FROM Project p
JOIN ProjectSkill ps ON ps.Project_ID = p.Project_ID
JOIN Skill s ON s.Skill_ID = ps.Skill_ID;


-- F. Learning goals and progress
SELECT u.Username, g.Goal_Title, gp.Progress_Date,
       gp.Progress_Value, gp.Progress_Note
FROM `User` u
JOIN LearningGoal g ON g.User_ID = u.User_ID
LEFT JOIN GoalProgress gp ON gp.Goal_ID = g.Goal_ID;


-- G. Journal entries
SELECT u.Username, j.Entry_Title, j.Entry_Date
FROM `User` u
JOIN JournalEntry j ON j.User_ID = u.User_ID;


-- H. Achievements
SELECT u.Username, a.Achievement_Title, a.Achievement_Type
FROM `User` u
JOIN Achievement a ON a.User_ID = u.User_ID;


-- I. Social links
SELECT p.Profile_ID, p.First_Name, sl.Social_Link
FROM Profile p
JOIN ProfileSocialLink sl ON sl.Profile_ID = p.Profile_ID;


-- J. Completion percentage
SELECT Goal_ID, Goal_Title, Current_Value, Target_Value,
       CASE
           WHEN Target_Value IS NULL OR Target_Value = 0 THEN NULL
           ELSE ROUND((Current_Value / Target_Value) * 100, 2)
       END AS Completion_Percentage
FROM LearningGoal;


-- K. Check for duplicate user-skill pairs
SELECT User_ID, Skill_ID, COUNT(*) AS Pair_Count
FROM UserSkill
GROUP BY User_ID, Skill_ID
HAVING COUNT(*) > 1;


-- L. Check referential integrity
SELECT p.Profile_ID
FROM Profile p
LEFT JOIN `User` u ON u.User_ID = p.User_ID
WHERE u.User_ID IS NULL;

USE ProgresslyDB;
SHOW TABLES;
DESCRIBE Profile;
DESCRIBE UserSkill;
DESCRIBE ProjectSkill;
DESCRIBE ProfileSocialLink;
SELECT * FROM `User`;
SELECT * FROM ProfileSocialLink;

SELECT
    u.User_ID,
    u.Username,
    p.First_Name,
    p.Last_Name,
    ps.Profile_Visibility
FROM `User` u
JOIN Profile p ON p.User_ID = u.User_ID
JOIN PrivacySetting ps ON ps.User_ID = u.User_ID;

SELECT
    Goal_ID,
    Goal_Title,
    Current_Value,
    Target_Value,
    ROUND((Current_Value / Target_Value) * 100, 2)
        AS Completion_Percentage
FROM LearningGoal;