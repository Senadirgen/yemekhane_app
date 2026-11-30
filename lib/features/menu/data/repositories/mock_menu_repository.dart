import '../models/daily_menu_model.dart';

class MockMenuRepository {
  Future<List<DailyMenuModel>> getWeeklyMenus() async {
    await Future.delayed(const Duration(milliseconds: 300));

    final today = DateTime.now();
    final baseDate = DateTime(today.year, today.month, today.day);

    return List.generate(7, (index) {
      final date = baseDate.add(Duration(days: index));
      final isEven = index % 2 == 0;

      return DailyMenuModel(
        date: date,
        ytuMenu: YtuMenu(
          totalCalories: isEven ? 865 : 940,
          items: isEven
              ? const [
                  FoodItem(
                    name: 'Süzme Mercimek Çorbası',
                    category: FoodCategory.soup,
                    calories: 145,
                    isVegetarian: true,
                  ),
                  FoodItem(
                    name: 'Orman Kebabı',
                    category: FoodCategory.mainDish,
                    calories: 380,
                    isHighProtein: true,
                  ),
                  FoodItem(
                    name: 'Tereyağlı Pirinç Pilavı',
                    category: FoodCategory.sideDish,
                    calories: 240,
                    isVegetarian: true,
                  ),
                  FoodItem(
                    name: 'Ayran',
                    category: FoodCategory.dessertOrDrink,
                    calories: 100,
                    isVegetarian: true,
                  ),
                ]
              : const [
                  FoodItem(
                    name: 'Ezogelin Çorbası',
                    category: FoodCategory.soup,
                    calories: 150,
                    isVegetarian: true,
                  ),
                  FoodItem(
                    name: 'Fırın İzmir Köfte',
                    category: FoodCategory.mainDish,
                    calories: 410,
                    isHighProtein: true,
                  ),
                  FoodItem(
                    name: 'Soslu Makarna',
                    category: FoodCategory.sideDish,
                    calories: 230,
                    isVegetarian: true,
                  ),
                  FoodItem(
                    name: 'Kemalpaşa Tatlısı',
                    category: FoodCategory.dessertOrDrink,
                    calories: 150,
                    isVegetarian: true,
                  ),
                ],
        ),
        kykMenu: KykMenu(
          breakfast: const [
            FoodItem(
              name: 'Beyaz Peynir & Kaşar Peynir',
              category: FoodCategory.mainDish,
              calories: 180,
              isVegetarian: true,
              isHighProtein: true,
            ),
            FoodItem(
              name: 'Haşlanmış Yumurta',
              category: FoodCategory.mainDish,
              calories: 80,
              isVegetarian: true,
              isHighProtein: true,
            ),
            FoodItem(
              name: 'Siyah & Yeşil Zeytin',
              category: FoodCategory.sideDish,
              calories: 65,
              isVegetarian: true,
            ),
            FoodItem(
              name: 'Domates & Salatalık Söğüş',
              category: FoodCategory.sideDish,
              calories: 35,
              isVegetarian: true,
            ),
            FoodItem(
              name: 'Sınırsız Çay',
              category: FoodCategory.dessertOrDrink,
              calories: 5,
              isVegetarian: true,
            ),
          ],
          dinner: isEven
              ? const [
                  FoodItem(
                    name: 'Yayla Çorbası',
                    category: FoodCategory.soup,
                    calories: 140,
                    isVegetarian: true,
                  ),
                  FoodItem(
                    name: 'Sebzeli Tavuk Sote',
                    category: FoodCategory.mainDish,
                    calories: 360,
                    isHighProtein: true,
                  ),
                  FoodItem(
                    name: 'Şehriyeli Bulgur Pilavı',
                    category: FoodCategory.sideDish,
                    calories: 220,
                    isVegetarian: true,
                  ),
                  FoodItem(
                    name: 'Mevsim Salata',
                    category: FoodCategory.dessertOrDrink,
                    calories: 55,
                    isVegetarian: true,
                  ),
                ]
              : const [
                  FoodItem(
                    name: 'Domates Çorbası',
                    category: FoodCategory.soup,
                    calories: 130,
                    isVegetarian: true,
                  ),
                  FoodItem(
                    name: 'Etli Kuru Fasulye',
                    category: FoodCategory.mainDish,
                    calories: 390,
                    isHighProtein: true,
                  ),
                  FoodItem(
                    name: 'Pirinç Pilavı',
                    category: FoodCategory.sideDish,
                    calories: 240,
                    isVegetarian: true,
                  ),
                  FoodItem(
                    name: 'Cacık',
                    category: FoodCategory.dessertOrDrink,
                    calories: 90,
                    isVegetarian: true,
                  ),
                ],
        ),
      );
    });
  }
}