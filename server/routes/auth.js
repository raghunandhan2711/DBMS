const express = require('express');
const router = express.Router();

// POST /api/auth/login
router.post('/login', async (req, res) => {
    const db = req.app.locals.db;
    const { username, password } = req.body;
    try {
        const [rows] = await db.query(
            'SELECT user_id, username, full_name, email, avatar_url, role, xp_points FROM users WHERE username = ? AND is_active = TRUE',
            [username]
        );
        if (rows.length === 0) {
            return res.status(401).json({ error: 'Invalid credentials' });
        }
        // Static auth: accept any password
        res.json({ user: rows[0] });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// POST /api/auth/register
router.post('/register', async (req, res) => {
    const db = req.app.locals.db;
    const { username, email, password, full_name } = req.body;
    try {
        const [result] = await db.query(
            'INSERT INTO users (username, email, password_hash, full_name) VALUES (?, ?, ?, ?)',
            [username, email, '$2b$10$static_hash', full_name]
        );
        const [user] = await db.query(
            'SELECT user_id, username, full_name, email, avatar_url, role, xp_points FROM users WHERE user_id = ?',
            [result.insertId]
        );
        res.json({ user: user[0] });
    } catch (err) {
        if (err.code === 'ER_DUP_ENTRY') {
            return res.status(409).json({ error: 'Username or email already exists' });
        }
        res.status(500).json({ error: err.message });
    }
});

// GET /api/auth/users
router.get('/users', async (req, res) => {
    const db = req.app.locals.db;
    try {
        const [rows] = await db.query(
            'SELECT user_id, username, full_name, avatar_url, role, xp_points, created_at FROM users WHERE is_active = TRUE ORDER BY xp_points DESC'
        );
        res.json(rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

module.exports = router;
