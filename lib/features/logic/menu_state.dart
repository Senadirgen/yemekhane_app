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
  final bool onlyVegetarian;
  final String? errorMessage;

  const MenuState({
    this.isLoading = false,
    this.menus = const [],
    this.selectedDayIndex = 0,
    this.sourceFilter = MenuSourceFilter.all,
    this.kykMealType = KykMealType.dinner,
    this.onlyVegetarian = false,
    this.errorMessage,
  });

  DailyMenuModel? get selectedMenu =>
      menus.isNotEmpty && selectedDayIndex < menus.length
          ? menus[selectedDayIndex]
          : null;

  MenuState copyWith({
    bool? isLoading,
    List<DailyMenuModel>? menus,
    int? selectedDayIndex,
    MenuSourceFilter? sourceFilter,
    KykMealType? kykMealType,
    bool? onlyVegetarian,
    String? errorMessage,
  }) {
    return MenuState(
      isLoading: isLoading ?? this.isLoading,
      menus: menus ?? this.menus,
      selectedDayIndex: selectedDayIndex ?? this.selectedDayIndex,
      sourceFilter: sourceFilter ?? this.sourceFilter,
      kykMealType: kykMealType ?? this.kykMealType,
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
        onlyVegetarian,
        errorMessage,
      ];
}