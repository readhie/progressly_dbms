

CREATE DATABASE IF NOT EXISTS Progressly_Phase2DB;
USE Progressly_Phase2DB;

-- Drop tables in child-to-parent order so this script can be rerun.
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS GoalProgress;
DROP TABLE IF EXISTS Achievement;
DROP TABLE IF EXISTS JournalEntry;
DROP TABLE IF EXISTS ProjectSkill;
DROP TABLE IF EXISTS UserSkill;
DROP TABLE IF EXISTS LearningGoal;
DROP TABLE IF EXISTS Project;
DROP TABLE IF EXISTS Skill;
DROP TABLE IF EXISTS PrivacySetting;
DROP TABLE IF EXISTS Profile;
DROP TABLE IF EXISTS `User`;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. USER
CREATE TABLE `User` (
    User_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Username VARCHAR(50) NOT NULL UNIQUE,
    Email VARCHAR(254) NOT NULL UNIQUE,
    Password_Hash VARCHAR(255) NOT NULL,
    Account_Creation_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Account_Status ENUM('Active','Suspended','Deactivated')
        NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB;

-- 2. PROFILE (one profile per user)
CREATE TABLE Profile (
    Profile_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    User_ID BIGINT UNSIGNED NOT NULL UNIQUE,
    First_Name VARCHAR(80) NOT NULL,
    Middle_Name VARCHAR(80) NULL,
    Last_Name VARCHAR(80) NOT NULL,
    Profile_Bio TEXT NULL,
    Profile_Photo VARCHAR(2048) NULL,
    Location VARCHAR(150) NULL,
    Education VARCHAR(255) NULL,
    Career_Interest VARCHAR(255) NULL,
    Contact_Email VARCHAR(254) NULL,
    Profile_Creation_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Social_Links TEXT NULL,
    CONSTRAINT fk_p2_profile_user
        FOREIGN KEY (User_ID) REFERENCES `User`(User_ID)
) ENGINE=InnoDB;

-- 3. PRIVACY SETTING (one settings row per user)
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
    CONSTRAINT fk_p2_privacy_user
        FOREIGN KEY (User_ID) REFERENCES `User`(User_ID)
) ENGINE=InnoDB;

-- 4. SKILL (master catalogue)
CREATE TABLE Skill (
    Skill_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Skill_Name VARCHAR(100) NOT NULL UNIQUE,
    Skill_Category VARCHAR(100) NOT NULL,
    Skill_Description TEXT NULL,
    Skill_Status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB;

-- 5. USERSKILL (resolves User <-> Skill many-to-many)
CREATE TABLE UserSkill (
    UserSkill_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    User_ID BIGINT UNSIGNED NOT NULL,
    Skill_ID BIGINT UNSIGNED NOT NULL,
    Proficiency_Level ENUM('Beginner','Intermediate','Advanced','Expert') NOT NULL,
    Experience_Months SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    Date_Added DATE NOT NULL DEFAULT (CURRENT_DATE),
    Last_Updated DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_p2_user_skill UNIQUE (User_ID, Skill_ID),
    CONSTRAINT fk_p2_userskill_user
        FOREIGN KEY (User_ID) REFERENCES `User`(User_ID),
    CONSTRAINT fk_p2_userskill_skill
        FOREIGN KEY (Skill_ID) REFERENCES Skill(Skill_ID),
    CONSTRAINT chk_p2_experience CHECK (Experience_Months >= 0)
) ENGINE=InnoDB;

-- 6. PROJECT
CREATE TABLE Project (
    Project_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    User_ID BIGINT UNSIGNED NOT NULL,
    Project_Title VARCHAR(200) NOT NULL,
    Project_Description TEXT NULL,
    Start_Date DATE NULL,
    End_Date DATE NULL,
    Project_URL VARCHAR(2048) NULL,
    Project_Status ENUM('Planned','Ongoing','Completed','Archived')
        NOT NULL DEFAULT 'Planned',
    Project_Type VARCHAR(100) NULL,
    CONSTRAINT fk_p2_project_user
        FOREIGN KEY (User_ID) REFERENCES `User`(User_ID),
    CONSTRAINT chk_p2_project_dates
        CHECK (End_Date IS NULL OR Start_Date IS NULL OR End_Date >= Start_Date)
) ENGINE=InnoDB;

-- 7. PROJECTSKILL (resolves Project <-> Skill many-to-many)
CREATE TABLE ProjectSkill (
    ProjectSkill_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Project_ID BIGINT UNSIGNED NOT NULL,
    Skill_ID BIGINT UNSIGNED NOT NULL,
    Usage_Description TEXT NULL,
    Skill_Contribution_Level ENUM('Low','Medium','High','Primary') NULL,
    CONSTRAINT uq_p2_project_skill UNIQUE (Project_ID, Skill_ID),
    CONSTRAINT fk_p2_projectskill_project
        FOREIGN KEY (Project_ID) REFERENCES Project(Project_ID),
    CONSTRAINT fk_p2_projectskill_skill
        FOREIGN KEY (Skill_ID) REFERENCES Skill(Skill_ID)
) ENGINE=InnoDB;

-- 8. JOURNAL ENTRY
CREATE TABLE JournalEntry (
    Journal_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    User_ID BIGINT UNSIGNED NOT NULL,
    Entry_Title VARCHAR(200) NOT NULL,
    Entry_Content TEXT NOT NULL,
    Entry_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Mood VARCHAR(40) NULL,
    Visibility_Status ENUM('Private','Connections','Public')
        NOT NULL DEFAULT 'Private',
    Last_Updated DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_p2_journal_user
        FOREIGN KEY (User_ID) REFERENCES `User`(User_ID)
) ENGINE=InnoDB;

-- 9. LEARNING GOAL
CREATE TABLE LearningGoal (
    Goal_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    User_ID BIGINT UNSIGNED NOT NULL,
    Goal_Title VARCHAR(200) NOT NULL,
    Goal_Description TEXT NULL,
    Start_Date DATE NOT NULL DEFAULT (CURRENT_DATE),
    Target_Date DATE NULL,
    Goal_Status ENUM('Not Started','In Progress','Completed','Cancelled')
        NOT NULL DEFAULT 'Not Started',
    Target_Value DECIMAL(10,2) NULL,
    Current_Value DECIMAL(10,2) NOT NULL DEFAULT 0,
    CONSTRAINT fk_p2_goal_user
        FOREIGN KEY (User_ID) REFERENCES `User`(User_ID),
    CONSTRAINT chk_p2_goal_dates
        CHECK (Target_Date IS NULL OR Target_Date >= Start_Date),
    CONSTRAINT chk_p2_goal_values
        CHECK (Current_Value >= 0 AND (Target_Value IS NULL OR Target_Value >= 0))
) ENGINE=InnoDB;

-- 10. GOAL PROGRESS
CREATE TABLE GoalProgress (
    Progress_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Goal_ID BIGINT UNSIGNED NOT NULL,
    Progress_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Progress_Value DECIMAL(10,2) NOT NULL,
    Progress_Note TEXT NULL,
    CONSTRAINT fk_p2_progress_goal
        FOREIGN KEY (Goal_ID) REFERENCES LearningGoal(Goal_ID),
    CONSTRAINT chk_p2_progress_value CHECK (Progress_Value >= 0)
) ENGINE=InnoDB;

-- 11. ACHIEVEMENT
CREATE TABLE Achievement (
    Achievement_ID BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    User_ID BIGINT UNSIGNED NOT NULL,
    Achievement_Title VARCHAR(200) NOT NULL,
    Achievement_Description TEXT NULL,
    Achievement_Type VARCHAR(100) NOT NULL,
    Issuing_Organization VARCHAR(200) NULL,
    Achievement_Date DATE NULL,
    Verification_URL VARCHAR(2048) NULL,
    CONSTRAINT fk_p2_achievement_user
        FOREIGN KEY (User_ID) REFERENCES `User`(User_ID)
) ENGINE=InnoDB;

-- SAMPLE DATA (fictional records to demonstrate the schema)
INSERT INTO `User`
(User_ID, Username, Email, Password_Hash, Account_Status) VALUES
(1, 'riya_demo', 'riya.demo@example.com', 'demo_hash_1', 'Active'),
(2, 'arjun_demo', 'arjun.demo@example.com', 'demo_hash_2', 'Active');

INSERT INTO Profile
(Profile_ID, User_ID, First_Name, Middle_Name, Last_Name, Education, Career_Interest, Social_Links)
VALUES
(1, 1, 'Riya', NULL, 'Sharma', 'B.Tech CSE', 'Web Development',
 'GitHub: https://github.com/riya-demo; LinkedIn: https://linkedin.com/in/riya-demo'),
(2, 2, 'Arjun', 'K', 'Mehta', 'B.Tech CSE AI/ML', 'Machine Learning',
 'GitHub: https://github.com/arjun-demo');

INSERT INTO PrivacySetting (Privacy_ID, User_ID) VALUES
(1, 1), (2, 2);

INSERT INTO Skill (Skill_ID, Skill_Name, Skill_Category, Skill_Description) VALUES
(1, 'Java', 'Programming', 'Object-oriented programming language'),
(2, 'React', 'Web Development', 'Frontend user-interface library'),
(3, 'Python', 'Programming', 'General-purpose programming language');

INSERT INTO UserSkill
(UserSkill_ID, User_ID, Skill_ID, Proficiency_Level, Experience_Months) VALUES
(1, 1, 1, 'Intermediate', 8),
(2, 1, 2, 'Beginner', 3),
(3, 2, 3, 'Advanced', 18);

INSERT INTO Project
(Project_ID, User_ID, Project_Title, Project_Description, Start_Date, End_Date, Project_Status, Project_Type)
VALUES
(1, 1, 'Progress Tracker', 'A student growth tracking application',
 '2026-08-01', NULL, 'Ongoing', 'Web Application'),
(2, 2, 'Student Predictor', 'A machine learning mini project',
 '2026-07-10', '2026-09-20', 'Completed', 'Machine Learning');

INSERT INTO ProjectSkill
(ProjectSkill_ID, Project_ID, Skill_ID, Usage_Description, Skill_Contribution_Level) VALUES
(1, 1, 2, 'Built reusable frontend components', 'Primary'),
(2, 2, 3, 'Implemented data preprocessing', 'High');

INSERT INTO JournalEntry
(Journal_ID, User_ID, Entry_Title, Entry_Content, Mood) VALUES
(1, 1, 'First project milestone', 'Completed the dashboard layout.', 'Happy'),
(2, 2, 'Learning reflection', 'Practised model evaluation metrics.', 'Focused');

INSERT INTO LearningGoal
(Goal_ID, User_ID, Goal_Title, Goal_Description, Start_Date, Target_Date, Goal_Status, Target_Value, Current_Value)
VALUES
(1, 1, 'Learn React', 'Complete core React topics',
 '2026-10-01', '2026-12-15', 'In Progress', 20, 8),
(2, 2, 'Build ML portfolio', 'Complete two ML projects',
 '2026-09-01', '2027-01-31', 'In Progress', 2, 1);

INSERT INTO GoalProgress
(Progress_ID, Goal_ID, Progress_Date, Progress_Value, Progress_Note) VALUES
(1, 1, '2026-10-15 18:00:00', 4, 'Completed components and props'),
(2, 1, '2026-11-01 18:00:00', 8, 'Practised hooks'),
(3, 2, '2026-10-20 17:00:00', 1, 'Completed first project');

INSERT INTO Achievement
(Achievement_ID, User_ID, Achievement_Title, Achievement_Type, Issuing_Organization, Achievement_Date)
VALUES
(1, 1, 'Web Development Internship', 'Internship', 'SkillCraft Technologies', '2026-10-10'),
(2, 2, 'Python Fundamentals', 'Course', 'Example Learning', '2026-09-15');

-- VERIFICATION QUERIES: run these after the CREATE and INSERT statements.

-- 1. List all tables (screenshot evidence)
SHOW TABLES;

-- 2. Inspect important table structures
DESCRIBE `User`;
DESCRIBE Profile;
DESCRIBE UserSkill;
DESCRIBE ProjectSkill;
DESCRIBE LearningGoal;
DESCRIBE GoalProgress;

-- 3. Confirm inserted records
SELECT * FROM `User`;
SELECT * FROM Profile;
SELECT * FROM Skill;
SELECT * FROM Project;

-- 4. One-to-one relationship: User + Profile + PrivacySetting
SELECT u.User_ID, u.Username, p.First_Name, p.Last_Name,
       ps.Profile_Visibility, ps.Journal_Visibility
FROM `User` AS u
JOIN Profile AS p ON p.User_ID = u.User_ID
JOIN PrivacySetting AS ps ON ps.User_ID = u.User_ID;

-- 5. Many-to-many relationship: User + UserSkill + Skill
SELECT u.Username, s.Skill_Name, us.Proficiency_Level, us.Experience_Months
FROM `User` AS u
JOIN UserSkill AS us ON us.User_ID = u.User_ID
JOIN Skill AS s ON s.Skill_ID = us.Skill_ID
ORDER BY u.Username, s.Skill_Name;

-- 6. Many-to-many relationship: Project + ProjectSkill + Skill
SELECT p.Project_Title, s.Skill_Name, ps.Skill_Contribution_Level,
       ps.Usage_Description
FROM Project AS p
JOIN ProjectSkill AS ps ON ps.Project_ID = p.Project_ID
JOIN Skill AS s ON s.Skill_ID = ps.Skill_ID;

-- 7. One-to-many relationship: LearningGoal + GoalProgress
SELECT u.Username, g.Goal_Title, gp.Progress_Date,
       gp.Progress_Value, gp.Progress_Note
FROM `User` AS u
JOIN LearningGoal AS g ON g.User_ID = u.User_ID
LEFT JOIN GoalProgress AS gp ON gp.Goal_ID = g.Goal_ID
ORDER BY g.Goal_ID, gp.Progress_Date;

-- 8. One-to-many relationship: User + JournalEntry
SELECT u.Username, j.Entry_Title, j.Entry_Date
FROM `User` AS u
JOIN JournalEntry AS j ON j.User_ID = u.User_ID;

-- 9. One-to-many relationship: User + Achievement
SELECT u.Username, a.Achievement_Title, a.Achievement_Type
FROM `User` AS u
JOIN Achievement AS a ON a.User_ID = u.User_ID;

USE Progressly_Phase2DB;

SHOW TABLES;
describe profile;
