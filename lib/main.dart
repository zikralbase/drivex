import 'package:material_ui/material_ui.dart';
import 'package:drivex/core/router/app_router.dart';
import 'package:drivex/core/theme/app_theme.dart';
import 'package:drivex/core/theme/theme_controller.dart';

void main() {
  runApp(const DriveXApp());
}

class DriveXApp extends StatelessWidget {
  const DriveXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.mode,
      builder: (context, mode, _) {
        return MaterialApp.router(
          title: 'DriveX',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: mode,
          routerConfig: appRouter,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [Locale('en')],
        );
      },
    );
  }
}