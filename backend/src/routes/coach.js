import { Router } from 'express';

import { createCoachReply } from '../services/geminiCoachService.js';

const router = Router();

router.post('/chat', async (req, res, next) => {
  try {
    const { message, history = [], context = {} } = req.body ?? {};
    if (!message || typeof message !== 'string') {
      return res.status(400).json({ ok: false, error: 'message alanı gerekli.' });
    }

    const reply = await createCoachReply({
      message: message.trim(),
      history: Array.isArray(history) ? history.slice(-15) : [],
      context,
    });

    return res.json({ ok: true, reply });
  } catch (error) {
    return next(error);
  }
});

export default router;
