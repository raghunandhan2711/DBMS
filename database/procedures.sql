-- LearnSphere — Stored Procedures & Functions
-- Concepts: CREATE PROCEDURE, CREATE FUNCTION, IN/OUT/INOUT params,
--           DECLARE, IF/ELSE, TRANSACTIONS (BEGIN, COMMIT, ROLLBACK, SAVEPOINT),
--           CURSOR, LOOP, error handling (DECLARE HANDLER)
USE learnsphere;

DELIMITER //

-- PROCEDURE 1: Book a Session (uses TRANSACTION with SAVEPOINT)
CREATE PROCEDURE sp_book_session(
    IN p_tutor_id INT,
    IN p_learner_id INT,
    IN p_skill_id INT,
    IN p_title VARCHAR(200),
    IN p_description TEXT,
    IN p_session_date DATETIME,
    IN p_duration INT,
    OUT p_session_id INT,
    OUT p_status_msg VARCHAR(255)
)
BEGIN
    DECLARE v_conflict_count INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status_msg = 'Error: Transaction rolled back due to an error';
        SET p_session_id = -1;
    END;

    START TRANSACTION;
    SAVEPOINT before_booking;

    -- Check for scheduling conflicts
    SELECT COUNT(*) INTO v_conflict_count
    FROM sessions
    WHERE (tutor_id = p_tutor_id OR learner_id = p_tutor_id
           OR tutor_id = p_learner_id OR learner_id = p_learner_id)
      AND session_date = p_session_date
      AND status IN ('confirmed', 'pending');

    IF v_conflict_count > 0 THEN
        ROLLBACK TO before_booking;
        SET p_status_msg = 'Error: Schedule conflict detected';
        SET p_session_id = -1;
    ELSEIF p_tutor_id = p_learner_id THEN
        ROLLBACK TO before_booking;
        SET p_status_msg = 'Error: Cannot tutor yourself';
        SET p_session_id = -1;
    ELSE
        INSERT INTO sessions (tutor_id, learner_id, skill_id, title, description, session_date, duration_min, status)
        VALUES (p_tutor_id, p_learner_id, p_skill_id, p_title, p_description, p_session_date, p_duration, 'pending');

        SET p_session_id = LAST_INSERT_ID();
        SET p_status_msg = 'Success: Session booked successfully';
        COMMIT;
    END IF;
END //

-- PROCEDURE 2: Complete a Session and Award XP
CREATE PROCEDURE sp_complete_session(
    IN p_session_id INT,
    OUT p_status_msg VARCHAR(255)
)
BEGIN
    DECLARE v_tutor INT;
    DECLARE v_learner INT;
    DECLARE v_status VARCHAR(20);

    SELECT tutor_id, learner_id, status INTO v_tutor, v_learner, v_status
    FROM sessions WHERE session_id = p_session_id;

    IF v_status IS NULL THEN
        SET p_status_msg = 'Error: Session not found';
    ELSEIF v_status = 'completed' THEN
        SET p_status_msg = 'Error: Session already completed';
    ELSE
        START TRANSACTION;

        UPDATE sessions SET status = 'completed' WHERE session_id = p_session_id;
        -- Award XP: 50 to tutor, 30 to learner
        UPDATE users SET xp_points = xp_points + 50 WHERE user_id = v_tutor;
        UPDATE users SET xp_points = xp_points + 30 WHERE user_id = v_learner;

        COMMIT;
        SET p_status_msg = 'Success: Session completed. XP awarded!';
    END IF;
END //

-- PROCEDURE 3: Join a Study Group (with capacity check)
CREATE PROCEDURE sp_join_group(
    IN p_group_id INT,
    IN p_user_id INT,
    OUT p_status_msg VARCHAR(255)
)
BEGIN
    DECLARE v_max INT;
    DECLARE v_current INT;
    DECLARE v_already INT;
    DECLARE v_grp_status VARCHAR(20);

    SELECT max_members, status INTO v_max, v_grp_status
    FROM study_groups WHERE group_id = p_group_id;

    SELECT COUNT(*) INTO v_current FROM group_members WHERE group_id = p_group_id;
    SELECT COUNT(*) INTO v_already FROM group_members WHERE group_id = p_group_id AND user_id = p_user_id;

    IF v_grp_status IS NULL THEN
        SET p_status_msg = 'Error: Group not found';
    ELSEIF v_already > 0 THEN
        SET p_status_msg = 'Error: Already a member';
    ELSEIF v_current >= v_max THEN
        SET p_status_msg = 'Error: Group is full';
    ELSE
        INSERT INTO group_members (group_id, user_id, role) VALUES (p_group_id, p_user_id, 'member');
        -- Update group status if full
        IF v_current + 1 >= v_max THEN
            UPDATE study_groups SET status = 'full' WHERE group_id = p_group_id;
        END IF;
        SET p_status_msg = 'Success: Joined the group!';
    END IF;
END //

-- PROCEDURE 4: Get User Activity Feed
CREATE PROCEDURE sp_get_activity_feed(
    IN p_user_id INT,
    IN p_limit INT
)
BEGIN
    SELECT
        al.log_id,
        al.action,
        al.details,
        al.entity_type,
        al.entity_id,
        al.created_at,
        u.username
    FROM activity_log al
    LEFT JOIN users u ON al.user_id = u.user_id
    WHERE al.user_id = p_user_id
    ORDER BY al.created_at DESC
    LIMIT p_limit;
END //

-- FUNCTION 1: Calculate User's Average Rating
CREATE FUNCTION fn_user_avg_rating(p_user_id INT)
RETURNS DECIMAL(3,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_avg DECIMAL(3,2);
    SELECT COALESCE(AVG(rating), 0.00) INTO v_avg
    FROM session_feedback WHERE reviewee_id = p_user_id;
    RETURN v_avg;
END //

-- FUNCTION 2: Get User's Total Teaching Hours
CREATE FUNCTION fn_teaching_hours(p_user_id INT)
RETURNS DECIMAL(10,1)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_hours DECIMAL(10,1);
    SELECT COALESCE(SUM(duration_min) / 60.0, 0.0) INTO v_hours
    FROM sessions
    WHERE tutor_id = p_user_id AND status = 'completed';
    RETURN v_hours;
END //

-- FUNCTION 3: Get Resource Vote Score
CREATE FUNCTION fn_resource_score(p_resource_id INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_score INT;
    SELECT COALESCE(
        SUM(CASE WHEN vote_type = 'upvote' THEN 1 WHEN vote_type = 'downvote' THEN -1 ELSE 0 END), 0
    ) INTO v_score
    FROM resource_votes WHERE resource_id = p_resource_id;
    RETURN v_score;
END //

DELIMITER ;
