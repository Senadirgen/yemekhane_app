import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/menu_cubit.dart';
import '../../logic/menu_state.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('YTÜ & KYK Menü', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: false,
      ),
      body: BlocBuilder<MenuCubit, MenuState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.errorMessage != null) {
            return Center(child: Text(state.errorMessage!));
          }

          final currentMenu = state.selectedMenu;
          if (currentMenu == null) {
            return const Center(child: Text('Menü verisi bulunamadı.'));
          }

          return Column(
            children: [
              // 1. Tarih Seçici Şerit
              SizedBox(
                height: 68,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: state.menus.length,
                  itemBuilder: (context, index) {
                    final date = state.menus[index].date;
                    final isSelected = index == state.selectedDayIndex;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('${date.day}/${date.month}'),
                        selected: isSelected,
                        onSelected: (_) => context.read<MenuCubit>().selectDay(index),
                      ),
                    );
                  },
                ),
              ),

              // 2. Kurum Filtresi (Tümü / YTÜ / KYK)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: SegmentedButton<MenuSourceFilter>(
                  segments: const [
                    ButtonSegment(value: MenuSourceFilter.all, label: Text('Tümü')),
                    ButtonSegment(value: MenuSourceFilter.ytu, label: Text('YTÜ')),
                    ButtonSegment(value: MenuSourceFilter.kyk, label: Text('KYK')),
                  ],
                  selected: {state.sourceFilter},
                  onSelectionChanged: (selection) =>
                      context.read<MenuCubit>().selectSource(selection.first),
                ),
              ),

              const SizedBox(height: 8),

              // 3. Menü Kartları Listesi
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (state.sourceFilter != MenuSourceFilter.kyk &&
                        currentMenu.ytuMenu != null)
                      _MenuCard(
                        title: 'YTÜ Yemekhane',
                        badgeText: '${currentMenu.ytuMenu!.totalCalories} kcal',
                        accentColor: const Color(0xFF1E3A8A),
                        items: currentMenu.ytuMenu!.items,
                      ),
                    if (state.sourceFilter == MenuSourceFilter.all)
                      const SizedBox(height: 16),
                    if (state.sourceFilter != MenuSourceFilter.ytu &&
                        currentMenu.kykMenu != null)
                      _MenuCard(
                        title: 'KYK Yurt Menüsü',
                        accentColor: const Color(0xFFB91C1C),
                        items: state.kykMealType == KykMealType.breakfast
                            ? currentMenu.kykMenu!.breakfast
                            : currentMenu.kykMenu!.dinner,
                        headerTrailing: SegmentedButton<KykMealType>(
                          style: const ButtonStyle(
                            visualDensity: VisualDensity.compact,
                          ),
                          segments: const [
                            ButtonSegment(
                                value: KykMealType.breakfast, label: Text('Sabah')),
                            ButtonSegment(
                                value: KykMealType.dinner, label: Text('Akşam')),
                          ],
                          selected: {state.kykMealType},
                          onSelectionChanged: (val) =>
                              context.read<MenuCubit>().selectKykMeal(val.first),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final String title;
  final String? badgeText;
  final Color accentColor;
  final List<String> items;
  final Widget? headerTrailing;

  const _MenuCard({
    required this.title,
    this.badgeText,
    required this.accentColor,
    required this.items,
    this.headerTrailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 20,
                      decoration: BoxDecoration(
                        color: accentColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                if (badgeText != null)
                  Chip(
                    label: Text(badgeText!, style: const TextStyle(fontSize: 12)),
                    visualDensity: VisualDensity.compact,
                  ),
                if (headerTrailing != null) headerTrailing!,
              ],
            ),
            const Divider(height: 24),
            ...items.map(
              (food) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Icon(Icons.restaurant_menu, size: 16, color: accentColor),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(food, style: const TextStyle(fontSize: 15)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}