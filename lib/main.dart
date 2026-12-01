import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/config/app_config.dart';
import 'features/menu/data/repositories/mock_menu_repository.dart';
import 'features/menu/data/repositories/remote_menu_repository.dart';
import 'features/menu/logic/menu_cubit.dart';
import 'features/menu/presentation/pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR');
  runApp(const YtuKykMenuApp());
}

class YtuKykMenuApp extends StatelessWidget {
  const YtuKykMenuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(
          create: (_) => MenuCubit(
            AppConfig.useMockData
                ? MockMenuRepository()
                : RemoteMenuRepository(),
          )..loadMenus(),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Kampüs Sofra',
            themeMode: themeMode,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: const HomePage(),
          );
        },
      ),
    );
  }
}
