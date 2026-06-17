# NOVA FIT Backend

Deploy edilebilir Node.js + Express backend. Gemini API anahtarı sadece backend ortam değişkeninde tutulur; Flutter içine yazılmaz.

## Local Çalıştırma

1. `backend` klasörüne gir.
2. `npm install`
3. `.env.example` dosyasını `.env` olarak kopyala.
4. `.env` içine `GEMINI_API_KEY` değerini ekle.
5. `npm run dev` ile local çalıştır.
6. Sağlık kontrolü: `http://localhost:3000/health`

## Deploy

Render, Railway, Vercel benzeri Node.js ortamlarında çalışır. Deploy ortamında `GEMINI_API_KEY`, `PORT`, `NODE_ENV` ve gerekirse `ALLOWED_ORIGINS` environment variable olarak tanımlanmalıdır.

Örnek backend URL:

`https://nova-fit-backend.onrender.com`

## Endpointler

- `GET /health`
- `POST /api/coach/chat`
- `POST /api/food/photo-analyze`
- `GET /api/barcode/:barcode`
