import 'package:equatable/equatable.dart';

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
  final List<String> items;
  final int totalCalories;

  const YtuMenu({
    required this.items,
    required this.totalCalories,
  });

  @override
  List<Object?> get props => [items, totalCalories];
}

class KykMenu extends Equatable {
  final List<String> breakfast;
  final List<String> dinner;

  const KykMenu({
    required this.breakfast,
    required this.dinner,
  });

  @override
  List<Object?> get props => [breakfast, dinner];
}