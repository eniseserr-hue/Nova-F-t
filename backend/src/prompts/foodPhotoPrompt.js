export const foodPhotoPrompt = `
Fotoğraftaki yemeği tahmini olarak analiz et.
Sadece geçerli JSON döndür.
Şema:
{
  "mealName": "",
  "confidence": "low|medium|high",
  "items": [
    {
      "name": "",
      "estimatedGrams": 0,
      "calories": 0,
      "protein": 0,
      "carbs": 0,
      "fat": 0
    }
  ],
  "total": {
    "calories": 0,
    "protein": 0,
    "carbs": 0,
    "fat": 0
  },
  "note": "Fotoğrafa göre tahmindir. Porsiyon ve yağ miktarına göre değişebilir."
}
`;
