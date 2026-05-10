-- LearnSphere — Peer-to-Peer Learning System — Database Schema
-- Concepts: CREATE DATABASE, CREATE TABLE, PRIMARY KEY, FOREIGN KEY,
-- AUTO_INCREMENT, NOT NULL, UNIQUE, CHECK, DEFAULT, ENUM, BOOLEAN,
-- TIMESTAMP, TEXT, DECIMAL, ON DELETE CASCADE, ON DELETE SET NULL,
-- CREATE INDEX, Composite PK, Junction Tables (M:M), Self-referencing FK

CREATE DATABASE IF NOT EXISTS learnsphere CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE learnsphere;

-- 1. USERS
CREATE TABLE users (
    user_id INT AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    avatar_url VARCHAR(500) DEFAULT '/images/default-avatar.png',
    bio TEXT DEFAULT NULL,
    role ENUM('student','tutor','both','admin') NOT NULL DEFAULT 'both',
    xp_points INT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id),
    CHECK (xp_points >= 0)
);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);

-- 2. SKILLS
CREATE TABLE skills (
    skill_id INT AUTO_INCREMENT,
    skill_name VARCHAR(100) NOT NULL UNIQUE,
    category VARCHAR(50) NOT NULL,
    description TEXT DEFAULT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (skill_id)
);
CREATE INDEX idx_skills_category ON skills(category);

-- 3. USER_SKILLS (M:M Junction Table)
CREATE TABLE user_skills (
    user_skill_id INT AUTO_INCREMENT,
    user_id INT NOT NULL,
    skill_id INT NOT NULL,
    proficiency ENUM('beginner','intermediate','advanced','expert') NOT NULL DEFAULT 'intermediate',
    can_teach BOOLEAN NOT NULL DEFAULT FALSE,
    wants_to_learn BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_skill_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES skills(skill_id) ON DELETE CASCADE,
    UNIQUE KEY uq_user_skill (user_id, skill_id)
);
CREATE INDEX idx_user_skills_user ON user_skills(user_id);
CREATE INDEX idx_user_skills_skill ON user_skills(skill_id);

-- 4. SKILL_REQUESTS
CREATE TABLE skill_requests (
    request_id INT AUTO_INCREMENT,
    requester_id INT NOT NULL,
    skill_id INT NOT NULL,
    description TEXT NOT NULL,
    status ENUM('open','matched','closed') NOT NULL DEFAULT 'open',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (request_id),
    FOREIGN KEY (requester_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES skills(skill_id) ON DELETE CASCADE
);
CREATE INDEX idx_skill_requests_status ON skill_requests(status);

-- 5. SESSIONS (1-on-1 Learning)
CREATE TABLE sessions (
    session_id INT AUTO_INCREMENT,
    tutor_id INT NOT NULL,
    learner_id INT NOT NULL,
    skill_id INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT DEFAULT NULL,
    session_date DATETIME NOT NULL,
    duration_min INT NOT NULL DEFAULT 60,
    status ENUM('pending','confirmed','in_progress','completed','cancelled') NOT NULL DEFAULT 'pending',
    meeting_link VARCHAR(500) DEFAULT NULL,
    price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (session_id),
    FOREIGN KEY (tutor_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (learner_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES skills(skill_id) ON DELETE CASCADE,
    CHECK (duration_min > 0 AND duration_min <= 480),
    CHECK (price >= 0),
    CHECK (tutor_id <> learner_id)
);
CREATE INDEX idx_sessions_tutor ON sessions(tutor_id);
CREATE INDEX idx_sessions_learner ON sessions(learner_id);
CREATE INDEX idx_sessions_date ON sessions(session_date);
CREATE INDEX idx_sessions_status ON sessions(status);

-- 6. SESSION_FEEDBACK (Reviews)
CREATE TABLE session_feedback (
    feedback_id INT AUTO_INCREMENT,
    session_id INT NOT NULL,
    reviewer_id INT NOT NULL,
    reviewee_id INT NOT NULL,
    rating INT NOT NULL,
    comment TEXT DEFAULT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (feedback_id),
    FOREIGN KEY (session_id) REFERENCES sessions(session_id) ON DELETE CASCADE,
    FOREIGN KEY (reviewer_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (reviewee_id) REFERENCES users(user_id) ON DELETE CASCADE,
    UNIQUE KEY uq_session_reviewer (session_id, reviewer_id),
    CHECK (rating >= 1 AND rating <= 5)
);
CREATE INDEX idx_feedback_reviewee ON session_feedback(reviewee_id);

-- 7. STUDY_GROUPS
CREATE TABLE study_groups (
    group_id INT AUTO_INCREMENT,
    creator_id INT NOT NULL,
    skill_id INT NOT NULL,
    group_name VARCHAR(150) NOT NULL,
    description TEXT DEFAULT NULL,
    max_members INT NOT NULL DEFAULT 10,
    meeting_time DATETIME DEFAULT NULL,
    meeting_link VARCHAR(500) DEFAULT NULL,
    status ENUM('active','archived','full') NOT NULL DEFAULT 'active',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (group_id),
    FOREIGN KEY (creator_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES skills(skill_id) ON DELETE CASCADE,
    CHECK (max_members >= 2 AND max_members <= 50)
);

-- 8. GROUP_MEMBERS (M:M Junction with Composite PK)
CREATE TABLE group_members (
    group_id INT NOT NULL,
    user_id INT NOT NULL,
    role ENUM('member','moderator','admin') NOT NULL DEFAULT 'member',
    joined_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (group_id, user_id),
    FOREIGN KEY (group_id) REFERENCES study_groups(group_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 9. RESOURCES
CREATE TABLE resources (
    resource_id INT AUTO_INCREMENT,
    uploader_id INT NOT NULL,
    skill_id INT DEFAULT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT DEFAULT NULL,
    resource_type ENUM('pdf','video','article','link','notes','code') NOT NULL,
    resource_url VARCHAR(500) NOT NULL,
    download_count INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (resource_id),
    FOREIGN KEY (uploader_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES skills(skill_id) ON DELETE SET NULL
);
CREATE INDEX idx_resources_skill ON resources(skill_id);
CREATE INDEX idx_resources_type ON resources(resource_type);

-- 10. RESOURCE_VOTES (Composite PK)
CREATE TABLE resource_votes (
    resource_id INT NOT NULL,
    user_id INT NOT NULL,
    vote_type ENUM('upvote','downvote') NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (resource_id, user_id),
    FOREIGN KEY (resource_id) REFERENCES resources(resource_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 11. FORUM_POSTS (Self-referencing FK for replies)
CREATE TABLE forum_posts (
    post_id INT AUTO_INCREMENT,
    author_id INT NOT NULL,
    skill_id INT DEFAULT NULL,
    parent_id INT DEFAULT NULL,
    title VARCHAR(300) DEFAULT NULL,
    content TEXT NOT NULL,
    is_answered BOOLEAN NOT NULL DEFAULT FALSE,
    view_count INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (post_id),
    FOREIGN KEY (author_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES skills(skill_id) ON DELETE SET NULL,
    FOREIGN KEY (parent_id) REFERENCES forum_posts(post_id) ON DELETE CASCADE
);
CREATE INDEX idx_forum_author ON forum_posts(author_id);
CREATE INDEX idx_forum_parent ON forum_posts(parent_id);
CREATE INDEX idx_forum_skill ON forum_posts(skill_id);

-- 12. FORUM_VOTES (Composite PK)
CREATE TABLE forum_votes (
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    vote_type ENUM('upvote','downvote') NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (post_id, user_id),
    FOREIGN KEY (post_id) REFERENCES forum_posts(post_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 13. ACTIVITY_LOG (Audit trail — populated by Triggers)
CREATE TABLE activity_log (
    log_id INT AUTO_INCREMENT,
    user_id INT DEFAULT NULL,
    action ENUM('user_registered','session_booked','session_completed','group_created','group_joined','resource_shared','review_posted','forum_post_created','xp_earned') NOT NULL,
    details TEXT DEFAULT NULL,
    entity_type VARCHAR(50) DEFAULT NULL,
    entity_id INT DEFAULT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (log_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
);
CREATE INDEX idx_activity_user ON activity_log(user_id);
CREATE INDEX idx_activity_action ON activity_log(action);
CREATE INDEX idx_activity_created ON activity_log(created_at);
