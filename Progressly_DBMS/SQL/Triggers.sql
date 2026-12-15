-- PROGRESSLY DBMS PHASE 4 - TRIGGERS
USE ProgresslyDB;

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

-- Execute Trigger 1
INSERT INTO GoalProgress (Goal_ID, Progress_Value, Progress_Note)
VALUES (1, 15.00, 'Completed another learning milestone');

SELECT Goal_ID, Current_Value, Target_Value, Goal_Status
FROM LearningGoal WHERE Goal_ID = 1;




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

-- Execute Trigger 2
-- Valid update example (changes the title only):
UPDATE Project SET Project_Title = 'Updated Progress Tracker' WHERE Project_ID = 1;

-- Negative test 1: expected custom error for invalid dates
UPDATE Project SET Start_Date = '2026-12-20', End_Date = '2026-12-01' WHERE Project_ID = 1;

-- Negative test 2: first set a project to Completed, then try to revert it
UPDATE Project SET Project_Status = 'Completed' WHERE Project_ID = 1;
UPDATE Project SET Project_Status = 'Planned' WHERE Project_ID = 1;
