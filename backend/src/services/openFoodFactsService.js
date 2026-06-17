export async function lookupBarcode(barcode) {
  if (!/^\d{6,18}$/.test(barcode)) {
    return { found: false };
  }

  const response = await fetch(`https://world.openfoodfacts.org/api/v2/product/${barcode}.json`);
  if (!response.ok) {
    return { found: false };
  }

  const data = await response.json();
  if (data.status !== 1 || !data.product) {
    return { found: false };
  }

  const product = data.product;
  const nutrients = product.nutriments ?? {};
  return {
    found: true,
    product: {
      barcode,
      name: product.product_name_tr || product.product_name || 'İsimsiz ürün',
      brand: product.brands || '',
      serving: product.serving_size || '',
      calories100g: Math.round(nutrients['energy-kcal_100g'] ?? 0),
      protein100g: Number(nutrients.proteins_100g ?? 0),
      carbs100g: Number(nutrients.carbohydrates_100g ?? 0),
      fat100g: Number(nutrients.fat_100g ?? 0),
      ingredients: product.ingredients_text_tr || product.ingredients_text || '',
      note: 'Open Food Facts verisine göre gösterilir; etiketle karşılaştırmak iyi olur.',
    },
  };
}
