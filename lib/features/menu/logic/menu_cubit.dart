import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/mock_menu_repository.dart';
import 'menu_state.dart';

class MenuCubit extends Cubit<MenuState> {
  final MockMenuRepository _repository;

  MenuCubit(this._repository) : super(const MenuState()) {
    final initialMeal = DateTime.now().hour < 11
        ? KykMealType.breakfast
        : KykMealType.dinner;
    emit(state.copyWith(kykMealType: initialMeal));
  }

  Future<void> loadMenus() async {
    emit(state.copyWith(isLoading: true));
    try {
      final menus = await _repository.getWeeklyMenus();
      emit(state.copyWith(isLoading: false, menus: menus));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Menüler yüklenirken bir hata oluştu.',
      ));
    }
  }

  void selectDay(int index) => emit(state.copyWith(selectedDayIndex: index));

  void selectSource(MenuSourceFilter filter) =>
      emit(state.copyWith(sourceFilter: filter));

  void selectKykMeal(KykMealType mealType) =>
      emit(state.copyWith(kykMealType: mealType));

  void toggleVegetarianFilter() =>
      emit(state.copyWith(onlyVegetarian: !state.onlyVegetarian));

  void toggleFavorite(String foodName) {
    final updated = Set<String>.from(state.favoriteFoods);
    if (updated.contains(foodName)) {
      updated.remove(foodName);
    } else {
      updated.add(foodName);
    }
    emit(state.copyWith(favoriteFoods: updated));
  }
}
