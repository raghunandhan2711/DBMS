const express = require('express');
const router = express.Router();

// GET /api/forum — Forum posts (uses VIEW)
router.get('/', async (req, res) => {
    const db = req.app.locals.db;
    try {
        const [rows] = await db.query('SELECT * FROM vw_forum_overview');
        res.json(rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// GET /api/forum/:id — Single post with replies (Self-Join)
router.get('/:id', async (req, res) => {
    const db = req.app.locals.db;
    try {
        const [post] = await db.query(`
            SELECT fp.*, u.username, u.full_name, u.avatar_url, s.skill_name
            FROM forum_posts fp
            INNER JOIN users u ON fp.author_id = u.user_id
            LEFT JOIN skills s ON fp.skill_id = s.skill_id
            WHERE fp.post_id = ?
        `, [req.params.id]);

        const [replies] = await db.query(`
            SELECT fp.*, u.username, u.full_name, u.avatar_url,
                   COALESCE(SUM(CASE WHEN fv.vote_type='upvote' THEN 1 ELSE 0 END),0) AS upvotes
            FROM forum_posts fp
            INNER JOIN users u ON fp.author_id = u.user_id
            LEFT JOIN forum_votes fv ON fp.post_id = fv.post_id
            WHERE fp.parent_id = ?
            GROUP BY fp.post_id, fp.author_id, fp.skill_id, fp.parent_id, fp.title, fp.content,
                     fp.is_answered, fp.view_count, fp.created_at, fp.updated_at,
                     u.username, u.full_name, u.avatar_url
            ORDER BY upvotes DESC, fp.created_at ASC
        `, [req.params.id]);

        // Increment view count
        await db.query('UPDATE forum_posts SET view_count = view_count + 1 WHERE post_id = ?', [req.params.id]);

        res.json({ post: post[0], replies });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// POST /api/forum — Create a post or reply
router.post('/', async (req, res) => {
    const db = req.app.locals.db;
    const { author_id, skill_id, parent_id, title, content } = req.body;
    try {
        const [result] = await db.query(
            'INSERT INTO forum_posts (author_id, skill_id, parent_id, title, content) VALUES (?, ?, ?, ?, ?)',
            [author_id, skill_id || null, parent_id || null, title || null, content]
        );
        res.json({ post_id: result.insertId, message: parent_id ? 'Reply posted!' : 'Question posted!' });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// POST /api/forum/:id/vote — Vote on a post
router.post('/:id/vote', async (req, res) => {
    const db = req.app.locals.db;
    try {
        await db.query(
            'INSERT INTO forum_votes (post_id, user_id, vote_type) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE vote_type = ?',
            [req.params.id, req.body.user_id, req.body.vote_type, req.body.vote_type]
        );
        res.json({ success: true });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

module.exports = router;
