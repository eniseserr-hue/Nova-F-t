import { Router } from 'express';
import multer from 'multer';

import { analyzeFoodPhoto } from '../services/geminiFoodPhotoService.js';

const router = Router();
const upload = multer({ storage: multer.memoryStorage(), limits: { fileSize: 6 * 1024 * 1024 } });

router.post('/photo-analyze', upload.single('image'), async (req, res, next) => {
  try {
    if (!req.file) {
      return res.status(400).json({ ok: false, error: 'image dosyası gerekli.' });
    }

    const context = req.body.context ? JSON.parse(req.body.context) : {};
    const result = await analyzeFoodPhoto({ image: req.file, context });
    return res.json({ ok: true, result });
  } catch (error) {
    return next(error);
  }
});

export default router;
