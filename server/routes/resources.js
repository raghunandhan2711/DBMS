const express = require('express');
const router = express.Router();

// GET /api/resources — All resources (uses VIEW)
router.get('/', async (req, res) => {
    const db = req.app.locals.db;
    try {
        const [rows] = await db.query('SELECT * FROM vw_resource_library');
        res.json(rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// POST /api/resources — Share a resource
router.post('/', async (req, res) => {
    const db = req.app.locals.db;
    const { uploader_id, skill_id, title, description, resource_type, resource_url } = req.body;
    try {
        const [result] = await db.query(
            'INSERT INTO resources (uploader_id, skill_id, title, description, resource_type, resource_url) VALUES (?, ?, ?, ?, ?, ?)',
            [uploader_id, skill_id, title, description, resource_type, resource_url]
        );
        res.json({ resource_id: result.insertId, message: 'Resource shared!' });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// POST /api/resources/:id/vote — Vote on a resource
router.post('/:id/vote', async (req, res) => {
    const db = req.app.locals.db;
    try {
        await db.query(
            'INSERT INTO resource_votes (resource_id, user_id, vote_type) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE vote_type = ?',
            [req.params.id, req.body.user_id, req.body.vote_type, req.body.vote_type]
        );
        res.json({ success: true });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

module.exports = router;
