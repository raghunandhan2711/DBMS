-- ╔══════════════════════════════════════════════════════════════╗
-- ║           LearnSphere — Terminal Demo Script               ║
-- ║   Run: mysql -u root -proot < database\demo.sql            ║
-- ╚══════════════════════════════════════════════════════════════╝

USE learnsphere;

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- SECTION 1: DDL — SHOW DATABASE STRUCTURE
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- 1a. Show all tables
SELECT '--- 1a. ALL TABLES IN DATABASE ---' AS '';
SHOW TABLES;

-- 1b. Describe a table structure (columns, types, keys)
SELECT '--- 1b. TABLE STRUCTURE: users ---' AS '';
DESCRIBE users;

SELECT '--- 1b. TABLE STRUCTURE: sessions ---' AS '';
DESCRIBE sessions;

-- 1c. Show CREATE TABLE (full DDL with constraints, FKs, checks)
SELECT '--- 1c. FULL DDL: sessions table (FK, ENUM, CHECK, DEFAULT) ---' AS '';
SHOW CREATE TABLE sessions\G

-- 1d. Show all indexes on a table
SELECT '--- 1d. INDEXES on sessions ---' AS '';
SHOW INDEX FROM sessions;

-- 1e. Show all views
SELECT '--- 1e. ALL VIEWS ---' AS '';
SHOW FULL TABLES WHERE Table_type = 'VIEW';

-- 1f. Show stored procedures
SELECT '--- 1f. STORED PROCEDURES ---' AS '';
SELECT ROUTINE_NAME, ROUTINE_TYPE FROM INFORMATION_SCHEMA.ROUTINES
WHERE ROUTINE_SCHEMA = 'learnsphere' ORDER BY ROUTINE_TYPE, ROUTINE_NAME;

-- 1g. Show triggers
SELECT '--- 1g. ALL TRIGGERS ---' AS '';
SELECT TRIGGER_NAME, EVENT_MANIPULATION, EVENT_OBJECT_TABLE, ACTION_TIMING
FROM INFORMATION_SCHEMA.TRIGGERS WHERE TRIGGER_SCHEMA = 'learnsphere';


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- SECTION 2: DML — BASIC CRUD
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- 2a. SELECT — Show all users
SELECT '--- 2a. SELECT: All users ---' AS '';
SELECT user_id, username, full_name, role, xp_points, created_at FROM users;

-- 2b. SELECT — Show all skills
SELECT '--- 2b. SELECT: All skills ---' AS '';
SELECT skill_id, skill_name, category, description FROM skills;

-- 2c. INSERT — Add a new user
SELECT '--- 2c. INSERT: Adding a new user ---' AS '';
INSERT INTO users (username, email, password_hash, full_name, bio, role)
VALUES ('demo_user', 'demo@example.com', '$2b$10$dummyhash', 'Demo User', 'Added during demo', 'student');
SELECT user_id, username, full_name, role, xp_points FROM users WHERE username = 'demo_user';

-- 2d. UPDATE — Modify user XP
SELECT '--- 2d. UPDATE: Giving demo_user 100 XP ---' AS '';
UPDATE users SET xp_points = 100 WHERE username = 'demo_user';
SELECT username, xp_points FROM users WHERE username = 'demo_user';

-- 2e. DELETE — Remove the demo user
SELECT '--- 2e. DELETE: Removing demo_user ---' AS '';
DELETE FROM users WHERE username = 'demo_user';
SELECT COUNT(*) AS users_after_delete FROM users WHERE username = 'demo_user';


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- SECTION 3: JOINS
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- 3a. INNER JOIN — Sessions with tutor & learner names
SELECT '--- 3a. INNER JOIN: Sessions with tutor & learner ---' AS '';
SELECT s.title, t.full_name AS tutor, l.full_name AS learner,
       sk.skill_name, s.status, s.duration_min
FROM sessions s
INNER JOIN users t ON s.tutor_id = t.user_id
INNER JOIN users l ON s.learner_id = l.user_id
INNER JOIN skills sk ON s.skill_id = sk.skill_id;

-- 3b. LEFT JOIN — All users with their skills (even if none)
SELECT '--- 3b. LEFT JOIN: Users and their teaching skills ---' AS '';
SELECT u.username, u.full_name,
       COALESCE(GROUP_CONCAT(DISTINCT sk.skill_name ORDER BY sk.skill_name SEPARATOR ', '), 'No skills') AS teaching_skills
FROM users u
LEFT JOIN user_skills us ON u.user_id = us.user_id AND us.can_teach = TRUE
LEFT JOIN skills sk ON us.skill_id = sk.skill_id
GROUP BY u.user_id, u.username, u.full_name;

-- 3c. RIGHT JOIN — All skills, even those without tutors
SELECT '--- 3c. RIGHT JOIN: All skills and their tutors ---' AS '';
SELECT sk.skill_name, sk.category,
       COALESCE(u.full_name, '** No tutor **') AS tutor_name
FROM user_skills us
RIGHT JOIN skills sk ON us.skill_id = sk.skill_id AND us.can_teach = TRUE
LEFT JOIN users u ON us.user_id = u.user_id;

-- 3d. Self-Join — Forum replies linked to parent questions
SELECT '--- 3d. SELF-JOIN: Forum replies with parent questions ---' AS '';
SELECT parent.title AS question,
       reply.content AS answer,
       ua.full_name AS answered_by
FROM forum_posts reply
INNER JOIN forum_posts parent ON reply.parent_id = parent.post_id
INNER JOIN users ua ON reply.author_id = ua.user_id;


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- SECTION 4: AGGREGATE FUNCTIONS + GROUP BY + HAVING
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- 4a. COUNT, SUM, AVG, MIN, MAX
SELECT '--- 4a. AGGREGATES: System-wide statistics ---' AS '';
SELECT COUNT(*) AS total_users,
       SUM(xp_points) AS total_xp,
       ROUND(AVG(xp_points), 2) AS avg_xp,
       MAX(xp_points) AS highest_xp,
       MIN(xp_points) AS lowest_xp
FROM users;

-- 4b. GROUP BY — Sessions per skill
SELECT '--- 4b. GROUP BY: Sessions per skill ---' AS '';
SELECT sk.skill_name, COUNT(*) AS session_count, AVG(s.duration_min) AS avg_duration
FROM sessions s
INNER JOIN skills sk ON s.skill_id = sk.skill_id
GROUP BY sk.skill_id, sk.skill_name
ORDER BY session_count DESC;

-- 4c. HAVING — Skills with more than 1 tutor
SELECT '--- 4c. HAVING: Skills with 2+ tutors ---' AS '';
SELECT sk.skill_name, COUNT(us.user_id) AS tutor_count
FROM skills sk
INNER JOIN user_skills us ON sk.skill_id = us.skill_id AND us.can_teach = TRUE
GROUP BY sk.skill_id, sk.skill_name
HAVING tutor_count > 1
ORDER BY tutor_count DESC;


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- SECTION 5: SUBQUERIES
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- 5a. Simple subquery — Users with above-average XP
SELECT '--- 5a. SUBQUERY: Users above average XP ---' AS '';
SELECT username, full_name, xp_points
FROM users
WHERE xp_points > (SELECT AVG(xp_points) FROM users)
ORDER BY xp_points DESC;

-- 5b. Correlated subquery — Each user's latest session
SELECT '--- 5b. CORRELATED SUBQUERY: Latest session per user ---' AS '';
SELECT u.username, s.title AS latest_session, s.session_date
FROM users u
INNER JOIN sessions s ON (u.user_id = s.tutor_id OR u.user_id = s.learner_id)
WHERE s.session_date = (
    SELECT MAX(s2.session_date) FROM sessions s2
    WHERE s2.tutor_id = u.user_id OR s2.learner_id = u.user_id
);

-- 5c. EXISTS — Users who have written reviews
SELECT '--- 5c. EXISTS: Users who have given reviews ---' AS '';
SELECT u.username, u.full_name FROM users u
WHERE EXISTS (SELECT 1 FROM session_feedback sf WHERE sf.reviewer_id = u.user_id);

-- 5d. NOT IN — Groups a user hasn't joined
SELECT '--- 5d. NOT IN: Groups user #8 hasnt joined ---' AS '';
SELECT sg.group_name, s.skill_name
FROM study_groups sg
INNER JOIN skills s ON sg.skill_id = s.skill_id
WHERE sg.group_id NOT IN (
    SELECT gm.group_id FROM group_members gm WHERE gm.user_id = 8
) AND sg.status = 'active';


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- SECTION 6: CLAUSES & OPERATORS
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- 6a. DISTINCT — Unique skill categories
SELECT '--- 6a. DISTINCT: Unique categories ---' AS '';
SELECT DISTINCT category FROM skills ORDER BY category;

-- 6b. LIKE — Search users by pattern
SELECT '--- 6b. LIKE: Users with "a" in their name ---' AS '';
SELECT username, full_name FROM users
WHERE full_name LIKE '%a%' OR username LIKE 'a%';

-- 6c. BETWEEN — Sessions in a date range
SELECT '--- 6c. BETWEEN: Sessions May 8-12 ---' AS '';
SELECT title, session_date, status FROM sessions
WHERE session_date BETWEEN '2026-05-08' AND '2026-05-16'
ORDER BY session_date;

-- 6d. IN — Filter by multiple statuses
SELECT '--- 6d. IN: Pending or confirmed sessions ---' AS '';
SELECT title, status FROM sessions
WHERE status IN ('pending', 'confirmed');

-- 6e. CASE/WHEN — XP tier classification
SELECT '--- 6e. CASE/WHEN: XP tier classification ---' AS '';
SELECT username, xp_points,
    CASE
        WHEN xp_points >= 2000 THEN 'Platinum'
        WHEN xp_points >= 1000 THEN 'Gold'
        WHEN xp_points >= 500  THEN 'Silver'
        ELSE 'Bronze'
    END AS xp_tier
FROM users ORDER BY xp_points DESC;

-- 6f. ORDER BY + LIMIT — Top 3 XP users
SELECT '--- 6f. ORDER BY + LIMIT: Top 3 users by XP ---' AS '';
SELECT username, full_name, xp_points FROM users ORDER BY xp_points DESC LIMIT 3;

-- 6g. UNION — Tutors and learners for JavaScript
SELECT '--- 6g. UNION: JavaScript tutors and learners ---' AS '';
(SELECT u.full_name, 'Tutor' AS role_type, us.proficiency
 FROM users u INNER JOIN user_skills us ON u.user_id = us.user_id
 WHERE us.skill_id = 1 AND us.can_teach = TRUE)
UNION
(SELECT u.full_name, 'Learner' AS role_type, us.proficiency
 FROM users u INNER JOIN user_skills us ON u.user_id = us.user_id
 WHERE us.skill_id = 1 AND us.wants_to_learn = TRUE)
ORDER BY role_type, full_name;


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- SECTION 7: BUILT-IN FUNCTIONS
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- 7a. Date functions
SELECT '--- 7a. DATE FUNCTIONS ---' AS '';
SELECT s.title,
       DATE_FORMAT(s.session_date, '%W, %M %d %Y at %h:%i %p') AS formatted_date,
       DATEDIFF(s.session_date, NOW()) AS days_from_today
FROM sessions s ORDER BY s.session_date LIMIT 5;

-- 7b. String functions
SELECT '--- 7b. STRING FUNCTIONS ---' AS '';
SELECT UPPER(username) AS username_upper,
       CONCAT(full_name, ' (', role, ')') AS display_name,
       CONCAT(SUBSTRING(email, 1, 3), '***@', SUBSTRING_INDEX(email, '@', -1)) AS masked_email
FROM users LIMIT 5;

-- 7c. GROUP_CONCAT — All members of each group
SELECT '--- 7c. GROUP_CONCAT: Group members ---' AS '';
SELECT sg.group_name,
       GROUP_CONCAT(u.full_name ORDER BY u.full_name SEPARATOR ', ') AS members
FROM study_groups sg
INNER JOIN group_members gm ON sg.group_id = gm.group_id
INNER JOIN users u ON gm.user_id = u.user_id
GROUP BY sg.group_id, sg.group_name;

-- 7d. COALESCE and ROUND
SELECT '--- 7d. COALESCE + ROUND ---' AS '';
SELECT u.username,
       COALESCE(ROUND(AVG(sf.rating), 2), 0.00) AS avg_rating,
       COALESCE(COUNT(sf.feedback_id), 0) AS review_count
FROM users u
LEFT JOIN session_feedback sf ON u.user_id = sf.reviewee_id
GROUP BY u.user_id, u.username;


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- SECTION 8: VIEWS
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- 8a. Tutor leaderboard view
SELECT '--- 8a. VIEW: Tutor leaderboard ---' AS '';
SELECT * FROM vw_tutor_leaderboard;

-- 8b. User dashboard view
SELECT '--- 8b. VIEW: Dashboard for user_id=1 (Alice) ---' AS '';
SELECT * FROM vw_user_dashboard WHERE user_id = 1\G

-- 8c. Skill marketplace view
SELECT '--- 8c. VIEW: Skill marketplace ---' AS '';
SELECT skill_name, category, tutor_count, learner_count, total_sessions
FROM vw_skill_marketplace;

-- 8d. Show how a view is defined
SELECT '--- 8d. VIEW DEFINITION ---' AS '';
SHOW CREATE VIEW vw_tutor_leaderboard\G


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- SECTION 9: STORED PROCEDURES & FUNCTIONS
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- 9a. Show procedure code
SELECT '--- 9a. PROCEDURE CODE: sp_book_session ---' AS '';
SHOW CREATE PROCEDURE sp_book_session\G

-- 9b. Call stored procedure — Book a session (with TRANSACTION)
SELECT '--- 9b. CALL sp_book_session (books a session with transaction) ---' AS '';
CALL sp_book_session(2, 3, 2, 'Demo: Python Basics', 'Booked via terminal demo', '2026-06-01 14:00:00', 60, @sid, @msg);
SELECT @sid AS new_session_id, @msg AS result_message;

-- 9c. Call stored procedure — Try booking same slot (conflict check)
SELECT '--- 9c. CALL sp_book_session AGAIN (conflict detection) ---' AS '';
CALL sp_book_session(2, 4, 2, 'Conflicting Session', 'Should fail', '2026-06-01 14:00:00', 60, @sid2, @msg2);
SELECT @sid2 AS session_id, @msg2 AS result_message;

-- 9d. Custom functions
SELECT '--- 9d. CUSTOM FUNCTIONS ---' AS '';
SELECT u.username,
       fn_user_avg_rating(u.user_id) AS avg_rating,
       fn_teaching_hours(u.user_id) AS teaching_hours
FROM users u
ORDER BY avg_rating DESC;


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- SECTION 10: TRIGGERS (show + demonstrate)
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- 10a. Show trigger code
SELECT '--- 10a. TRIGGER CODE: after resource insert ---' AS '';
SHOW CREATE TRIGGER trg_after_resource_insert\G

-- 10b. Check XP before
SELECT '--- 10b. XP BEFORE sharing resource (user 3) ---' AS '';
SELECT username, xp_points FROM users WHERE user_id = 3;

-- 10c. Insert a resource (trigger fires: logs activity + awards 20 XP)
SELECT '--- 10c. INSERT resource (trigger awards +20 XP automatically) ---' AS '';
INSERT INTO resources (uploader_id, skill_id, title, description, resource_type, resource_url)
VALUES (3, 1, 'Demo Resource', 'Added during demo to show trigger', 'link', 'https://demo.example.com');

-- 10d. Check XP after (should be +20)
SELECT '--- 10d. XP AFTER trigger fired ---' AS '';
SELECT username, xp_points FROM users WHERE user_id = 3;

-- 10e. Check activity log (trigger auto-logged the action)
SELECT '--- 10e. ACTIVITY LOG (auto-created by trigger) ---' AS '';
SELECT action, details, created_at FROM activity_log
WHERE user_id = 3 ORDER BY created_at DESC LIMIT 3;


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- SECTION 11: TRANSACTIONS (demonstrated via procedure)
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

SELECT '--- 11. TRANSACTION demo: sp_book_session uses START TRANSACTION, SAVEPOINT, COMMIT/ROLLBACK ---' AS '';
SELECT '    The sp_book_session procedure:' AS '';
SELECT '    1. START TRANSACTION' AS '';
SELECT '    2. SAVEPOINT before_booking' AS '';
SELECT '    3. Checks for scheduling conflicts' AS '';
SELECT '    4. If conflict -> ROLLBACK TO before_booking' AS '';
SELECT '    5. If no conflict -> INSERT + COMMIT' AS '';
SELECT '    (Already demonstrated in Section 9b and 9c above)' AS '';


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- SECTION 12: CONSTRAINTS IN ACTION
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- 12a. UNIQUE constraint (duplicate username)
SELECT '--- 12a. UNIQUE: Try duplicate username ---' AS '';
-- This will error (expected):
INSERT IGNORE INTO users (username, email, password_hash, full_name)
VALUES ('alice_dev', 'different@email.com', 'hash', 'Another Alice');
SELECT '    Result: INSERT IGNORE skipped — username "alice_dev" already exists' AS '';

-- 12b. CHECK constraint (rating out of range)
SELECT '--- 12b. CHECK: Rating must be 1-5 ---' AS '';
-- This would error: INSERT INTO session_feedback VALUES (..., rating=10, ...);
SELECT '    CHECK (rating >= 1 AND rating <= 5) prevents invalid ratings' AS '';

-- 12c. FOREIGN KEY + ON DELETE CASCADE
SELECT '--- 12c. ON DELETE CASCADE demo ---' AS '';
SELECT COUNT(*) AS members_in_group_1_before FROM group_members WHERE group_id = 1;


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- SECTION 13: COMPLEX MULTI-TABLE QUERY
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

SELECT '--- 13. COMPLEX: Full skill popularity report ---' AS '';
SELECT sk.skill_name,
       COUNT(DISTINCT us.user_id) AS total_users,
       COUNT(DISTINCT s.session_id) AS total_sessions,
       COUNT(DISTINCT sg.group_id) AS study_groups,
       COUNT(DISTINCT r.resource_id) AS resources,
       COUNT(DISTINCT fp.post_id) AS forum_posts
FROM skills sk
LEFT JOIN user_skills us ON sk.skill_id = us.skill_id
LEFT JOIN sessions s ON sk.skill_id = s.skill_id
LEFT JOIN study_groups sg ON sk.skill_id = sg.skill_id
LEFT JOIN resources r ON sk.skill_id = r.skill_id
LEFT JOIN forum_posts fp ON sk.skill_id = fp.skill_id AND fp.parent_id IS NULL
GROUP BY sk.skill_id, sk.skill_name
ORDER BY total_users DESC;


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- CLEANUP
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
DELETE FROM resources WHERE title = 'Demo Resource';
DELETE FROM sessions WHERE title = 'Demo: Python Basics';

SELECT '' AS '';
SELECT '✅ Demo complete! All concepts demonstrated successfully.' AS '';
