import 'package:flutter/material.dart';
import 'package:university_hall_system/features/home/presentation/views/widgets/home_view_body.dart';
import 'package:university_hall_system/widgets/header.dart';
import 'package:university_hall_system/widgets/sidebar.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: HomeViewBody());
  }
}
