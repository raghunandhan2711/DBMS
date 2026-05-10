const express = require('express');
const router = express.Router();

// GET /api/sessions — All sessions (uses VIEW for upcoming)
router.get('/', async (req, res) => {
    const db = req.app.locals.db;
    try {
        const [rows] = await db.query(`
            SELECT s.session_id, s.title, s.description, s.session_date, s.duration_min, s.status, s.meeting_link, s.price,
                   t.user_id AS tutor_id, t.username AS tutor_name, t.full_name AS tutor_fullname, t.avatar_url AS tutor_avatar,
                   l.user_id AS learner_id, l.username AS learner_name, l.full_name AS learner_fullname, l.avatar_url AS learner_avatar,
                   sk.skill_name, sk.category
            FROM sessions s
            INNER JOIN users t ON s.tutor_id = t.user_id
            INNER JOIN users l ON s.learner_id = l.user_id
            INNER JOIN skills sk ON s.skill_id = sk.skill_id
            ORDER BY s.session_date DESC
        `);
        res.json(rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// GET /api/sessions/user/:userId — Sessions for a specific user
router.get('/user/:userId', async (req, res) => {
    const db = req.app.locals.db;
    try {
        const [rows] = await db.query(`
            SELECT s.*, sk.skill_name,
                   t.username AS tutor_name, t.avatar_url AS tutor_avatar,
                   l.username AS learner_name, l.avatar_url AS learner_avatar
            FROM sessions s
            INNER JOIN users t ON s.tutor_id = t.user_id
            INNER JOIN users l ON s.learner_id = l.user_id
            INNER JOIN skills sk ON s.skill_id = sk.skill_id
            WHERE s.tutor_id = ? OR s.learner_id = ?
            ORDER BY s.session_date DESC
        `, [req.params.userId, req.params.userId]);
        res.json(rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// POST /api/sessions — Book a new session (uses stored procedure)
router.post('/', async (req, res) => {
    const db = req.app.locals.db;
    const { tutor_id, learner_id, skill_id, title, description, session_date, duration_min } = req.body;
    try {
        await db.query(
            'CALL sp_book_session(?, ?, ?, ?, ?, ?, ?, @sid, @msg)',
            [tutor_id, learner_id, skill_id, title, description, session_date, duration_min || 60]
        );
        const [result] = await db.query('SELECT @sid AS session_id, @msg AS status_msg');
        if (result[0].session_id === -1) {
            return res.status(400).json({ error: result[0].status_msg });
        }
        res.json({ session_id: result[0].session_id, message: result[0].status_msg });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// PUT /api/sessions/:id/complete — Complete a session (uses stored procedure)
router.put('/:id/complete', async (req, res) => {
    const db = req.app.locals.db;
    try {
        await db.query('CALL sp_complete_session(?, @msg)', [req.params.id]);
        const [result] = await db.query('SELECT @msg AS status_msg');
        res.json({ message: result[0].status_msg });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// PUT /api/sessions/:id/status — Update session status
router.put('/:id/status', async (req, res) => {
    const db = req.app.locals.db;
    try {
        await db.query('UPDATE sessions SET status = ? WHERE session_id = ?', [req.body.status, req.params.id]);
        res.json({ success: true });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

module.exports = router;
