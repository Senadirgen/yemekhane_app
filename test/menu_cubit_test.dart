import 'package:flutter_test/flutter_test.dart';
import 'package:yemekhane_app/features/menu/data/models/daily_menu_model.dart';
import 'package:yemekhane_app/features/menu/data/repositories/menu_repository.dart';
import 'package:yemekhane_app/features/menu/logic/menu_cubit.dart';
import 'package:yemekhane_app/features/menu/logic/menu_state.dart';

class _FakeRepository implements MenuRepository {
  final Map<int, List<DailyMenuModel>> byMonth;
  _FakeRepository(this.byMonth);

  @override
  Future<List<DailyMenuModel>> getMonthMenus(DateTime month) async =>
      byMonth[month.month] ?? [];
}

class _FailingRepository implements MenuRepository {
  @override
  Future<List<DailyMenuModel>> getMonthMenus(DateTime month) =>
      Future.error(Exception('ağ yok'));
}

DailyMenuModel _day(int month, int day) => DailyMenuModel(
  date: DateTime(2026, month, day),
  kykMenu: const KykMenu(
    breakfast: MealMenu([
      FoodItem(name: 'Yumurta', category: FoodCategory.mainDish),
    ]),
    dinner: MealMenu([
      FoodItem(name: 'Tavuk Sote', category: FoodCategory.mainDish),
    ]),
  ),
);

void main() {
  test('bugünden önceki günleri atar ve gelecek ayı ekler', () async {
    final repo = _FakeRepository({
      11: [_day(11, 28), _day(11, 29), _day(11, 30)],
      12: [_day(12, 1)],
    });
    final cubit = MenuCubit(repo, now: () => DateTime(2026, 11, 29, 18));
    await cubit.loadMenus();

    expect(cubit.state.menus.map((m) => m.date.day), [29, 30, 1]);
    expect(cubit.state.selectedDayIndex, 0);
  });

  test('saat 14:30 öncesi gündüz öğünlerini seçer', () {
    final cubit = MenuCubit(
      _FakeRepository({}),
      now: () => DateTime(2026, 12, 1, 9),
    );
    expect(cubit.state.mealSlot, MealSlot.daytime);
  });

  test('akşam seçiliyken KYK akşam menüsünü döner', () async {
    final cubit = MenuCubit(
      _FakeRepository({
        12: [_day(12, 1)],
      }),
      now: () => DateTime(2026, 12, 1, 18),
    );
    await cubit.loadMenus();
    expect(cubit.state.kykMeal!.items.single.name, 'Tavuk Sote');
    cubit.selectMealSlot(MealSlot.daytime);
    expect(cubit.state.kykMeal!.items.single.name, 'Yumurta');
  });

  test('veri alınamazsa hata mesajı gösterir', () async {
    final cubit = MenuCubit(
      _FailingRepository(),
      now: () => DateTime(2026, 12, 1),
    );
    await cubit.loadMenus();
    expect(cubit.state.errorMessage, isNotNull);
    expect(cubit.state.isLoading, isFalse);
  });
}
