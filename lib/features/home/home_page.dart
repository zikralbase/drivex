import 'package:flutter/material.dart';
import 'package:drivex/core/widgets/empty_state.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: EmptyState(
        emoji: '🏠',
        title: 'Home',
        message: 'Featured vehicles and quick search will appear here.',
      ),
    );
  }
}