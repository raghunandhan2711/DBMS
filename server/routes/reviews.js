const express = require('express');
const router = express.Router();

// GET /api/reviews/user/:userId — Reviews for a user
router.get('/user/:userId', async (req, res) => {
    const db = req.app.locals.db;
    try {
        const [rows] = await db.query(`
            SELECT sf.*, u.username AS reviewer_name, u.avatar_url AS reviewer_avatar,
                   s.title AS session_title, sk.skill_name
            FROM session_feedback sf
            INNER JOIN users u ON sf.reviewer_id = u.user_id
            INNER JOIN sessions s ON sf.session_id = s.session_id
            INNER JOIN skills sk ON s.skill_id = sk.skill_id
            WHERE sf.reviewee_id = ?
            ORDER BY sf.created_at DESC
        `, [req.params.userId]);
        res.json(rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// POST /api/reviews — Submit a review
router.post('/', async (req, res) => {
    const db = req.app.locals.db;
    const { session_id, reviewer_id, reviewee_id, rating, comment } = req.body;
    try {
        const [result] = await db.query(
            'INSERT INTO session_feedback (session_id, reviewer_id, reviewee_id, rating, comment) VALUES (?, ?, ?, ?, ?)',
            [session_id, reviewer_id, reviewee_id, rating, comment]
        );
        res.json({ feedback_id: result.insertId, message: 'Review submitted!' });
    } catch (err) {
        if (err.code === 'ER_DUP_ENTRY') {
            return res.status(409).json({ error: 'You already reviewed this session' });
        }
        res.status(500).json({ error: err.message });
    }
});

// GET /api/reviews/leaderboard — Tutor leaderboard (uses VIEW)
router.get('/leaderboard', async (req, res) => {
    const db = req.app.locals.db;
    try {
        const [rows] = await db.query('SELECT * FROM vw_tutor_leaderboard LIMIT 20');
        res.json(rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

module.exports = router;
