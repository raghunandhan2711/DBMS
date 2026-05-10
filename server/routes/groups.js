const express = require('express');
const router = express.Router();

// GET /api/groups — All study groups (uses VIEW)
router.get('/', async (req, res) => {
    const db = req.app.locals.db;
    try {
        const [rows] = await db.query('SELECT * FROM vw_study_groups ORDER BY created_at DESC');
        res.json(rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// GET /api/groups/:id/members — Members of a group
router.get('/:id/members', async (req, res) => {
    const db = req.app.locals.db;
    try {
        const [rows] = await db.query(`
            SELECT gm.*, u.username, u.full_name, u.avatar_url
            FROM group_members gm
            INNER JOIN users u ON gm.user_id = u.user_id
            WHERE gm.group_id = ?
            ORDER BY gm.joined_at
        `, [req.params.id]);
        res.json(rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// POST /api/groups — Create a new study group
router.post('/', async (req, res) => {
    const db = req.app.locals.db;
    const { creator_id, skill_id, group_name, description, max_members, meeting_time } = req.body;
    try {
        const [result] = await db.query(
            'INSERT INTO study_groups (creator_id, skill_id, group_name, description, max_members, meeting_time) VALUES (?, ?, ?, ?, ?, ?)',
            [creator_id, skill_id, group_name, description, max_members || 10, meeting_time]
        );
        // Auto-add creator as admin
        await db.query(
            'INSERT INTO group_members (group_id, user_id, role) VALUES (?, ?, ?)',
            [result.insertId, creator_id, 'admin']
        );
        res.json({ group_id: result.insertId, message: 'Group created!' });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// POST /api/groups/:id/join — Join a group (uses stored procedure)
router.post('/:id/join', async (req, res) => {
    const db = req.app.locals.db;
    try {
        await db.query('CALL sp_join_group(?, ?, @msg)', [req.params.id, req.body.user_id]);
        const [result] = await db.query('SELECT @msg AS status_msg');
        if (result[0].status_msg.startsWith('Error')) {
            return res.status(400).json({ error: result[0].status_msg });
        }
        res.json({ message: result[0].status_msg });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

module.exports = router;
