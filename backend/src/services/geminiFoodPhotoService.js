import { foodPhotoPrompt } from '../prompts/foodPhotoPrompt.js';

const geminiVisionUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

export async function analyzeFoodPhoto({ image, context }) {
  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey) {
    return {
      error: 'GEMINI_API_KEY backend ortam değişkeninde eksik.',
      source: 'configuration_error',
    };
  }

  const response = await fetch(`${geminiVisionUrl}?key=${apiKey}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      contents: [
        {
          role: 'user',
          parts: [
            { text: `${foodPhotoPrompt}\nKullanıcı bağlamı: ${JSON.stringify(context).slice(0, 2000)}` },
            { inlineData: { mimeType: image.mimetype, data: image.buffer.toString('base64') } },
          ],
        },
      ],
      generationConfig: { temperature: 0.2, maxOutputTokens: 900 },
    }),
  });

  if (!response.ok) {
    const body = await response.text();
    console.error('Gemini food photo error:', body.slice(0, 300));
    return { error: 'Fotoğraf analizi şu anda yapılamadı.', source: 'gemini_error' };
  }

  const data = await response.json();
  const text = data?.candidates?.[0]?.content?.parts?.[0]?.text ?? '{}';
  try {
    return JSON.parse(text.replace(/^```json|```$/g, '').trim());
  } catch {
    return { raw: text, note: 'AI cevabı JSON olarak çözümlenemedi.', source: 'gemini' };
  }
}
