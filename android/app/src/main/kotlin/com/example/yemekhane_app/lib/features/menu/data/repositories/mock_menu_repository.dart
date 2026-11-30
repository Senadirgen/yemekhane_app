import '../models/daily_menu_model.dart';

class MockMenuRepository {
  Future<List<DailyMenuModel>> getWeeklyMenus() async {
    await Future.delayed(const Duration(milliseconds: 400)); // Gerçekçi API gecikmesi

    final today = DateTime.now();
    final baseDate = DateTime(today.year, today.month, today.day);

    return List.generate(7, (index) {
      final date = baseDate.add(Duration(days: index));
      return DailyMenuModel(
        date: date,
        ytuMenu: YtuMenu(
          items: index % 2 == 0
              ? ['Mercimek Çorbası', 'Orman Kebabı', 'Pirinç Pilavı', 'Ayran']
              : ['Ezogelin Çorbası', 'İzmir Köfte', 'Makarna', 'Kemalpaşa Tatlısı'],
          totalCalories: index % 2 == 0 ? 850 : 920,
        ),
        kykMenu: KykMenu(
          breakfast: const [
            'Beyaz Peynir',
            'Siyah Zeytin',
            'Haşlanmış Yumurta',
            'Domates & Salatalık',
            'Sınırsız Çay',
          ],
          dinner: index % 2 == 0
              ? ['Yayla Çorbası', 'Tavuk Sote', 'Bulgur Pilavı', 'Mevsim Salata']
              : ['Domates Çorbası', 'Kuru Fasulye', 'Pirinç Pilavı', 'Cacık'],
        ),
      );
    });
  }
}