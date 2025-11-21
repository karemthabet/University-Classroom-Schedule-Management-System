import 'package:flutter/material.dart';
import 'package:whatsapp/features/home/presentation/views/widgets/home_admin_view_body.dart';

class HomeAdminView extends StatelessWidget {
  const HomeAdminView({super.key});
  void handleQuickAccess(int index) {}

  @override
  Widget build(BuildContext context) {
    return HomeAdminViewBody(onQuickAccessTap: (index) {});
  }
}
