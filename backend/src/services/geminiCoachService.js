import { coachSystemPrompt } from '../prompts/coachSystemPrompt.js';

const geminiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

export async function createCoachReply({ message, history, context }) {
  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey) {
    return {
      text: 'Koç servisi yapılandırılmamış. GEMINI_API_KEY backend ortam değişkeninde eksik.',
      source: 'configuration_error',
    };
  }

  const contents = [
    {
      role: 'user',
      parts: [
        {
          text: [
            coachSystemPrompt,
            `Kullanıcı bağlamı: ${JSON.stringify(context).slice(0, 6000)}`,
            `Son konuşma: ${JSON.stringify(history).slice(0, 4000)}`,
            `Kullanıcı mesajı: ${message}`,
          ].join('\n\n'),
        },
      ],
    },
  ];

  const response = await fetch(`${geminiUrl}?key=${apiKey}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      contents,
      generationConfig: {
        temperature: 0.7,
        maxOutputTokens: 700,
      },
    }),
  });

  if (!response.ok) {
    const body = await response.text();
    console.error('Gemini coach error:', body.slice(0, 300));
    return { text: 'Koç servisi şu anda yanıt veremiyor. Biraz sonra tekrar dene.', source: 'gemini_error' };
  }

  const data = await response.json();
  const text = data?.candidates?.[0]?.content?.parts?.[0]?.text;
  return { text: text || 'Şu an net bir yanıt üretemedim. Sorunu biraz daha detaylandırır mısın?', source: 'gemini' };
}
