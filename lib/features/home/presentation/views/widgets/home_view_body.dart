import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:university_hall_system/widgets/header.dart';
import 'package:university_hall_system/widgets/sidebar.dart';
import 'package:university_hall_system/features/home/presentation/views/widgets/custom_card.dart';

class HomeViewBody extends StatefulWidget {
  const HomeViewBody({super.key});

  @override
  State<HomeViewBody> createState() => _HomeViewBodyState();
}

class _HomeViewBodyState extends State<HomeViewBody> {
  int _currentIndex = 0;

  void _onItemSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F7),
      body: Row(
        children: [
          Sidebar(currentIndex: _currentIndex, onItemSelected: _onItemSelected),

          Expanded(
            child: Column(
              children: [
                // Header
                Header(onMenuTap: () {}),

                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        left: 24,
                        top: 50,
                        bottom: 40,
                        right: 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            height: 340,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xff12527F),

                                  Color(0xff12527F),
                                  Color(0xFF28658F),
                                  Color(0xFF12527f),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                stops: [0.0, 0.4, 0.7, 1.0],
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x40000000),
                                  blurRadius: 4,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                // Logo
                                Positioned(
                                  top: 40,
                                  left: 60,
                                  child: Row(
                                    children: [
                                      Image.asset(
                                        'assets/images/logo.png',
                                        width: 50,
                                        height: 50,
                                        fit: BoxFit.contain,
                                      ),
                                      const SizedBox(width: 16),

                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "جامعة 6 أكتوبر",
                                            style: GoogleFonts.cairo(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFFF5F6F7),
                                              height: 1.2,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            "OCTOBER 6 UNIVERSITY",
                                            style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(0xFFF5F6F7),
                                              height: 1.0,
                                              letterSpacing: 1.2,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                Positioned(
                                  top: 120,
                                  left: 60,
                                  right: 60,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "University Hall Management System",
                                        style: GoogleFonts.poppins(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFFF5F6F7),
                                          height: 1.3,
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      SizedBox(
                                        width: 600,
                                        child: Text(
                                          "Welcome to the university administration portal. Manage faculties, halls and requests efficiently.",
                                          style: GoogleFonts.poppins(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w400,
                                            color: const Color(
                                              0xFFF5F6F7,
                                            ).withOpacity(0.9),
                                            height: 1.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 96),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Quick
                                Padding(
                                  padding: const EdgeInsets.only(
                                    left: 8,
                                    bottom: 24,
                                  ),
                                  child: Text(
                                    "Quick Access",
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 24,
                                      color: const Color(0xFF061023),
                                      height: 1.0,
                                    ),
                                  ),
                                ),

                                SizedBox(
                                  height: 200,
                                  child: Row(
                                    children: [
                                      CustomCard(
                                        title: "All Faculties",
                                        description:
                                            "View all faculties and their halls",
                                        icon: Icons.account_balance,
                                        iconColor: const Color(0xFF155DFC),
                                        onTap: () {
                                          print('All Faculties tapped');
                                        },
                                      ),
                                      CustomCard(
                                        title: "All Halls",
                                        description: "Manage university halls",
                                        icon: Icons.meeting_room,
                                        iconColor: const Color(0xFF50C878),
                                        onTap: () {
                                          print('All Halls tapped');
                                        },
                                      ),
                                      CustomCard(
                                        title: "Faculty Admins",
                                        description:
                                            "Manage faculty admin accounts",
                                        icon: Icons.admin_panel_settings,
                                        iconColor: const Color(0xFFB370D4),
                                        onTap: () {
                                          print('Faculty Admins tapped');
                                        },
                                      ),
                                      CustomCard(
                                        title: "Requests",
                                        description:
                                            "Manage faculty admin accounts",
                                        icon: Icons.list_alt,
                                        iconColor: const Color(0xFFFF9F66),
                                        onTap: () {
                                          print('Requests tapped');
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
