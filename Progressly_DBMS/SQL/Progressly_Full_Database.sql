-- ==========================================================
-- PROGRESSLY FULL DATABASE EXPORT (Self-Contained)
-- Includes Normalized Schema (BCNF), Sample Data, Procedures,
-- Functions, Cursors, and Triggers
-- ==========================================================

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

-- ==========================================================
-- STORED ROUTINES, CURSORS & TRIGGERS
-- ==========================================================

-- CURSOR PROGRAM 1: 
DROP PROCEDURE IF EXISTS cursor_user_project_summary;
DELIMITER $$

CREATE PROCEDURE cursor_user_project_summary()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_user_id BIGINT UNSIGNED;
    DECLARE v_username VARCHAR(50);
    DECLARE v_total INT DEFAULT 0;
    DECLARE v_completed INT DEFAULT 0;
    DECLARE v_ongoing INT DEFAULT 0;

    DECLARE cur_users CURSOR FOR
        SELECT User_ID, Username
        FROM `User`
        ORDER BY User_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_project_summary;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_project_summary;
    CREATE TEMPORARY TABLE tmp_project_summary (
        User_ID BIGINT UNSIGNED,
        Username VARCHAR(50),
        Total_Projects INT,
        Completed_Projects INT,
        Ongoing_Projects INT
    );

    OPEN cur_users;

    read_loop: LOOP
        FETCH cur_users INTO v_user_id, v_username;

        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        SELECT COUNT(*),
               COALESCE(SUM(Project_Status = 'Completed'), 0),
               COALESCE(SUM(Project_Status = 'Ongoing'), 0)
        INTO v_total, v_completed, v_ongoing
        FROM Project
        WHERE User_ID = v_user_id;

        INSERT INTO tmp_project_summary
        VALUES (v_user_id, v_username, v_total, v_completed, v_ongoing);
    END LOOP;

    CLOSE cur_users;

    SELECT * FROM tmp_project_summary ORDER BY User_ID;
    DROP TEMPORARY TABLE IF EXISTS tmp_project_summary;
END$$

DELIMITER ;

-- CURSOR PROGRAM 2: cursor_reconcile_goal_progress

DROP PROCEDURE IF EXISTS cursor_reconcile_goal_progress;
DELIMITER $$

CREATE PROCEDURE cursor_reconcile_goal_progress()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_goal_id BIGINT UNSIGNED;
    DECLARE v_target DECIMAL(10,2);
    DECLARE v_latest_value DECIMAL(10,2);

    DECLARE cur_goals CURSOR FOR
        SELECT Goal_ID, Target_Value
        FROM LearningGoal
        ORDER BY Goal_ID;
        DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
        RESIGNAL;

    OPEN cur_goals;

    goal_loop: LOOP
        FETCH cur_goals INTO v_goal_id, v_target;

        IF v_done = 1 THEN
            LEAVE goal_loop;
        END IF;

        SELECT COALESCE(MAX(Progress_Value), 0)
        INTO v_latest_value
        FROM GoalProgress
        WHERE Goal_ID = v_goal_id;

        UPDATE LearningGoal
        SET Current_Value = v_latest_value,
            Goal_Status = CASE
                WHEN v_target IS NOT NULL AND v_target > 0
                     AND v_latest_value >= v_target THEN 'Completed'
                WHEN v_latest_value > 0 THEN 'In Progress'
                ELSE 'Not Started'
            END
        WHERE Goal_ID = v_goal_id;
    END LOOP;

    CLOSE cur_goals;

    SELECT Goal_ID, Goal_Title, Current_Value, Target_Value, Goal_Status
    FROM LearningGoal
    ORDER BY Goal_ID;
END$$

DELIMITER ;

-- STORED PROCEDURE 1: sp_register_progressly_user

DROP PROCEDURE IF EXISTS sp_register_progressly_user;
DELIMITER $$

CREATE PROCEDURE sp_register_progressly_user(
    IN p_username VARCHAR(50),
    IN p_email VARCHAR(254),
    IN p_password_hash VARCHAR(255),
    IN p_first_name VARCHAR(80),
    IN p_middle_name VARCHAR(80),
    IN p_last_name VARCHAR(80),
    OUT p_new_user_id BIGINT UNSIGNED
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_username IS NULL OR TRIM(p_username) = ''
       OR p_email IS NULL OR TRIM(p_email) = ''
       OR p_password_hash IS NULL OR TRIM(p_password_hash) = ''
       OR p_first_name IS NULL OR TRIM(p_first_name) = ''
       OR p_last_name IS NULL OR TRIM(p_last_name) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Required registration fields cannot be empty';
    END IF;

    START TRANSACTION;

    INSERT INTO `User` (Username, Email, Password_Hash)
    VALUES (p_username, p_email, p_password_hash);

    SET p_new_user_id = LAST_INSERT_ID();

    INSERT INTO Profile (User_ID, First_Name, Middle_Name, Last_Name)
    VALUES (p_new_user_id, p_first_name, p_middle_name, p_last_name);

    INSERT INTO PrivacySetting (User_ID)
    VALUES (p_new_user_id);

    COMMIT;
END$$

DELIMITER ;

-- STORED PROCEDURE 2: sp_record_goal_progress
DROP PROCEDURE IF EXISTS sp_record_goal_progress;
DELIMITER $$

CREATE PROCEDURE sp_record_goal_progress(
    IN p_goal_id BIGINT UNSIGNED,
    IN p_progress_value DECIMAL(10,2),
    IN p_progress_note TEXT,
    OUT p_new_progress_id BIGINT UNSIGNED
)
BEGIN
    DECLARE v_goal_exists INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_goal_id IS NULL OR p_progress_value IS NULL
       OR p_progress_value < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Goal ID and a non-negative progress value are required';
    END IF;

    SELECT COUNT(*)
    INTO v_goal_exists
    FROM LearningGoal
    WHERE Goal_ID = p_goal_id;

    IF v_goal_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Learning goal does not exist';
    END IF;

    START TRANSACTION;

    INSERT INTO GoalProgress (Goal_ID, Progress_Value, Progress_Note)
    VALUES (p_goal_id, p_progress_value, p_progress_note);

    SET p_new_progress_id = LAST_INSERT_ID();

    COMMIT;
END$$

DELIMITER ;

-- FUNCTION 1: fn_goal_completion_percentage
DROP FUNCTION IF EXISTS fn_goal_completion_percentage;
DELIMITER $$

CREATE FUNCTION fn_goal_completion_percentage(
    p_goal_id BIGINT UNSIGNED
)
RETURNS DECIMAL(6,2)
READS SQL DATA
BEGIN
    DECLARE v_current DECIMAL(10,2);
    DECLARE v_target DECIMAL(10,2);

    IF p_goal_id IS NULL OR p_goal_id = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A valid Goal_ID is required';
    END IF;

    SELECT Current_Value, Target_Value
    INTO v_current, v_target
    FROM LearningGoal
    WHERE Goal_ID = p_goal_id;

    IF v_target IS NULL OR v_target = 0 THEN
        RETURN NULL;
    END IF;

    RETURN LEAST(100.00, ROUND((v_current / v_target) * 100, 2));
END$$

DELIMITER ;

-- FUNCTION 2: fn_user_project_count
DROP FUNCTION IF EXISTS fn_user_project_count;
DELIMITER $$

CREATE FUNCTION fn_user_project_count(
    p_user_id BIGINT UNSIGNED
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_project_count INT DEFAULT 0;
    DECLARE v_user_exists INT DEFAULT 0;

    IF p_user_id IS NULL OR p_user_id = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A valid User_ID is required';
    END IF;

    SELECT COUNT(*)
    INTO v_user_exists
    FROM `User`
    WHERE User_ID = p_user_id;

    IF v_user_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'User does not exist';
    END IF;

    SELECT COUNT(*)
    INTO v_project_count
    FROM Project
    WHERE User_ID = p_user_id;

    RETURN v_project_count;
END$$

DELIMITER ;

-- TRIGGER 1: trg_goalprogress_after_insert
DROP TRIGGER IF EXISTS trg_goalprogress_after_insert;
DELIMITER $$

CREATE TRIGGER trg_goalprogress_after_insert
AFTER INSERT ON GoalProgress
FOR EACH ROW
BEGIN
    DECLARE v_latest_value DECIMAL(10,2);
    DECLARE v_target DECIMAL(10,2);

    SELECT COALESCE(MAX(Progress_Value), 0)
    INTO v_latest_value
    FROM GoalProgress
    WHERE Goal_ID = NEW.Goal_ID;

    SELECT Target_Value
    INTO v_target
    FROM LearningGoal
    WHERE Goal_ID = NEW.Goal_ID;

    UPDATE LearningGoal
    SET Current_Value = v_latest_value,
        Goal_Status = CASE
            WHEN v_target IS NOT NULL AND v_target > 0
                 AND v_latest_value >= v_target THEN 'Completed'
            WHEN v_latest_value > 0 THEN 'In Progress'
            ELSE 'Not Started'
        END
    WHERE Goal_ID = NEW.Goal_ID;
END$$

DELIMITER ;

-- TRIGGER 2: trg_project_before_update
DROP TRIGGER IF EXISTS trg_project_before_update;
DELIMITER $$

CREATE TRIGGER trg_project_before_update
BEFORE UPDATE ON Project
FOR EACH ROW
BEGIN
    IF NEW.Start_Date IS NOT NULL
       AND NEW.End_Date IS NOT NULL
       AND NEW.End_Date < NEW.Start_Date THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Project end date cannot be earlier than start date';
    END IF;

    IF OLD.Project_Status = 'Completed'
       AND NEW.Project_Status = 'Planned' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A completed project cannot be changed back to Planned';
    END IF;
END$$

DELIMITER ;
