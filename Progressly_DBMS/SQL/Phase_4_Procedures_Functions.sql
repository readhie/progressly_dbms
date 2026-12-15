-- PROGRESSLY DBMS PHASE 4 - STORED PROCEDURES & FUNCTIONS
USE ProgresslyDB;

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

-- Execute Stored Procedure 1
SET @new_user_id = NULL;
CALL sp_register_progressly_user('demo_user3','demo3@example.com','demo_hash_3','Maya',NULL,'Kapoor',@new_user_id);
SELECT @new_user_id AS New_User_ID;
SELECT * FROM Profile WHERE User_ID = @new_user_id;
SELECT * FROM PrivacySetting WHERE User_ID = @new_user_id;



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

-- Execute Stored Procedure 2
SET @new_progress_id = NULL;
CALL sp_record_goal_progress(1,12.00,'Completed another React module',@new_progress_id);
SELECT @new_progress_id AS New_Progress_ID;
SELECT * FROM GoalProgress WHERE Progress_ID = @new_progress_id;
SELECT 
    Goal_ID, Current_Value, Goal_Status
FROM
    LearningGoal
WHERE
    Goal_ID = 1;
    
    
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

-- Execute Function 1
SELECT Goal_ID, Goal_Title,
       fn_goal_completion_percentage(Goal_ID) AS Completion_Percentage
FROM LearningGoal;
    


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

-- Execute Function 2
SELECT User_ID, Username,
       fn_user_project_count(User_ID) AS Total_Projects
FROM `User`;
