import 'package:flutter/material.dart';
import 'package:university_hall_system/features/home/presentation/views/widgets/home_view_body.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});
  void handleQuickAccess(int index) {}

  @override
  Widget build(BuildContext context) {
    return HomeViewBody(onQuickAccessTap: (index) {});
  }
}
