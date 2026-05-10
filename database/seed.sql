-- LearnSphere — Seed Data (DML: INSERT statements)
USE learnsphere;

-- INSERT INTO users (password_hash is bcrypt of 'password123')
INSERT INTO users (username, email, password_hash, full_name, bio, role, xp_points) VALUES
('alice_dev', 'alice@example.com', '$2b$10$xJHFqKz1234567890abcde', 'Alice Johnson', 'Full-stack developer passionate about teaching React and Node.js', 'both', 1250),
('bob_data', 'bob@example.com', '$2b$10$xJHFqKz1234567890abcde', 'Bob Smith', 'Data scientist specializing in Python and Machine Learning', 'tutor', 980),
('carol_design', 'carol@example.com', '$2b$10$xJHFqKz1234567890abcde', 'Carol Williams', 'UI/UX designer learning to code', 'student', 450),
('dave_ml', 'dave@example.com', '$2b$10$xJHFqKz1234567890abcde', 'Dave Brown', 'ML engineer who loves explaining complex concepts simply', 'both', 2100),
('emma_web', 'emma@example.com', '$2b$10$xJHFqKz1234567890abcde', 'Emma Davis', 'Frontend developer with 5 years of experience', 'tutor', 1800),
('frank_db', 'frank@example.com', '$2b$10$xJHFqKz1234567890abcde', 'Frank Miller', 'Database administrator and SQL enthusiast', 'both', 1500),
('grace_py', 'grace@example.com', '$2b$10$xJHFqKz1234567890abcde', 'Grace Lee', 'Python developer interested in web scraping and automation', 'student', 320),
('henry_sec', 'henry@example.com', '$2b$10$xJHFqKz1234567890abcde', 'Henry Wilson', 'Cybersecurity analyst teaching ethical hacking', 'tutor', 2500);

-- INSERT INTO skills
INSERT INTO skills (skill_name, category, description) VALUES
('JavaScript', 'Programming', 'Modern JavaScript including ES6+, async/await, and DOM manipulation'),
('Python', 'Programming', 'Python programming for web development, data science, and automation'),
('React', 'Frontend', 'Building user interfaces with React, hooks, and state management'),
('Node.js', 'Backend', 'Server-side JavaScript with Express, APIs, and middleware'),
('MySQL', 'Database', 'Relational database design, SQL queries, and optimization'),
('Machine Learning', 'Data Science', 'Supervised and unsupervised learning algorithms'),
('UI/UX Design', 'Design', 'User interface and experience design principles'),
('CSS/Tailwind', 'Frontend', 'Modern CSS including Flexbox, Grid, and utility frameworks'),
('Docker', 'DevOps', 'Containerization and container orchestration basics'),
('Git', 'Tools', 'Version control with Git and GitHub collaboration workflows'),
('TypeScript', 'Programming', 'Typed JavaScript for scalable application development'),
('Cybersecurity', 'Security', 'Network security, ethical hacking, and penetration testing');

-- INSERT INTO user_skills (junction table)
INSERT INTO user_skills (user_id, skill_id, proficiency, can_teach, wants_to_learn) VALUES
(1, 1, 'expert', TRUE, FALSE),     -- Alice teaches JavaScript
(1, 3, 'advanced', TRUE, FALSE),   -- Alice teaches React
(1, 4, 'advanced', TRUE, FALSE),   -- Alice teaches Node.js
(1, 6, 'beginner', FALSE, TRUE),   -- Alice wants to learn ML
(2, 2, 'expert', TRUE, FALSE),     -- Bob teaches Python
(2, 6, 'expert', TRUE, FALSE),     -- Bob teaches ML
(2, 5, 'intermediate', FALSE, TRUE), -- Bob wants to learn MySQL
(3, 7, 'advanced', TRUE, FALSE),   -- Carol teaches UI/UX
(3, 1, 'beginner', FALSE, TRUE),   -- Carol wants to learn JS
(3, 3, 'beginner', FALSE, TRUE),   -- Carol wants to learn React
(4, 6, 'expert', TRUE, FALSE),     -- Dave teaches ML
(4, 2, 'expert', TRUE, FALSE),     -- Dave teaches Python
(4, 9, 'intermediate', FALSE, TRUE), -- Dave wants to learn Docker
(5, 3, 'expert', TRUE, FALSE),     -- Emma teaches React
(5, 8, 'expert', TRUE, FALSE),     -- Emma teaches CSS
(5, 1, 'advanced', TRUE, FALSE),   -- Emma teaches JavaScript
(6, 5, 'expert', TRUE, FALSE),     -- Frank teaches MySQL
(6, 9, 'advanced', TRUE, FALSE),   -- Frank teaches Docker
(7, 2, 'intermediate', FALSE, TRUE), -- Grace wants to learn Python
(7, 10, 'beginner', FALSE, TRUE),  -- Grace wants to learn Git
(8, 12, 'expert', TRUE, FALSE),    -- Henry teaches Cybersecurity
(8, 10, 'advanced', TRUE, FALSE);  -- Henry teaches Git

-- INSERT INTO skill_requests
INSERT INTO skill_requests (requester_id, skill_id, description, status) VALUES
(3, 1, 'Looking for someone to teach me JavaScript basics, preferably on weekends', 'open'),
(7, 2, 'Need help with Python data structures and OOP concepts', 'matched'),
(1, 6, 'Want to understand neural networks and deep learning fundamentals', 'open'),
(4, 9, 'Looking for Docker and Kubernetes basics for ML deployment', 'open');

-- INSERT INTO sessions
INSERT INTO sessions (tutor_id, learner_id, skill_id, title, description, session_date, duration_min, status, price) VALUES
(1, 3, 1, 'JavaScript Fundamentals', 'Covering variables, functions, and DOM basics', '2026-05-10 10:00:00', 60, 'confirmed', 0.00),
(2, 7, 2, 'Python OOP Deep Dive', 'Classes, inheritance, and polymorphism', '2026-05-11 14:00:00', 90, 'confirmed', 0.00),
(5, 3, 3, 'React Hooks Workshop', 'useState, useEffect, and custom hooks', '2026-05-12 16:00:00', 120, 'pending', 0.00),
(6, 2, 5, 'MySQL Query Optimization', 'Indexing strategies and query planning', '2026-05-08 09:00:00', 60, 'completed', 0.00),
(4, 1, 6, 'Intro to Neural Networks', 'Perceptrons, activation functions, and backprop', '2026-05-07 11:00:00', 90, 'completed', 0.00),
(8, 4, 12, 'Network Security Basics', 'Firewalls, VPNs, and common vulnerabilities', '2026-05-06 15:00:00', 60, 'completed', 0.00),
(1, 7, 1, 'Async JavaScript', 'Promises, async/await, and fetch API', '2026-05-15 10:00:00', 60, 'pending', 0.00),
(5, 7, 8, 'CSS Grid & Flexbox', 'Modern layout techniques', '2026-05-09 13:00:00', 90, 'in_progress', 0.00);

-- INSERT INTO session_feedback
INSERT INTO session_feedback (session_id, reviewer_id, reviewee_id, rating, comment) VALUES
(4, 2, 6, 5, 'Frank is an amazing MySQL tutor! Explained indexing so clearly.'),
(4, 6, 2, 4, 'Bob asked great questions, very engaged learner.'),
(5, 1, 4, 5, 'Dave made neural networks approachable. Best session ever!'),
(5, 4, 1, 5, 'Alice is a quick learner and asks insightful questions.'),
(6, 4, 8, 4, 'Henry knows his stuff. Very thorough on security concepts.'),
(6, 8, 4, 5, 'Dave is curious and motivated. Great to teach!');

-- INSERT INTO study_groups
INSERT INTO study_groups (creator_id, skill_id, group_name, description, max_members, meeting_time, status) VALUES
(1, 1, 'JavaScript Mastery', 'Weekly group to practice JS problems and build projects together', 8, '2026-05-14 18:00:00', 'active'),
(2, 6, 'ML Paper Reading Club', 'Bi-weekly meetup to discuss latest ML research papers', 12, '2026-05-16 20:00:00', 'active'),
(6, 5, 'SQL Challenge Squad', 'Daily SQL challenges and database design discussions', 15, '2026-05-13 17:00:00', 'active'),
(5, 3, 'React Project Builders', 'Build real-world React projects as a group', 6, '2026-05-15 19:00:00', 'active');

-- INSERT INTO group_members
INSERT INTO group_members (group_id, user_id, role) VALUES
(1, 1, 'admin'), (1, 3, 'member'), (1, 7, 'member'), (1, 5, 'moderator'),
(2, 2, 'admin'), (2, 4, 'moderator'), (2, 1, 'member'),
(3, 6, 'admin'), (3, 2, 'member'), (3, 7, 'member'), (3, 4, 'member'),
(4, 5, 'admin'), (4, 3, 'member'), (4, 1, 'member');

-- INSERT INTO resources
INSERT INTO resources (uploader_id, skill_id, title, description, resource_type, resource_url, download_count) VALUES
(1, 1, 'JavaScript ES6+ Cheat Sheet', 'Quick reference for modern JS features', 'pdf', 'https://example.com/js-cheatsheet.pdf', 145),
(2, 2, 'Python Data Science Handbook', 'Comprehensive guide to NumPy, Pandas, Matplotlib', 'link', 'https://jakevdp.github.io/PythonDataScienceHandbook/', 230),
(5, 3, 'React Hooks Explained', 'Video tutorial covering all React hooks with examples', 'video', 'https://example.com/react-hooks-video', 89),
(6, 5, 'MySQL Performance Tuning Guide', 'Detailed notes on optimizing MySQL queries', 'notes', 'https://example.com/mysql-tuning.md', 167),
(4, 6, 'Neural Networks from Scratch', 'Step-by-step code to build a neural network in Python', 'code', 'https://github.com/example/nn-scratch', 312),
(8, 12, 'OWASP Top 10 Summary', 'Overview of the most critical web security risks', 'article', 'https://example.com/owasp-summary', 198);

-- INSERT INTO resource_votes
INSERT INTO resource_votes (resource_id, user_id, vote_type) VALUES
(1, 3, 'upvote'), (1, 7, 'upvote'), (1, 5, 'upvote'),
(2, 1, 'upvote'), (2, 4, 'upvote'), (2, 7, 'upvote'), (2, 3, 'upvote'),
(3, 1, 'upvote'), (3, 3, 'upvote'),
(4, 2, 'upvote'), (4, 1, 'upvote'), (4, 7, 'upvote'),
(5, 1, 'upvote'), (5, 2, 'upvote'), (5, 7, 'upvote'), (5, 3, 'upvote'), (5, 8, 'upvote'),
(6, 4, 'upvote'), (6, 1, 'upvote');

-- INSERT INTO forum_posts (top-level posts and replies)
INSERT INTO forum_posts (author_id, skill_id, parent_id, title, content, is_answered, view_count) VALUES
(3, 1, NULL, 'How do closures work in JavaScript?', 'I keep hearing about closures but I dont fully understand them. Can someone explain with a simple example?', TRUE, 87),
(7, 2, NULL, 'Best resources for learning Python?', 'Im a complete beginner. What books or courses would you recommend to start with Python?', TRUE, 124),
(1, 6, NULL, 'Difference between supervised and unsupervised learning?', 'Can someone explain when to use each type of ML approach?', FALSE, 56),
(2, 5, NULL, 'When to use indexes in MySQL?', 'I know indexes speed up queries but when are they actually needed?', TRUE, 203);

-- Replies (parent_id references top-level posts)
INSERT INTO forum_posts (author_id, skill_id, parent_id, title, content, view_count) VALUES
(1, 1, 1, NULL, 'A closure is when an inner function remembers variables from its outer function even after the outer function has finished. Example: function outer() { let count = 0; return function() { return ++count; }; }', 0),
(5, 1, 1, NULL, 'Think of closures as a backpack. The inner function carries a backpack with all the variables from its parent scope.', 0),
(2, 2, 2, NULL, 'I highly recommend "Automate the Boring Stuff with Python" for beginners. Its free online and very practical!', 0),
(4, 2, 2, NULL, 'For more structured learning, try the Python track on freeCodeCamp. Also, Corey Schafers YouTube series is excellent.', 0),
(6, 5, 4, NULL, 'Use indexes on columns you frequently use in WHERE, JOIN, and ORDER BY clauses. But dont over-index — each index slows down INSERT/UPDATE operations.', 0),
(4, 6, 3, NULL, 'Supervised = you have labeled data (input-output pairs). Unsupervised = you only have inputs and want to find patterns. Use supervised for prediction, unsupervised for clustering/grouping.', 0);

-- INSERT INTO forum_votes
INSERT INTO forum_votes (post_id, user_id, vote_type) VALUES
(1, 1, 'upvote'), (1, 5, 'upvote'), (1, 7, 'upvote'),
(2, 1, 'upvote'), (2, 3, 'upvote'), (2, 4, 'upvote'),
(4, 1, 'upvote'), (4, 3, 'upvote'), (4, 7, 'upvote'), (4, 4, 'upvote'),
(5, 3, 'upvote'), (5, 7, 'upvote'),
(7, 3, 'upvote'), (7, 7, 'upvote'), (7, 1, 'upvote'),
(9, 2, 'upvote'), (9, 1, 'upvote');
