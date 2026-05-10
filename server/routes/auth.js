const express = require('express');
const bcrypt = require('bcryptjs');
const router = express.Router();

// POST /api/auth/login — Real authentication with bcrypt
router.post('/login', async (req, res) => {
    const db = req.app.locals.db;
    const { username, password } = req.body;

    if (!username || !password) {
        return res.status(400).json({ error: 'Username and password are required' });
    }

    try {
        const [rows] = await db.query(
            'SELECT user_id, username, full_name, email, avatar_url, role, xp_points, password_hash FROM users WHERE username = ? AND is_active = TRUE',
            [username]
        );

        if (rows.length === 0) {
            return res.status(401).json({ error: 'No account found with that username' });
        }

        const user = rows[0];

        // Compare password with stored hash
        const isMatch = await bcrypt.compare(password, user.password_hash);
        if (!isMatch) {
            return res.status(401).json({ error: 'Incorrect password. Please try again.' });
        }

        // Don't send password_hash to client
        delete user.password_hash;
        res.json({ user });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// POST /api/auth/register — Real registration with hashed password
router.post('/register', async (req, res) => {
    const db = req.app.locals.db;
    const { username, email, password, full_name } = req.body;

    // Validation
    if (!username || !email || !password || !full_name) {
        return res.status(400).json({ error: 'All fields are required' });
    }
    if (username.length < 3) {
        return res.status(400).json({ error: 'Username must be at least 3 characters' });
    }
    if (password.length < 6) {
        return res.status(400).json({ error: 'Password must be at least 6 characters' });
    }
    if (!email.includes('@')) {
        return res.status(400).json({ error: 'Please enter a valid email address' });
    }

    try {
        // Hash password with 10 salt rounds
        const salt = await bcrypt.genSalt(10);
        const password_hash = await bcrypt.hash(password, salt);

        const [result] = await db.query(
            'INSERT INTO users (username, email, password_hash, full_name) VALUES (?, ?, ?, ?)',
            [username, email, password_hash, full_name]
        );

        const [user] = await db.query(
            'SELECT user_id, username, full_name, email, avatar_url, role, xp_points FROM users WHERE user_id = ?',
            [result.insertId]
        );
        res.json({ user: user[0], message: 'Account created successfully!' });
    } catch (err) {
        if (err.code === 'ER_DUP_ENTRY') {
            if (err.message.includes('username')) {
                return res.status(409).json({ error: 'This username is already taken' });
            }
            if (err.message.includes('email')) {
                return res.status(409).json({ error: 'An account with this email already exists' });
            }
            return res.status(409).json({ error: 'Username or email already exists' });
        }
        res.status(500).json({ error: err.message });
    }
});

// GET /api/auth/users — List all users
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

// GET /api/auth/user/:id — Get single user profile
router.get('/user/:id', async (req, res) => {
    const db = req.app.locals.db;
    try {
        const [rows] = await db.query(
            'SELECT user_id, username, full_name, email, avatar_url, bio, role, xp_points, created_at FROM users WHERE user_id = ?',
            [req.params.id]
        );
        if (rows.length === 0) return res.status(404).json({ error: 'User not found' });
        res.json(rows[0]);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

module.exports = router;
