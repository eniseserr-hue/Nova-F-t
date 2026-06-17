import { Router } from 'express';

import { lookupBarcode } from '../services/openFoodFactsService.js';

const router = Router();

router.get('/:barcode', async (req, res, next) => {
  try {
    const result = await lookupBarcode(req.params.barcode);
    if (!result.found) {
      return res.status(404).json({ ok: false, found: false, error: 'Ürün bulunamadı.' });
    }
    return res.json({ ok: true, found: true, product: result.product });
  } catch (error) {
    return next(error);
  }
});

export default router;
