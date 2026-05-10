-- LearnSphere — Showcase Queries
-- Demonstrates: INNER JOIN, LEFT JOIN, RIGHT JOIN, Self-Join,
-- Subqueries, Correlated Subqueries, EXISTS, Aggregates (COUNT, AVG, SUM, MIN, MAX),
-- GROUP BY, HAVING, ORDER BY, LIMIT, DISTINCT, LIKE, CASE/WHEN,
-- Date Functions (NOW, DATEDIFF, DATE_FORMAT), String Functions (CONCAT, UPPER),
-- Aliases, IN, BETWEEN, UNION, nested queries
USE learnsphere;

-- ============================================================
-- Q1: INNER JOIN — Get all completed sessions with tutor & learner names
-- ============================================================
SELECT
    s.session_id,
    s.title AS session_title,
    t.full_name AS tutor_name,
    l.full_name AS learner_name,
    sk.skill_name,
    s.session_date,
    s.duration_min
FROM sessions s
INNER JOIN users t ON s.tutor_id = t.user_id
INNER JOIN users l ON s.learner_id = l.user_id
INNER JOIN skills sk ON s.skill_id = sk.skill_id
WHERE s.status = 'completed';

-- ============================================================
-- Q2: LEFT JOIN — All users and their teaching skills (even if none)
-- ============================================================
SELECT
    u.username,
    u.full_name,
    COALESCE(GROUP_CONCAT(DISTINCT sk.skill_name ORDER BY sk.skill_name SEPARATOR ', '), 'No skills listed') AS teaching_skills
FROM users u
LEFT JOIN user_skills us ON u.user_id = us.user_id AND us.can_teach = TRUE
LEFT JOIN skills sk ON us.skill_id = sk.skill_id
GROUP BY u.user_id, u.username, u.full_name;

-- ============================================================
-- Q3: RIGHT JOIN — All skills and who teaches them (even unclaimed skills)
-- ============================================================
SELECT
    sk.skill_name,
    sk.category,
    COALESCE(u.full_name, 'No tutor yet') AS tutor_name,
    us.proficiency
FROM user_skills us
RIGHT JOIN skills sk ON us.skill_id = sk.skill_id AND us.can_teach = TRUE
LEFT JOIN users u ON us.user_id = u.user_id;

-- ============================================================
-- Q4: Self-Join — Forum replies linked to their parent posts
-- ============================================================
SELECT
    parent.title AS question,
    reply.content AS answer,
    ua.username AS answerer,
    reply.created_at AS answered_on
FROM forum_posts reply
INNER JOIN forum_posts parent ON reply.parent_id = parent.post_id
INNER JOIN users ua ON reply.author_id = ua.user_id
ORDER BY parent.post_id, reply.created_at;

-- ============================================================
-- Q5: Aggregate Functions — User statistics summary
-- ============================================================
SELECT
    COUNT(*) AS total_users,
    SUM(xp_points) AS total_xp_in_system,
    ROUND(AVG(xp_points), 2) AS avg_xp_per_user,
    MAX(xp_points) AS highest_xp,
    MIN(xp_points) AS lowest_xp
FROM users;

-- ============================================================
-- Q6: GROUP BY + HAVING — Skills with more than 1 tutor
-- ============================================================
SELECT
    sk.skill_name,
    sk.category,
    COUNT(us.user_id) AS tutor_count
FROM skills sk
INNER JOIN user_skills us ON sk.skill_id = us.skill_id AND us.can_teach = TRUE
GROUP BY sk.skill_id, sk.skill_name, sk.category
HAVING tutor_count > 1
ORDER BY tutor_count DESC;

-- ============================================================
-- Q7: Subquery — Users with above-average XP
-- ============================================================
SELECT username, full_name, xp_points
FROM users
WHERE xp_points > (SELECT AVG(xp_points) FROM users)
ORDER BY xp_points DESC;

-- ============================================================
-- Q8: Correlated Subquery — Each user with their latest session
-- ============================================================
SELECT
    u.username,
    s.title AS latest_session,
    s.session_date,
    s.status
FROM users u
INNER JOIN sessions s ON (u.user_id = s.tutor_id OR u.user_id = s.learner_id)
WHERE s.session_date = (
    SELECT MAX(s2.session_date)
    FROM sessions s2
    WHERE s2.tutor_id = u.user_id OR s2.learner_id = u.user_id
);

-- ============================================================
-- Q9: EXISTS — Users who have given at least one review
-- ============================================================
SELECT u.username, u.full_name
FROM users u
WHERE EXISTS (
    SELECT 1 FROM session_feedback sf WHERE sf.reviewer_id = u.user_id
);

-- ============================================================
-- Q10: DISTINCT — List all unique categories with available tutors
-- ============================================================
SELECT DISTINCT sk.category
FROM skills sk
INNER JOIN user_skills us ON sk.skill_id = us.skill_id AND us.can_teach = TRUE
ORDER BY sk.category;

-- ============================================================
-- Q11: LIKE + Wildcards — Search for users by name pattern
-- ============================================================
SELECT username, full_name, email
FROM users
WHERE full_name LIKE '%a%' OR username LIKE 'a%';

-- ============================================================
-- Q12: CASE/WHEN — Categorize users by XP level
-- ============================================================
SELECT
    username,
    xp_points,
    CASE
        WHEN xp_points >= 2000 THEN 'Platinum'
        WHEN xp_points >= 1000 THEN 'Gold'
        WHEN xp_points >= 500 THEN 'Silver'
        ELSE 'Bronze'
    END AS xp_tier
FROM users
ORDER BY xp_points DESC;

-- ============================================================
-- Q13: Date Functions — Sessions in the next 7 days
-- ============================================================
SELECT
    s.title,
    DATE_FORMAT(s.session_date, '%W, %M %d %Y at %h:%i %p') AS formatted_date,
    DATEDIFF(s.session_date, NOW()) AS days_until,
    t.full_name AS tutor
FROM sessions s
INNER JOIN users t ON s.tutor_id = t.user_id
WHERE s.session_date BETWEEN NOW() AND DATE_ADD(NOW(), INTERVAL 7 DAY)
ORDER BY s.session_date;

-- ============================================================
-- Q14: String Functions — Formatted user directory
-- ============================================================
SELECT
    UPPER(username) AS username_upper,
    CONCAT(full_name, ' (', role, ')') AS display_name,
    CONCAT(SUBSTRING(email, 1, 3), '***@', SUBSTRING_INDEX(email, '@', -1)) AS masked_email
FROM users;

-- ============================================================
-- Q15: IN + ORDER BY + LIMIT — Top 5 most popular resources
-- ============================================================
SELECT
    r.title,
    r.resource_type,
    r.download_count,
    COUNT(rv.user_id) AS total_votes
FROM resources r
LEFT JOIN resource_votes rv ON r.resource_id = rv.resource_id AND rv.vote_type = 'upvote'
WHERE r.resource_type IN ('pdf', 'video', 'code', 'notes')
GROUP BY r.resource_id, r.title, r.resource_type, r.download_count
ORDER BY total_votes DESC, r.download_count DESC
LIMIT 5;

-- ============================================================
-- Q16: BETWEEN — Sessions scheduled within a date range
-- ============================================================
SELECT title, session_date, status
FROM sessions
WHERE session_date BETWEEN '2026-05-06' AND '2026-05-12'
ORDER BY session_date;

-- ============================================================
-- Q17: UNION — Combined feed of tutors and learners for a skill
-- ============================================================
(SELECT u.full_name, 'Tutor' AS role_type, us.proficiency
 FROM users u
 INNER JOIN user_skills us ON u.user_id = us.user_id
 WHERE us.skill_id = 1 AND us.can_teach = TRUE)
UNION
(SELECT u.full_name, 'Learner' AS role_type, us.proficiency
 FROM users u
 INNER JOIN user_skills us ON u.user_id = us.user_id
 WHERE us.skill_id = 1 AND us.wants_to_learn = TRUE)
ORDER BY role_type, full_name;

-- ============================================================
-- Q18: Nested Subquery — Groups where a specific user is NOT a member
-- ============================================================
SELECT sg.group_name, sg.description, s.skill_name
FROM study_groups sg
INNER JOIN skills s ON sg.skill_id = s.skill_id
WHERE sg.group_id NOT IN (
    SELECT gm.group_id FROM group_members gm WHERE gm.user_id = 8
)
AND sg.status = 'active';

-- ============================================================
-- Q19: Multi-table Aggregate — Skill popularity report
-- ============================================================
SELECT
    sk.skill_name,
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

-- ============================================================
-- Q20: Calling Stored Procedure
-- ============================================================
-- CALL sp_book_session(1, 3, 2, 'Python Basics', 'Intro session', '2026-05-20 10:00:00', 60, @sid, @msg);
-- SELECT @sid AS session_id, @msg AS status;

-- CALL sp_complete_session(1, @msg);
-- SELECT @msg;

-- ============================================================
-- Q21: Using Functions in queries
-- ============================================================
SELECT
    u.username,
    fn_user_avg_rating(u.user_id) AS avg_rating,
    fn_teaching_hours(u.user_id) AS teaching_hours
FROM users u
WHERE fn_teaching_hours(u.user_id) > 0;
