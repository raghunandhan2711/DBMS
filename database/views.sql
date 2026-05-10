-- LearnSphere — Views
-- Concepts: CREATE VIEW, Joins, Aggregates, Subqueries, CASE/WHEN, COALESCE
USE learnsphere;

-- VIEW 1: Tutor Leaderboard (aggregates + joins + subquery)
CREATE OR REPLACE VIEW vw_tutor_leaderboard AS
SELECT
    u.user_id,
    u.username,
    u.full_name,
    u.avatar_url,
    u.xp_points,
    COUNT(DISTINCT sf.feedback_id) AS total_reviews,
    COALESCE(ROUND(AVG(sf.rating), 2), 0) AS avg_rating,
    COUNT(DISTINCT s.session_id) AS sessions_taught,
    CASE
        WHEN AVG(sf.rating) >= 4.5 THEN 'Elite Tutor'
        WHEN AVG(sf.rating) >= 3.5 THEN 'Top Tutor'
        WHEN AVG(sf.rating) >= 2.5 THEN 'Rising Tutor'
        ELSE 'New Tutor'
    END AS tutor_rank
FROM users u
LEFT JOIN sessions s ON u.user_id = s.tutor_id AND s.status = 'completed'
LEFT JOIN session_feedback sf ON u.user_id = sf.reviewee_id
GROUP BY u.user_id, u.username, u.full_name, u.avatar_url, u.xp_points
HAVING sessions_taught > 0
ORDER BY avg_rating DESC, sessions_taught DESC;

-- VIEW 2: User Dashboard Stats
CREATE OR REPLACE VIEW vw_user_dashboard AS
SELECT
    u.user_id,
    u.username,
    u.full_name,
    u.xp_points,
    u.role,
    (SELECT COUNT(*) FROM sessions WHERE tutor_id = u.user_id AND status = 'completed') AS sessions_taught,
    (SELECT COUNT(*) FROM sessions WHERE learner_id = u.user_id AND status = 'completed') AS sessions_learned,
    (SELECT COUNT(*) FROM user_skills WHERE user_id = u.user_id AND can_teach = TRUE) AS skills_teaching,
    (SELECT COUNT(*) FROM user_skills WHERE user_id = u.user_id AND wants_to_learn = TRUE) AS skills_learning,
    (SELECT COUNT(*) FROM group_members WHERE user_id = u.user_id) AS groups_joined,
    (SELECT COUNT(*) FROM resources WHERE uploader_id = u.user_id) AS resources_shared,
    (SELECT COUNT(*) FROM forum_posts WHERE author_id = u.user_id) AS forum_posts,
    COALESCE((SELECT ROUND(AVG(rating), 2) FROM session_feedback WHERE reviewee_id = u.user_id), 0) AS avg_rating
FROM users u;

-- VIEW 3: Skill Marketplace Overview
CREATE OR REPLACE VIEW vw_skill_marketplace AS
SELECT
    s.skill_id,
    s.skill_name,
    s.category,
    s.description,
    COUNT(DISTINCT CASE WHEN us.can_teach = TRUE THEN us.user_id END) AS tutor_count,
    COUNT(DISTINCT CASE WHEN us.wants_to_learn = TRUE THEN us.user_id END) AS learner_count,
    COUNT(DISTINCT sess.session_id) AS total_sessions,
    COUNT(DISTINCT r.resource_id) AS resource_count
FROM skills s
LEFT JOIN user_skills us ON s.skill_id = us.skill_id
LEFT JOIN sessions sess ON s.skill_id = sess.skill_id
LEFT JOIN resources r ON s.skill_id = r.skill_id
GROUP BY s.skill_id, s.skill_name, s.category, s.description
ORDER BY tutor_count DESC;

-- VIEW 4: Active Forum Posts with vote counts
CREATE OR REPLACE VIEW vw_forum_overview AS
SELECT
    fp.post_id,
    fp.title,
    fp.content,
    fp.is_answered,
    fp.view_count,
    fp.created_at,
    u.username AS author_name,
    u.avatar_url AS author_avatar,
    s.skill_name,
    COALESCE(SUM(CASE WHEN fv.vote_type = 'upvote' THEN 1 ELSE 0 END), 0) AS upvotes,
    COALESCE(SUM(CASE WHEN fv.vote_type = 'downvote' THEN 1 ELSE 0 END), 0) AS downvotes,
    (SELECT COUNT(*) FROM forum_posts fp2 WHERE fp2.parent_id = fp.post_id) AS reply_count
FROM forum_posts fp
INNER JOIN users u ON fp.author_id = u.user_id
LEFT JOIN skills s ON fp.skill_id = s.skill_id
LEFT JOIN forum_votes fv ON fp.post_id = fv.post_id
WHERE fp.parent_id IS NULL
GROUP BY fp.post_id, fp.title, fp.content, fp.is_answered, fp.view_count, fp.created_at, u.username, u.avatar_url, s.skill_name
ORDER BY fp.created_at DESC;

-- VIEW 5: Resource Library with vote scores
CREATE OR REPLACE VIEW vw_resource_library AS
SELECT
    r.resource_id,
    r.title,
    r.description,
    r.resource_type,
    r.resource_url,
    r.download_count,
    r.created_at,
    u.username AS uploader_name,
    u.avatar_url AS uploader_avatar,
    s.skill_name,
    s.category,
    COALESCE(SUM(CASE WHEN rv.vote_type = 'upvote' THEN 1 WHEN rv.vote_type = 'downvote' THEN -1 ELSE 0 END), 0) AS vote_score
FROM resources r
INNER JOIN users u ON r.uploader_id = u.user_id
LEFT JOIN skills s ON r.skill_id = s.skill_id
LEFT JOIN resource_votes rv ON r.resource_id = rv.resource_id
GROUP BY r.resource_id, r.title, r.description, r.resource_type, r.resource_url, r.download_count, r.created_at, u.username, u.avatar_url, s.skill_name, s.category
ORDER BY vote_score DESC;

-- VIEW 6: Upcoming Sessions
CREATE OR REPLACE VIEW vw_upcoming_sessions AS
SELECT
    s.session_id,
    s.title,
    s.description,
    s.session_date,
    s.duration_min,
    s.status,
    s.meeting_link,
    t.username AS tutor_name,
    t.avatar_url AS tutor_avatar,
    l.username AS learner_name,
    l.avatar_url AS learner_avatar,
    sk.skill_name
FROM sessions s
INNER JOIN users t ON s.tutor_id = t.user_id
INNER JOIN users l ON s.learner_id = l.user_id
INNER JOIN skills sk ON s.skill_id = sk.skill_id
WHERE s.session_date >= NOW() AND s.status IN ('pending', 'confirmed')
ORDER BY s.session_date ASC;

-- VIEW 7: Study Group Details
CREATE OR REPLACE VIEW vw_study_groups AS
SELECT
    sg.group_id,
    sg.group_name,
    sg.description,
    sg.max_members,
    sg.meeting_time,
    sg.meeting_link,
    sg.status,
    sg.created_at,
    u.username AS creator_name,
    u.avatar_url AS creator_avatar,
    s.skill_name,
    s.category,
    (SELECT COUNT(*) FROM group_members gm WHERE gm.group_id = sg.group_id) AS current_members
FROM study_groups sg
INNER JOIN users u ON sg.creator_id = u.user_id
INNER JOIN skills s ON sg.skill_id = s.skill_id;
