-- LearnSphere — Triggers
-- Concepts: CREATE TRIGGER, BEFORE/AFTER INSERT/UPDATE,
--           NEW/OLD keywords, automatic audit logging
USE learnsphere;

DELIMITER //

-- TRIGGER 1: Log when a new user registers
CREATE TRIGGER trg_after_user_insert
AFTER INSERT ON users
FOR EACH ROW
BEGIN
    INSERT INTO activity_log (user_id, action, details, entity_type, entity_id)
    VALUES (NEW.user_id, 'user_registered',
            CONCAT('New user registered: ', NEW.username),
            'user', NEW.user_id);
END //

-- TRIGGER 2: Log when a session is booked
CREATE TRIGGER trg_after_session_insert
AFTER INSERT ON sessions
FOR EACH ROW
BEGIN
    INSERT INTO activity_log (user_id, action, details, entity_type, entity_id)
    VALUES (NEW.learner_id, 'session_booked',
            CONCAT('Session booked: ', NEW.title, ' with tutor #', NEW.tutor_id),
            'session', NEW.session_id);
END //

-- TRIGGER 3: Log and award XP when session is completed
CREATE TRIGGER trg_after_session_update
AFTER UPDATE ON sessions
FOR EACH ROW
BEGIN
    IF OLD.status <> 'completed' AND NEW.status = 'completed' THEN
        INSERT INTO activity_log (user_id, action, details, entity_type, entity_id)
        VALUES (NEW.tutor_id, 'session_completed',
                CONCAT('Session completed: ', NEW.title),
                'session', NEW.session_id);
    END IF;
END //

-- TRIGGER 4: Log when a study group is created
CREATE TRIGGER trg_after_group_insert
AFTER INSERT ON study_groups
FOR EACH ROW
BEGIN
    INSERT INTO activity_log (user_id, action, details, entity_type, entity_id)
    VALUES (NEW.creator_id, 'group_created',
            CONCAT('Study group created: ', NEW.group_name),
            'group', NEW.group_id);
END //

-- TRIGGER 5: Log when a user joins a group
CREATE TRIGGER trg_after_group_member_insert
AFTER INSERT ON group_members
FOR EACH ROW
BEGIN
    INSERT INTO activity_log (user_id, action, details, entity_type, entity_id)
    VALUES (NEW.user_id, 'group_joined',
            CONCAT('Joined group #', NEW.group_id),
            'group', NEW.group_id);

    -- Award 10 XP for joining a group
    UPDATE users SET xp_points = xp_points + 10 WHERE user_id = NEW.user_id;
END //

-- TRIGGER 6: Log when a resource is shared
CREATE TRIGGER trg_after_resource_insert
AFTER INSERT ON resources
FOR EACH ROW
BEGIN
    INSERT INTO activity_log (user_id, action, details, entity_type, entity_id)
    VALUES (NEW.uploader_id, 'resource_shared',
            CONCAT('Resource shared: ', NEW.title),
            'resource', NEW.resource_id);

    -- Award 20 XP for sharing a resource
    UPDATE users SET xp_points = xp_points + 20 WHERE user_id = NEW.uploader_id;
END //

-- TRIGGER 7: Log when a review is posted
CREATE TRIGGER trg_after_feedback_insert
AFTER INSERT ON session_feedback
FOR EACH ROW
BEGIN
    INSERT INTO activity_log (user_id, action, details, entity_type, entity_id)
    VALUES (NEW.reviewer_id, 'review_posted',
            CONCAT('Review posted for session #', NEW.session_id, ' - Rating: ', NEW.rating),
            'feedback', NEW.feedback_id);

    -- Award 15 XP for leaving a review
    UPDATE users SET xp_points = xp_points + 15 WHERE user_id = NEW.reviewer_id;
END //

-- TRIGGER 8: Log when a forum post is created
CREATE TRIGGER trg_after_forum_post_insert
AFTER INSERT ON forum_posts
FOR EACH ROW
BEGIN
    INSERT INTO activity_log (user_id, action, details, entity_type, entity_id)
    VALUES (NEW.author_id, 'forum_post_created',
            CONCAT('Forum post: ', COALESCE(NEW.title, 'Reply to post #' )),
            'forum_post', NEW.post_id);

    -- Award 5 XP for forum posts
    UPDATE users SET xp_points = xp_points + 5 WHERE user_id = NEW.author_id;
END //

DELIMITER ;
