import '../food_normalizer.dart';
import '../models/daily_menu_model.dart';

/// KYK İstanbul aylık menüsünün CSV dosyasını ayrıştırır.
///
/// Biçim (`data/kyk/kyk-YYYY-MM.csv`):
/// ```
/// tarih,ogun,yemek,kcal
/// 2026-12-01,kahvalti,Haşlanmış Yumurta,80
/// 2026-12-01,aksam,Mercimek Çorbası,170
/// ```
/// `ogun` yalnızca `kahvalti` veya `aksam` olabilir. `kcal` boş bırakılabilir.
/// `#` ile başlayan satırlar yorumdur. Dosyada `# ORNEK_VERI` satırı varsa
/// menü örnek veri olarak işaretlenir ve uygulamada bu belirtilir.
class KykCsvParser {
  static const sampleMarker = 'ORNEK_VERI';

  static Map<DateTime, KykMenu> parse(String csv) {
    final isSample = csv.contains(sampleMarker);
    final breakfast = <DateTime, List<FoodItem>>{};
    final dinner = <DateTime, List<FoodItem>>{};

    for (final rawLine in csv.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty || line.startsWith('#') || line.startsWith('tarih,')) {
        continue;
      }
      final parts = line.split(',');
      if (parts.length < 3) continue;

      final date = DateTime.tryParse(parts[0].trim());
      if (date == null) continue;
      final day = DateTime(date.year, date.month, date.day);

      final meal = parts[1].trim().toLowerCase();
      // Yemek adında virgül olabilir: son sütun sayıysa kalori kabul edilir.
      final last = parts.last.trim();
      final kcal = parts.length >= 4 ? int.tryParse(last) : null;
      final nameParts = parts.sublist(
        2,
        parts.length >= 4 && (kcal != null || last.isEmpty)
            ? parts.length - 1
            : parts.length,
      );
      final rawName = nameParts.join(',').trim();
      final raw = kcal != null ? '$rawName ($kcal kcal)' : rawName;

      final item = FoodNormalizer.parse(raw);
      if (item == null) continue;

      if (meal == 'kahvalti' || meal == 'kahvaltı') {
        breakfast.putIfAbsent(day, () => []).add(item);
      } else if (meal == 'aksam' || meal == 'akşam') {
        dinner.putIfAbsent(day, () => []).add(item);
      }
    }

    final days = {...breakfast.keys, ...dinner.keys};
    return {
      for (final day in days)
        day: KykMenu(
          breakfast: breakfast[day] == null ? null : MealMenu(breakfast[day]!),
          dinner: dinner[day] == null ? null : MealMenu(dinner[day]!),
          isSample: isSample,
        ),
    };
  }
}
