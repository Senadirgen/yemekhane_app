import 'package:equatable/equatable.dart';
import '../data/models/daily_menu_model.dart';

enum MenuSourceFilter { all, ytu, kyk }
enum KykMealType { breakfast, dinner }

class MenuState extends Equatable {
  final bool isLoading;
  final List<DailyMenuModel> menus;
  final int selectedDayIndex;
  final MenuSourceFilter sourceFilter;
  final KykMealType kykMealType;
  final Set<String> favoriteFoods;
  final bool onlyVegetarian;
  final String? errorMessage;

  const MenuState({
    this.isLoading = false,
    this.menus = const [],
    this.selectedDayIndex = 0,
    this.sourceFilter = MenuSourceFilter.all,
    this.kykMealType = KykMealType.dinner,
    this.favoriteFoods = const {'Orman Kebabı', 'Sebzeli Tavuk Sote'},
    this.onlyVegetarian = false,
    this.errorMessage,
  });

  DailyMenuModel? get selectedMenu =>
      menus.isNotEmpty && selectedDayIndex < menus.length
          ? menus[selectedDayIndex]
          : null;

  List<String> get todayMatchedFavorites {
    final menu = selectedMenu;
    if (menu == null) return [];
    final allTodayItems = <String>[
      ...?menu.ytuMenu?.items.map((e) => e.name),
      ...?menu.kykMenu?.breakfast.map((e) => e.name),
      ...?menu.kykMenu?.dinner.map((e) => e.name),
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
    KykMealType? kykMealType,
    Set<String>? favoriteFoods,
    bool? onlyVegetarian,
    String? errorMessage,
  }) {
    return MenuState(
      isLoading: isLoading ?? this.isLoading,
      menus: menus ?? this.menus,
      selectedDayIndex: selectedDayIndex ?? this.selectedDayIndex,
      sourceFilter: sourceFilter ?? this.sourceFilter,
      kykMealType: kykMealType ?? this.kykMealType,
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
        kykMealType,
        favoriteFoods,
        onlyVegetarian,
        errorMessage,
      ];
}
