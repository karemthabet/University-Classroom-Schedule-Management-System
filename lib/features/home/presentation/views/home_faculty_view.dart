import 'package:flutter/material.dart';
import 'package:whatsapp/features/home/presentation/views/widgets/home_faculty_view_body.dart';

class HomeFacultyView extends StatelessWidget {
  const HomeFacultyView({super.key});
  void handleQuickAccess(int index) {}

  @override
  Widget build(BuildContext context) {
    return HomeFacultyViewBody(onQuickAccessTap: (index) {});
  }
}
