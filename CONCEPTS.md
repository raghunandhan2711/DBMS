# LearnSphere — MySQL Database Concepts Guide

A comprehensive breakdown of **every MySQL concept** used in building the LearnSphere peer-to-peer learning system's database.

---

## 1. DDL — Data Definition Language

DDL commands define and modify the **structure** of database objects.

### 1.1 CREATE DATABASE
```sql
CREATE DATABASE IF NOT EXISTS learnsphere
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
```
- **What it does**: Creates a new database to hold all our tables
- **`IF NOT EXISTS`**: Prevents errors if the database already exists
- **`CHARACTER SET utf8mb4`**: Supports emojis and all Unicode characters
- **`COLLATE utf8mb4_unicode_ci`**: Case-insensitive Unicode comparison for sorting

### 1.2 CREATE TABLE
```sql
CREATE TABLE users (
    user_id INT AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    ...
    PRIMARY KEY (user_id)
);
```
- **What it does**: Defines a new table with columns, data types, and constraints
- **Used in**: All 13 tables (`users`, `skills`, `user_skills`, `skill_requests`, `sessions`, `session_feedback`, `study_groups`, `group_members`, `resources`, `resource_votes`, `forum_posts`, `forum_votes`, `activity_log`)

### 1.3 CREATE INDEX
```sql
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_sessions_date ON sessions(session_date);
```
- **What it does**: Creates a lookup structure for faster queries on specific columns
- **When to use**: On columns frequently used in `WHERE`, `JOIN`, and `ORDER BY` clauses
- **Trade-off**: Speeds up `SELECT` but slightly slows `INSERT`/`UPDATE`/`DELETE`
- **Used on**: 15+ indexes across all major tables

### 1.4 CREATE VIEW
```sql
CREATE OR REPLACE VIEW vw_tutor_leaderboard AS
SELECT u.user_id, u.username, ...
FROM users u
LEFT JOIN sessions s ON u.user_id = s.tutor_id
...
```
- **What it does**: Creates a virtual table based on a query — no data is stored
- **Used in**: 7 views (`vw_tutor_leaderboard`, `vw_user_dashboard`, `vw_skill_marketplace`, `vw_forum_overview`, `vw_resource_library`, `vw_upcoming_sessions`, `vw_study_groups`)
- **Benefit**: Simplifies complex queries into simple `SELECT * FROM view_name`

---

## 2. DML — Data Manipulation Language

DML commands **manipulate the data** inside tables.

### 2.1 INSERT
```sql
INSERT INTO users (username, email, password_hash, full_name, bio, role, xp_points)
VALUES ('alice_dev', 'alice@example.com', '$2b$10$...', 'Alice Johnson', '...', 'both', 1250);
```
- **What it does**: Adds new rows to a table
- **Used in**: `seed.sql` for all 13 tables, and in backend routes for creating records
- **Variants used**: Multi-row INSERT (`VALUES (...), (...), (...)`)

### 2.2 SELECT
```sql
SELECT u.username, s.skill_name FROM users u
INNER JOIN user_skills us ON u.user_id = us.user_id
INNER JOIN skills s ON us.skill_id = s.skill_id;
```
- **What it does**: Retrieves data from one or more tables
- **Used extensively**: In all 21 showcase queries, all views, all API routes

### 2.3 UPDATE
```sql
UPDATE sessions SET status = 'completed' WHERE session_id = 1;
UPDATE users SET xp_points = xp_points + 50 WHERE user_id = 1;
```
- **What it does**: Modifies existing data
- **Used in**: Session completion, XP awards (triggers), vote updates, view count increments

### 2.4 DELETE
```sql
DELETE FROM sessions WHERE session_id = 1;
```
- **What it does**: Removes rows from a table
- **Used via**: `ON DELETE CASCADE` — automatic deletion of dependent rows

---

## 3. Constraints

Constraints enforce **rules** on data in tables.

### 3.1 PRIMARY KEY
```sql
PRIMARY KEY (user_id)          -- Single column PK
PRIMARY KEY (group_id, user_id) -- Composite PK
```
- **What it does**: Uniquely identifies each row in a table
- **Rule**: Cannot be NULL, must be unique
- **Single PK**: Used in `users`, `skills`, `sessions`, etc.
- **Composite PK**: Used in `group_members`, `resource_votes`, `forum_votes` (junction tables)

### 3.2 FOREIGN KEY
```sql
FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
FOREIGN KEY (skill_id) REFERENCES skills(skill_id) ON DELETE SET NULL
```
- **What it does**: Ensures referential integrity — a value must exist in the referenced table
- **Used in**: Every table except `users` and `skills` (they are referenced *by* others)

### 3.3 NOT NULL
```sql
username VARCHAR(50) NOT NULL
```
- **What it does**: Prevents NULL values in a column
- **Used on**: Essential fields like `username`, `email`, `full_name`, `content`

### 3.4 UNIQUE
```sql
username VARCHAR(50) NOT NULL UNIQUE
UNIQUE KEY uq_user_skill (user_id, skill_id)
```
- **What it does**: Ensures no duplicate values
- **Single column**: `users.username`, `users.email`, `skills.skill_name`
- **Composite unique**: `user_skills(user_id, skill_id)` — prevents duplicate skill entries

### 3.5 CHECK
```sql
CHECK (rating >= 1 AND rating <= 5)
CHECK (tutor_id <> learner_id)  -- Can't tutor yourself
CHECK (duration_min > 0 AND duration_min <= 480)
CHECK (xp_points >= 0)
```
- **What it does**: Enforces domain rules on column values
- **Used in**: `session_feedback` (rating range), `sessions` (self-tutor prevention), `users` (XP non-negative)

### 3.6 DEFAULT
```sql
role ENUM('student','tutor','both','admin') NOT NULL DEFAULT 'both'
xp_points INT NOT NULL DEFAULT 0
created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
```
- **What it does**: Provides a fallback value when no value is specified during INSERT
- **Used extensively**: Timestamps, status fields, counters, boolean flags

---

## 4. Data Types

### Types used across all tables:

| Data Type | Usage | Example |
|-----------|-------|---------|
| `INT` | IDs, counts, ratings, XP | `user_id INT`, `xp_points INT` |
| `VARCHAR(n)` | Short strings (names, emails) | `username VARCHAR(50)` |
| `TEXT` | Long strings (bios, content) | `bio TEXT`, `content TEXT` |
| `DECIMAL(p,s)` | Precise numbers (prices) | `price DECIMAL(10,2)` |
| `DATETIME` | Specific date+time | `session_date DATETIME` |
| `TIMESTAMP` | Auto-managed date+time | `created_at TIMESTAMP` |
| `ENUM` | Fixed set of values | `role ENUM('student','tutor','both')` |
| `BOOLEAN` | True/false flags | `is_active BOOLEAN`, `can_teach BOOLEAN` |

### 4.1 ENUM
```sql
role ENUM('student','tutor','both','admin')
status ENUM('pending','confirmed','in_progress','completed','cancelled')
proficiency ENUM('beginner','intermediate','advanced','expert')
```
- **What it does**: Restricts a column to a predefined set of values
- **Benefit**: Data validation at the database level
- **Used in**: `users.role`, `sessions.status`, `user_skills.proficiency`, `study_groups.status`, `resources.resource_type`, `activity_log.action`

### 4.2 AUTO_INCREMENT
```sql
user_id INT AUTO_INCREMENT
```
- **What it does**: Automatically generates a unique incrementing integer for each new row
- **Used in**: Every table with a single-column primary key

### 4.3 TIMESTAMP with ON UPDATE
```sql
updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
```
- **What it does**: Automatically sets the current time on INSERT and updates it on every UPDATE
- **Used in**: `users`, `sessions`, `skill_requests`, `study_groups`, `forum_posts`

---

## 5. Relationships

### 5.1 One-to-Many (1:N)
```
users (1) ──── (N) sessions        -- One user has many sessions
users (1) ──── (N) forum_posts     -- One user has many posts
skills (1) ──── (N) sessions       -- One skill has many sessions
```

### 5.2 Many-to-Many (M:N) via Junction Tables
```
users (M) ──── user_skills ──── (N) skills        -- Users ↔ Skills
users (M) ──── group_members ──── (N) study_groups -- Users ↔ Groups
users (M) ──── resource_votes ──── (N) resources   -- Users ↔ Resource votes
users (M) ──── forum_votes ──── (N) forum_posts    -- Users ↔ Post votes
```

### 5.3 Self-Referencing Relationship
```sql
FOREIGN KEY (parent_id) REFERENCES forum_posts(post_id) ON DELETE CASCADE
```
- **What it does**: A forum reply references another forum post (its parent)
- **Used for**: Threaded discussion replies — creating a tree structure within one table

### 5.4 Multiple FKs to Same Table
```sql
-- In sessions table:
FOREIGN KEY (tutor_id) REFERENCES users(user_id)
FOREIGN KEY (learner_id) REFERENCES users(user_id)
```
- **What it does**: Both tutor and learner are users, requiring two foreign keys to the same `users` table

---

## 6. Referential Integrity (ON DELETE)

### 6.1 ON DELETE CASCADE
```sql
FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
```
- **What it does**: When a parent row is deleted, all child rows are automatically deleted
- **Used in**: Most foreign keys (`user_skills`, `sessions`, `group_members`, `forum_posts`, etc.)

### 6.2 ON DELETE SET NULL
```sql
FOREIGN KEY (skill_id) REFERENCES skills(skill_id) ON DELETE SET NULL
```
- **What it does**: When a skill is deleted, the FK column becomes NULL instead of deleting the row
- **Used in**: `resources.skill_id`, `forum_posts.skill_id`, `activity_log.user_id`

---

## 7. Normalization

The database follows **Third Normal Form (3NF)**:

### 7.1 First Normal Form (1NF)
- ✅ All columns contain **atomic** (indivisible) values
- ✅ No repeating groups — e.g., skills aren't stored as a comma-separated list in `users`

### 7.2 Second Normal Form (2NF)
- ✅ All non-key columns depend on the **entire** primary key
- ✅ In `group_members(group_id, user_id)`, the `role` column depends on both keys together

### 7.3 Third Normal Form (3NF)
- ✅ No transitive dependencies — e.g., `skill_name` isn't stored in `sessions`; we store only `skill_id` and JOIN when needed
- ✅ User info isn't duplicated in `session_feedback`; we use `reviewer_id` FK instead

---

## 8. Joins

### 8.1 INNER JOIN
```sql
SELECT s.title, t.full_name AS tutor, l.full_name AS learner
FROM sessions s
INNER JOIN users t ON s.tutor_id = t.user_id
INNER JOIN users l ON s.learner_id = l.user_id;
```
- **Returns**: Only rows that have matching values in **both** tables

### 8.2 LEFT JOIN
```sql
SELECT u.username, GROUP_CONCAT(sk.skill_name) AS skills
FROM users u
LEFT JOIN user_skills us ON u.user_id = us.user_id
LEFT JOIN skills sk ON us.skill_id = sk.skill_id
GROUP BY u.user_id;
```
- **Returns**: **All** rows from the left table, plus matches from the right (NULL if no match)

### 8.3 RIGHT JOIN
```sql
SELECT sk.skill_name, u.full_name AS tutor_name
FROM user_skills us
RIGHT JOIN skills sk ON us.skill_id = sk.skill_id;
```
- **Returns**: **All** rows from the right table, plus matches from the left

### 8.4 Self-Join
```sql
SELECT parent.title AS question, reply.content AS answer
FROM forum_posts reply
INNER JOIN forum_posts parent ON reply.parent_id = parent.post_id;
```
- **Returns**: Joins a table with **itself** — used for forum thread replies

---

## 9. Aggregate Functions

### Functions used:
| Function | Purpose | Example |
|----------|---------|---------|
| `COUNT(*)` | Count rows | `COUNT(DISTINCT sf.feedback_id)` |
| `AVG()` | Average value | `AVG(sf.rating)` |
| `SUM()` | Total sum | `SUM(xp_points)` |
| `MIN()` | Minimum value | `MIN(xp_points)` |
| `MAX()` | Maximum value | `MAX(s.session_date)` |

### 9.1 GROUP BY
```sql
SELECT sk.skill_name, COUNT(us.user_id) AS tutor_count
FROM skills sk
INNER JOIN user_skills us ON sk.skill_id = us.skill_id
GROUP BY sk.skill_id, sk.skill_name;
```
- **What it does**: Groups rows by specified columns for aggregate calculations

### 9.2 HAVING
```sql
... GROUP BY sk.skill_id
HAVING tutor_count > 1;
```
- **What it does**: Filters groups **after** aggregation (like WHERE but for aggregated results)

---

## 10. Subqueries

### 10.1 Simple Subquery
```sql
SELECT * FROM users
WHERE xp_points > (SELECT AVG(xp_points) FROM users);
```
- Users with above-average XP

### 10.2 Correlated Subquery
```sql
SELECT u.username, s.title FROM users u
INNER JOIN sessions s ON u.user_id = s.tutor_id
WHERE s.session_date = (
    SELECT MAX(s2.session_date) FROM sessions s2
    WHERE s2.tutor_id = u.user_id
);
```
- Each user's most recent session — the inner query references the **outer** query

### 10.3 EXISTS
```sql
SELECT u.username FROM users u
WHERE EXISTS (
    SELECT 1 FROM session_feedback sf WHERE sf.reviewer_id = u.user_id
);
```
- Users who have given at least one review

### 10.4 NOT IN (Nested)
```sql
SELECT sg.group_name FROM study_groups sg
WHERE sg.group_id NOT IN (
    SELECT gm.group_id FROM group_members gm WHERE gm.user_id = 8
);
```
- Groups that a specific user hasn't joined yet

---

## 11. Views

```sql
CREATE OR REPLACE VIEW vw_tutor_leaderboard AS
SELECT u.user_id, ROUND(AVG(sf.rating), 2) AS avg_rating, ...
FROM users u LEFT JOIN session_feedback sf ON ...
GROUP BY u.user_id
HAVING sessions_taught > 0
ORDER BY avg_rating DESC;
```

7 views created:
1. **`vw_tutor_leaderboard`** — Ranked tutors with ratings
2. **`vw_user_dashboard`** — Per-user statistics
3. **`vw_skill_marketplace`** — Skill overview with tutor/learner counts
4. **`vw_forum_overview`** — Forum posts with vote/reply counts
5. **`vw_resource_library`** — Resources with vote scores
6. **`vw_upcoming_sessions`** — Future sessions with participant details
7. **`vw_study_groups`** — Groups with member counts

---

## 12. Stored Procedures & Functions

### 12.1 Stored Procedures (with IN/OUT parameters)
```sql
CREATE PROCEDURE sp_book_session(
    IN p_tutor_id INT,
    IN p_learner_id INT,
    OUT p_session_id INT,
    OUT p_status_msg VARCHAR(255)
)
BEGIN ... END;
```
- **`sp_book_session`**: Books a session with conflict checking & transaction
- **`sp_complete_session`**: Marks session complete and awards XP
- **`sp_join_group`**: Joins a group with capacity validation
- **`sp_get_activity_feed`**: Retrieves user activity with LIMIT

### 12.2 Functions (RETURNS value)
```sql
CREATE FUNCTION fn_user_avg_rating(p_user_id INT)
RETURNS DECIMAL(3,2)
DETERMINISTIC READS SQL DATA
BEGIN
    SELECT COALESCE(AVG(rating), 0.00) INTO v_avg FROM session_feedback WHERE reviewee_id = p_user_id;
    RETURN v_avg;
END;
```
- **`fn_user_avg_rating`**: Returns a user's average rating
- **`fn_teaching_hours`**: Returns total hours a user has taught
- **`fn_resource_score`**: Returns net vote score for a resource

---

## 13. Triggers

```sql
CREATE TRIGGER trg_after_session_insert
AFTER INSERT ON sessions
FOR EACH ROW
BEGIN
    INSERT INTO activity_log (...) VALUES (NEW.learner_id, 'session_booked', ...);
END;
```

8 triggers created:
1. **`trg_after_user_insert`** — Logs new user registration
2. **`trg_after_session_insert`** — Logs session booking
3. **`trg_after_session_update`** — Logs session completion
4. **`trg_after_group_insert`** — Logs group creation
5. **`trg_after_group_member_insert`** — Logs joining + awards 10 XP
6. **`trg_after_resource_insert`** — Logs sharing + awards 20 XP
7. **`trg_after_feedback_insert`** — Logs review + awards 15 XP
8. **`trg_after_forum_post_insert`** — Logs post + awards 5 XP

### Key concepts:
- **`AFTER INSERT`** / **`AFTER UPDATE`**: Timing of trigger execution
- **`NEW.column_name`**: Accesses the newly inserted/updated row
- **`OLD.column_name`**: Accesses the row before the update (in UPDATE triggers)
- **`FOR EACH ROW`**: Trigger fires once per affected row

---

## 14. Transactions (TCL)

```sql
START TRANSACTION;
SAVEPOINT before_booking;

-- Check for conflicts...
IF v_conflict_count > 0 THEN
    ROLLBACK TO before_booking;
ELSE
    INSERT INTO sessions (...) VALUES (...);
    COMMIT;
END IF;
```

- **`START TRANSACTION`**: Begins a transaction block
- **`COMMIT`**: Permanently saves all changes in the transaction
- **`ROLLBACK`**: Undoes all changes since START TRANSACTION
- **`SAVEPOINT`**: Creates a named save point to rollback to partially
- **Used in**: `sp_book_session` (ensures atomicity of booking + conflict check)

---

## 15. Clauses & Operators

### 15.1 WHERE, AND, OR
```sql
WHERE s.status = 'completed' AND (s.tutor_id = 1 OR s.learner_id = 1)
```

### 15.2 ORDER BY + LIMIT
```sql
ORDER BY xp_points DESC LIMIT 10
```
- **Used for**: Pagination, top-N queries, leaderboards

### 15.3 DISTINCT
```sql
SELECT DISTINCT sk.category FROM skills sk
```
- **Returns**: Only unique values, removing duplicates

### 15.4 LIKE + Wildcards
```sql
WHERE full_name LIKE '%a%' OR username LIKE 'a%'
```
- **`%`**: Matches any sequence of characters
- **`_`**: Matches exactly one character

### 15.5 IN / NOT IN
```sql
WHERE s.status IN ('pending', 'confirmed')
WHERE sg.group_id NOT IN (SELECT gm.group_id FROM ...)
```

### 15.6 BETWEEN
```sql
WHERE session_date BETWEEN '2026-05-06' AND '2026-05-12'
```

### 15.7 CASE / WHEN
```sql
CASE
    WHEN xp_points >= 2000 THEN 'Platinum'
    WHEN xp_points >= 1000 THEN 'Gold'
    WHEN xp_points >= 500 THEN 'Silver'
    ELSE 'Bronze'
END AS xp_tier
```

### 15.8 UNION
```sql
(SELECT ... 'Tutor' AS role_type FROM ...)
UNION
(SELECT ... 'Learner' AS role_type FROM ...)
```
- **Combines**: Results from two queries into one result set

### 15.9 ON DUPLICATE KEY UPDATE
```sql
INSERT INTO resource_votes (...) VALUES (?, ?, ?)
ON DUPLICATE KEY UPDATE vote_type = ?
```
- **Upsert pattern**: Inserts if new, updates if the primary key already exists

---

## 16. Built-in Functions

### 16.1 Date/Time Functions
| Function | Purpose | Example |
|----------|---------|---------|
| `NOW()` | Current date and time | `WHERE session_date >= NOW()` |
| `CURRENT_TIMESTAMP` | Same as NOW() | `DEFAULT CURRENT_TIMESTAMP` |
| `DATE_FORMAT()` | Format dates | `DATE_FORMAT(d, '%W, %M %d %Y')` |
| `DATEDIFF()` | Days between dates | `DATEDIFF(session_date, NOW())` |
| `DATE_ADD()` | Add interval to date | `DATE_ADD(NOW(), INTERVAL 7 DAY)` |

### 16.2 String Functions
| Function | Purpose | Example |
|----------|---------|---------|
| `CONCAT()` | Join strings | `CONCAT(full_name, ' (', role, ')')` |
| `UPPER()` | Uppercase | `UPPER(username)` |
| `SUBSTRING()` | Extract part of string | `SUBSTRING(email, 1, 3)` |
| `SUBSTRING_INDEX()` | Split by delimiter | `SUBSTRING_INDEX(email, '@', -1)` |
| `GROUP_CONCAT()` | Aggregate strings | `GROUP_CONCAT(skill_name SEPARATOR ', ')` |

### 16.3 Aggregate Helpers
| Function | Purpose |
|----------|---------|
| `COALESCE(val, default)` | Returns first non-NULL value |
| `ROUND(val, decimals)` | Rounds to specified decimal places |
| `LAST_INSERT_ID()` | Returns last AUTO_INCREMENT value |

---

## 17. Aliases

### Table Aliases
```sql
FROM users u
INNER JOIN sessions s ON u.user_id = s.tutor_id
```

### Column Aliases
```sql
SELECT COUNT(*) AS total_users, ROUND(AVG(xp_points), 2) AS avg_xp
```

---

## 18. Connection Pooling (Application Level)

```javascript
const pool = mysql.createPool({
    host: 'localhost',
    user: 'root',
    connectionLimit: 10,
    queueLimit: 0
});
```
- **What it does**: Maintains a pool of reusable database connections
- **Benefit**: Avoids the overhead of creating a new connection for every query
- **`connectionLimit`**: Max number of simultaneous connections

---

## 19. Parameterized Queries (SQL Injection Prevention)

```javascript
const [rows] = await db.query(
    'SELECT * FROM users WHERE username = ? AND is_active = TRUE',
    [username]  // Parameterized — safe from injection
);
```
- **What it does**: Uses placeholders (`?`) instead of string concatenation
- **Prevents**: SQL injection attacks

---

## Summary Table

| # | Concept | Where Used |
|---|---------|-----------|
| 1 | CREATE DATABASE | `schema.sql` |
| 2 | CREATE TABLE | `schema.sql` (13 tables) |
| 3 | CREATE INDEX | `schema.sql` (15+ indexes) |
| 4 | CREATE VIEW | `views.sql` (7 views) |
| 5 | CREATE PROCEDURE | `procedures.sql` (4 procedures) |
| 6 | CREATE FUNCTION | `procedures.sql` (3 functions) |
| 7 | CREATE TRIGGER | `triggers.sql` (8 triggers) |
| 8 | INSERT | `seed.sql`, all POST routes |
| 9 | SELECT | `queries.sql`, all GET routes |
| 10 | UPDATE | Triggers, PUT routes |
| 11 | DELETE | Via ON DELETE CASCADE |
| 12 | PRIMARY KEY | All 13 tables |
| 13 | FOREIGN KEY | 11 tables (25+ FKs) |
| 14 | NOT NULL | All essential columns |
| 15 | UNIQUE | `users`, `skills`, `user_skills` |
| 16 | CHECK | `sessions`, `session_feedback`, `users` |
| 17 | DEFAULT | Timestamps, statuses, counters |
| 18 | AUTO_INCREMENT | All single-column PKs |
| 19 | ENUM | Roles, statuses, types, proficiency |
| 20 | BOOLEAN | Flags (`is_active`, `can_teach`) |
| 21 | DECIMAL | Prices |
| 22 | TIMESTAMP with ON UPDATE | Auto-updated timestamps |
| 23 | ON DELETE CASCADE | Most FKs |
| 24 | ON DELETE SET NULL | Resources, forum posts |
| 25 | Composite PK | Junction tables |
| 26 | Self-referencing FK | `forum_posts.parent_id` |
| 27 | INNER JOIN | Query 1, 4, 6, 8, 9 |
| 28 | LEFT JOIN | Query 2, views |
| 29 | RIGHT JOIN | Query 3 |
| 30 | Self-Join | Query 4 (forum replies) |
| 31 | COUNT, AVG, SUM, MIN, MAX | Query 5, views |
| 32 | GROUP BY + HAVING | Query 6, views |
| 33 | Subquery | Query 7 |
| 34 | Correlated Subquery | Query 8 |
| 35 | EXISTS | Query 9 |
| 36 | DISTINCT | Query 10 |
| 37 | LIKE + Wildcards | Query 11 |
| 38 | CASE/WHEN | Query 12, views |
| 39 | Date Functions | Query 13 |
| 40 | String Functions | Query 14 |
| 41 | IN / NOT IN | Query 15, 18 |
| 42 | BETWEEN | Query 16 |
| 43 | UNION | Query 17 |
| 44 | ORDER BY + LIMIT | Multiple queries |
| 45 | COALESCE | Views, procedures |
| 46 | ROUND | Views |
| 47 | GROUP_CONCAT | Query 2 |
| 48 | Transactions (BEGIN/COMMIT/ROLLBACK) | `sp_book_session` |
| 49 | SAVEPOINT | `sp_book_session` |
| 50 | DECLARE + Handler | `sp_book_session` error handling |
| 51 | IF/ELSE in procedures | All procedures |
| 52 | IN/OUT parameters | All procedures |
| 53 | DETERMINISTIC / READS SQL DATA | All functions |
| 54 | NEW / OLD keywords | All triggers |
| 55 | AFTER INSERT/UPDATE triggers | 8 triggers |
| 56 | ON DUPLICATE KEY UPDATE | Vote routes (upsert) |
| 57 | Normalization (1NF/2NF/3NF) | Entire schema design |
| 58 | Connection Pooling | `server.js` |
| 59 | Parameterized Queries | All API routes |
| 60 | Aliases (table + column) | All queries |
