import 'package:equatable/equatable.dart';

import '../data/models/daily_menu_model.dart';

enum MenuSourceFilter { all, ytu, kyk }

/// Ekranda hangi öğünlerin gösterileceği:
/// gündüz = KYK kahvaltı + YTÜ öğle, akşam = KYK akşam + YTÜ akşam.
enum MealSlot { daytime, evening }

class MenuState extends Equatable {
  final bool isLoading;
  final List<DailyMenuModel> menus;
  final int selectedDayIndex;
  final MenuSourceFilter sourceFilter;
  final MealSlot mealSlot;
  final Set<String> favoriteFoods;
  final bool onlyVegetarian;
  final String? errorMessage;

  const MenuState({
    this.isLoading = false,
    this.menus = const [],
    this.selectedDayIndex = 0,
    this.sourceFilter = MenuSourceFilter.all,
    this.mealSlot = MealSlot.evening,
    this.favoriteFoods = const {},
    this.onlyVegetarian = false,
    this.errorMessage,
  });

  DailyMenuModel? get selectedMenu =>
      menus.isNotEmpty && selectedDayIndex < menus.length
      ? menus[selectedDayIndex]
      : null;

  /// Seçili gün ve öğün için YTÜ menüsü (vejetaryen filtresi açıksa
  /// YTÜ'nün vejetaryen alternatifi).
  MealMenu? get ytuMeal {
    final ytu = selectedMenu?.ytuMenu;
    if (ytu == null) return null;
    if (mealSlot == MealSlot.daytime) {
      return onlyVegetarian ? (ytu.lunchVegetarian ?? ytu.lunch) : ytu.lunch;
    }
    return onlyVegetarian ? (ytu.dinnerVegetarian ?? ytu.dinner) : ytu.dinner;
  }

  /// Seçili gün ve öğün için KYK menüsü.
  MealMenu? get kykMeal {
    final kyk = selectedMenu?.kykMenu;
    if (kyk == null) return null;
    return mealSlot == MealSlot.daytime ? kyk.breakfast : kyk.dinner;
  }

  List<String> get todayMatchedFavorites {
    final menu = selectedMenu;
    if (menu == null) return [];
    final allTodayItems = <String>[
      ...?menu.ytuMenu?.lunch?.items.map((e) => e.name),
      ...?menu.ytuMenu?.dinner?.items.map((e) => e.name),
      ...?menu.kykMenu?.breakfast?.items.map((e) => e.name),
      ...?menu.kykMenu?.dinner?.items.map((e) => e.name),
    ];
    return allTodayItems
        .where((name) => favoriteFoods.contains(name))
        .toSet()
        .toList();
  }

  MenuState copyWith({
    bool? isLoading,
    List<DailyMenuModel>? menus,
    int? selectedDayIndex,
    MenuSourceFilter? sourceFilter,
    MealSlot? mealSlot,
    Set<String>? favoriteFoods,
    bool? onlyVegetarian,
    String? errorMessage,
  }) {
    return MenuState(
      isLoading: isLoading ?? this.isLoading,
      menus: menus ?? this.menus,
      selectedDayIndex: selectedDayIndex ?? this.selectedDayIndex,
      sourceFilter: sourceFilter ?? this.sourceFilter,
      mealSlot: mealSlot ?? this.mealSlot,
      favoriteFoods: favoriteFoods ?? this.favoriteFoods,
      onlyVegetarian: onlyVegetarian ?? this.onlyVegetarian,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    menus,
    selectedDayIndex,
    sourceFilter,
    mealSlot,
    favoriteFoods,
    onlyVegetarian,
    errorMessage,
  ];
}
