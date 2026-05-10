const express = require('express');
const router = express.Router();

// GET /api/dashboard/:userId — User dashboard (uses VIEW)
router.get('/:userId', async (req, res) => {
    const db = req.app.locals.db;
    try {
        const [stats] = await db.query('SELECT * FROM vw_user_dashboard WHERE user_id = ?', [req.params.userId]);
        const [upcoming] = await db.query(`
            SELECT s.session_id, s.title, s.session_date, s.duration_min, s.status, sk.skill_name,
                   t.username AS tutor_name, l.username AS learner_name
            FROM sessions s
            INNER JOIN users t ON s.tutor_id = t.user_id
            INNER JOIN users l ON s.learner_id = l.user_id
            INNER JOIN skills sk ON s.skill_id = sk.skill_id
            WHERE (s.tutor_id = ? OR s.learner_id = ?) AND s.status IN ('pending','confirmed')
            ORDER BY s.session_date ASC LIMIT 5
        `, [req.params.userId, req.params.userId]);

        // Recent activity
        const [activity] = await db.query(`
            SELECT * FROM activity_log WHERE user_id = ? ORDER BY created_at DESC LIMIT 10
        `, [req.params.userId]);

        res.json({ stats: stats[0] || {}, upcoming, activity });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// GET /api/dashboard/leaderboard/top — Top users
router.get('/leaderboard/top', async (req, res) => {
    const db = req.app.locals.db;
    try {
        const [rows] = await db.query(`
            SELECT user_id, username, full_name, avatar_url, xp_points, role,
                   fn_user_avg_rating(user_id) AS avg_rating,
                   fn_teaching_hours(user_id) AS teaching_hours
            FROM users
            WHERE is_active = TRUE
            ORDER BY xp_points DESC
            LIMIT 10
        `);
        res.json(rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

module.exports = router;
