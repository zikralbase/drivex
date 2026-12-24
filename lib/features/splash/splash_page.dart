import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:drivex/core/router/app_routes.dart';
import 'package:drivex/features/auth/data/auth_service.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      // Only navigate if a GoRouter is present (it's absent in isolated widget tests).
      if (GoRouter.maybeOf(context) == null) return;
      context.go(
        AuthService.isLoggedIn ? AppRoutes.home : AppRoutes.login,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🚗', style: TextStyle(fontSize: 72)),
            SizedBox(height: 16),
            Text(
              'DriveX',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}