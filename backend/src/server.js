import cors from 'cors';
import dotenv from 'dotenv';
import express from 'express';

import barcodeRouter from './routes/barcode.js';
import coachRouter from './routes/coach.js';
import foodPhotoRouter from './routes/food_photo.js';
import healthRouter from './routes/health.js';

dotenv.config();

const app = express();
const port = process.env.PORT || 3000;
const allowedOrigins = process.env.ALLOWED_ORIGINS || '*';

app.use(cors({
  origin: allowedOrigins === '*' ? '*' : allowedOrigins.split(',').map((item) => item.trim()),
}));
app.use(express.json({ limit: '1mb' }));

app.use('/health', healthRouter);
app.use('/api/coach', coachRouter);
app.use('/api/food', foodPhotoRouter);
app.use('/api/barcode', barcodeRouter);

app.use((err, _req, res, _next) => {
  console.error('Request error:', err.message);
  res.status(500).json({ ok: false, error: 'Sunucu isteği işleyemedi.' });
});

app.listen(port, () => {
  console.log(`nova-fit-backend listening on port ${port}`);
});
