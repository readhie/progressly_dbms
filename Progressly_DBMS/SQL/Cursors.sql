-- PROGRESSLY DBMS PHASE 4 - CURSORS
USE ProgresslyDB;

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

-- Execute Cursor Program 1
CALL cursor_user_project_summary();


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

-- Execute Cursor Program 2
CALL cursor_reconcile_goal_progress();
