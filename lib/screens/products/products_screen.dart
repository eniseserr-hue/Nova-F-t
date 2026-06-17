import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../models/app_models.dart';
import '../../providers/app_state.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        GlassCard(
          gradient: const LinearGradient(colors: [Color(0xFF050810), Color(0xFF0F1525)]),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Chip(label: Text('ÜRÜNLER'), avatar: Icon(Icons.qr_code_scanner, size: 16)),
              const Spacer(),
              IconButton.filledTonal(onPressed: () {}, icon: const Icon(Icons.help_outline)),
            ]),
            const SizedBox(height: 18),
            Text('Paketli Ürünleri Tara', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 16),
            Text('Barkod verisi backend üzerinden Open Food Facts ile sorgulanır. Backend yoksa elle ekleme her zaman çalışır.', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 22),
            PrimaryButton(label: 'BARKOD TARA', light: true, icon: Icons.qr_code_scanner, onPressed: () => _openScanner(context)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: PrimaryButton(label: 'BARKOD YAZ', icon: Icons.keyboard, onPressed: () => _showManualBarcode(context))),
              const SizedBox(width: 10),
              Expanded(child: PrimaryButton(label: 'FOTOĞRAF', icon: Icons.camera_alt, onPressed: () => _pickFoodPhoto(context))),
            ]),
          ]),
        ),
        const SectionTitle('Son Taramalar'),
        if (state.scans.isEmpty)
          const EmptyPanel('Son barkod taramaların burada görünecek.', icon: Icons.qr_code_scanner)
        else
          for (final scan in state.scans) _ProductTile(product: scan),
        const SectionTitle('Favori ürünler'),
        if (state.favorites.isEmpty)
          const EmptyPanel('Ürünleri favorilere kaydedip sonra hızlıca dönebilirsin.', icon: Icons.favorite_border)
        else
          for (final product in state.favorites) _ProductTile(product: product),
      ]),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product});
  final ProductScan product;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        onTap: () => _showProduct(context, product),
        child: Row(children: [
          const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.inventory_2, color: AppColors.ink)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
            if (product.brand.isNotEmpty) Text(product.brand, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium),
            Text('${product.calories} kcal • P ${product.protein}g • K ${product.carbs}g • Y ${product.fat}g', style: Theme.of(context).textTheme.bodyMedium),
          ])),
          IconButton(onPressed: () => context.read<AppState>().toggleFavorite(product), icon: Icon(product.favorite ? Icons.favorite : Icons.favorite_border, color: AppColors.green)),
        ]),
      ),
    );
  }
}

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  bool done = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        MobileScanner(
          onDetect: (capture) {
            if (done) return;
            final code = capture.barcodes.firstOrNull?.rawValue;
            if (code == null || code.isEmpty) return;
            done = true;
            Navigator.pop(context, code);
          },
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(children: [
              IconButton.filled(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              const SizedBox(width: 12),
              Expanded(child: Text('Barkodu çerçeveye getir', style: Theme.of(context).textTheme.titleLarge)),
            ]),
          ),
        ),
      ]),
    );
  }
}

Future<void> _openScanner(BuildContext context) async {
  final code = await Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()));
  if (code == null || !context.mounted) return;
  await _lookupAndShow(context, code);
}

void _showManualBarcode(BuildContext context) {
  final controller = TextEditingController();
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.panel,
    showDragHandle: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(left: 20, right: 20, bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Barkod yaz', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        TextField(controller: controller, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Barkod numarası')),
        const SizedBox(height: 16),
        PrimaryButton(label: 'SORGULA', icon: Icons.search, onPressed: () async {
          final code = controller.text.trim();
          Navigator.pop(sheetContext);
          if (code.isNotEmpty) await _lookupAndShow(context, code);
        }),
      ]),
    ),
  ).whenComplete(controller.dispose);
}

Future<void> _lookupAndShow(BuildContext context, String barcode) async {
  _showLoading(context, 'Ürün aranıyor...');
  try {
    final product = await context.read<AppState>().lookupBarcode(barcode);
    if (!context.mounted) return;
    Navigator.pop(context);
    _showProduct(context, product);
  } catch (error) {
    if (!context.mounted) return;
    Navigator.pop(context);
    _showError(context, error.toString(), onManual: () => _showManualProduct(context, barcode));
  }
}

Future<void> _pickFoodPhoto(BuildContext context) async {
  final picker = ImagePicker();
  final picked = await picker.pickImage(source: ImageSource.camera, imageQuality: 80, maxWidth: 1400);
  if (picked == null || !context.mounted) return;
  _showLoading(context, 'Fotoğraf analiz ediliyor...');
  try {
    final result = await context.read<AppState>().analyzeFoodPhoto(File(picked.path));
    if (!context.mounted) return;
    Navigator.pop(context);
    _showPhotoResult(context, result);
  } catch (error) {
    if (!context.mounted) return;
    Navigator.pop(context);
    _showError(context, error.toString());
  }
}

void _showProduct(BuildContext context, ProductScan product) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.panel,
    showDragHandle: true,
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(product.name, style: Theme.of(context).textTheme.headlineMedium),
        if (product.brand.isNotEmpty) Text(product.brand, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 12),
        Text('${product.calories} kcal • Protein ${product.protein}g • Karbonhidrat ${product.carbs}g • Yağ ${product.fat}g', style: Theme.of(context).textTheme.bodyLarge),
        if (product.serving.isNotEmpty) Text('Porsiyon: ${product.serving}', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 12),
        Text(product.note, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: PrimaryButton(label: 'FAVORİ', icon: Icons.favorite, onPressed: () => context.read<AppState>().toggleFavorite(product))),
          const SizedBox(width: 10),
          Expanded(child: PrimaryButton(label: 'ÖĞÜNE EKLE', icon: Icons.add, light: true, onPressed: () {
            context.read<AppState>().addFood(2, FoodItem(product.name, product.calories, product.protein, product.carbs, product.fat, source: 'barcode'));
            Navigator.pop(sheetContext);
          })),
        ]),
        TextButton(onPressed: () => Navigator.pop(sheetContext), child: const Text('Kapat')),
      ]),
    ),
  );
}

void _showPhotoResult(BuildContext context, Map<String, dynamic> result) {
  final total = (result['total'] as Map?) ?? const {};
  final mealName = result['mealName']?.toString() ?? 'Fotoğraftan tahmini yemek';
  final calories = _asInt(total['calories']);
  final protein = _asInt(total['protein']);
  final carbs = _asInt(total['carbs']);
  final fat = _asInt(total['fat']);
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.panel,
    showDragHandle: true,
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(mealName, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text('Güven: ${result['confidence'] ?? 'medium'}', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 12),
        Text('$calories kcal • Protein ${protein}g • Karbonhidrat ${carbs}g • Yağ ${fat}g', style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 12),
        Text(result['note']?.toString() ?? 'Fotoğrafa göre tahmindir. Porsiyon ve yağ miktarına göre değişebilir.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 18),
        PrimaryButton(label: 'ÖĞÜNE EKLE', icon: Icons.add, onPressed: () {
          context.read<AppState>().addFood(2, FoodItem(mealName, calories, protein, carbs, fat, source: 'photo'));
          Navigator.pop(sheetContext);
        }),
        TextButton(onPressed: () => Navigator.pop(sheetContext), child: const Text('İptal')),
      ]),
    ),
  );
}

void _showManualProduct(BuildContext context, String barcode) {
  final name = TextEditingController();
  final calories = TextEditingController();
  final protein = TextEditingController();
  final carbs = TextEditingController();
  final fat = TextEditingController();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.panel,
    showDragHandle: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(left: 20, right: 20, bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Elle ürün ekle', style: Theme.of(context).textTheme.headlineMedium),
        for (final item in [('Ürün adı', name), ('Kalori', calories), ('Protein', protein), ('Karbonhidrat', carbs), ('Yağ', fat)])
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: TextField(controller: item.$2, keyboardType: item.$1 == 'Ürün adı' ? TextInputType.text : TextInputType.number, decoration: InputDecoration(labelText: item.$1)),
          ),
        const SizedBox(height: 16),
        PrimaryButton(label: 'KAYDET', icon: Icons.save, onPressed: () {
          final product = ProductScan(
            barcode: barcode,
            name: name.text.trim().isEmpty ? 'Elle eklenen ürün' : name.text.trim(),
            calories: int.tryParse(calories.text) ?? 0,
            protein: int.tryParse(protein.text) ?? 0,
            carbs: int.tryParse(carbs.text) ?? 0,
            fat: int.tryParse(fat.text) ?? 0,
            note: 'Kullanıcı tarafından elle eklendi.',
          );
          Navigator.pop(sheetContext);
          _showProduct(context, product);
        }),
      ]),
    ),
  );
}

void _showLoading(BuildContext context, String text) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      backgroundColor: AppColors.panel,
      content: Row(children: [
        const CircularProgressIndicator(color: AppColors.cyan),
        const SizedBox(width: 16),
        Expanded(child: Text(text)),
      ]),
    ),
  );
}

void _showError(BuildContext context, String message, {VoidCallback? onManual}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.panel,
    showDragHandle: true,
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Bağlantı kurulamadı', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 10),
        Text(message, style: Theme.of(context).textTheme.bodyLarge),
        if (onManual != null) ...[
          const SizedBox(height: 16),
          PrimaryButton(label: 'ELLE ÜRÜN EKLE', icon: Icons.edit, onPressed: () {
            Navigator.pop(sheetContext);
            onManual();
          }),
        ],
      ]),
    ),
  );
}

int _asInt(Object? value) {
  if (value is num) return value.round();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
