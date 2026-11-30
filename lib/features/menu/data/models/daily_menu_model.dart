import 'package:equatable/equatable.dart';

enum FoodCategory { soup, mainDish, sideDish, dessertOrDrink }

class FoodItem extends Equatable {
  final String name;
  final FoodCategory category;
  final int calories;
  final bool isVegetarian;
  final bool isHighProtein;

  const FoodItem({
    required this.name,
    required this.category,
    this.calories = 0,
    this.isVegetarian = false,
    this.isHighProtein = false,
  });

  @override
  List<Object?> get props => [
        name,
        category,
        calories,
        isVegetarian,
        isHighProtein,
      ];
}

class DailyMenuModel extends Equatable {
  final DateTime date;
  final YtuMenu? ytuMenu;
  final KykMenu? kykMenu;

  const DailyMenuModel({
    required this.date,
    this.ytuMenu,
    this.kykMenu,
  });

  @override
  List<Object?> get props => [date, ytuMenu, kykMenu];
}

class YtuMenu extends Equatable {
  final List<FoodItem> items;
  final int totalCalories;
  final String serviceHours;

  const YtuMenu({
    required this.items,
    required this.totalCalories,
    this.serviceHours = 'Öğle 11:30 - 14:30  •  Akşam 17:00 - 19:15',
  });

  @override
  List<Object?> get props => [items, totalCalories, serviceHours];
}

class KykMenu extends Equatable {
  final List<FoodItem> breakfast;
  final List<FoodItem> dinner;
  final String breakfastHours;
  final String dinnerHours;

  const KykMenu({
    required this.breakfast,
    required this.dinner,
    this.breakfastHours = 'Hafta İçi 06:00 - 12:00  •  Hafta Sonu 06:00 - 12:30',
    this.dinnerHours = '16:00 - 23:00',
  });

  @override
  List<Object?> get props => [breakfast, dinner, breakfastHours, dinnerHours];
}