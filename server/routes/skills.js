const express = require('express');
const router = express.Router();

// GET /api/skills — Skill marketplace (uses VIEW)
router.get('/', async (req, res) => {
    const db = req.app.locals.db;
    try {
        const [rows] = await db.query('SELECT * FROM vw_skill_marketplace');
        res.json(rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// GET /api/skills/all — Raw skills list
router.get('/all', async (req, res) => {
    const db = req.app.locals.db;
    try {
        const [rows] = await db.query('SELECT * FROM skills ORDER BY category, skill_name');
        res.json(rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// GET /api/skills/tutors/:skillId — Tutors for a specific skill
router.get('/tutors/:skillId', async (req, res) => {
    const db = req.app.locals.db;
    try {
        const [rows] = await db.query(`
            SELECT u.user_id, u.username, u.full_name, u.avatar_url, us.proficiency,
                   fn_user_avg_rating(u.user_id) AS avg_rating,
                   fn_teaching_hours(u.user_id) AS teaching_hours
            FROM user_skills us
            INNER JOIN users u ON us.user_id = u.user_id
            WHERE us.skill_id = ? AND us.can_teach = TRUE
            ORDER BY avg_rating DESC
        `, [req.params.skillId]);
        res.json(rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// GET /api/skills/user/:userId — Skills for a specific user
router.get('/user/:userId', async (req, res) => {
    const db = req.app.locals.db;
    try {
        const [rows] = await db.query(`
            SELECT us.*, s.skill_name, s.category
            FROM user_skills us
            INNER JOIN skills s ON us.skill_id = s.skill_id
            WHERE us.user_id = ?
        `, [req.params.userId]);
        res.json(rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// POST /api/skills/user — Add a skill to user profile
router.post('/user', async (req, res) => {
    const db = req.app.locals.db;
    const { user_id, skill_id, proficiency, can_teach, wants_to_learn } = req.body;
    try {
        await db.query(
            'INSERT INTO user_skills (user_id, skill_id, proficiency, can_teach, wants_to_learn) VALUES (?, ?, ?, ?, ?)',
            [user_id, skill_id, proficiency, can_teach, wants_to_learn]
        );
        res.json({ success: true });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// GET /api/skills/requests — Open skill requests
router.get('/requests', async (req, res) => {
    const db = req.app.locals.db;
    try {
        const [rows] = await db.query(`
            SELECT sr.*, u.username, u.full_name, u.avatar_url, s.skill_name, s.category
            FROM skill_requests sr
            INNER JOIN users u ON sr.requester_id = u.user_id
            INNER JOIN skills s ON sr.skill_id = s.skill_id
            WHERE sr.status = 'open'
            ORDER BY sr.created_at DESC
        `);
        res.json(rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

module.exports = router;
