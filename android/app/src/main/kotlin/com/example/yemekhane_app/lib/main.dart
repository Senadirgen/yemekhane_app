import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/menu/data/repositories/mock_menu_repository.dart';
import 'features/menu/logic/menu_cubit.dart';
import 'features/menu/presentation/pages/home_page.dart';

void main() {
  runApp(const YtuKykMenuApp());
}

class YtuKykMenuApp extends StatelessWidget {
  const YtuKykMenuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MenuCubit(MockMenuRepository())..loadMenus(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'YTÜ & KYK Menü',
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFF1E3A8A),
        ),
        home: const HomePage(),
      ),
    );
  }
}