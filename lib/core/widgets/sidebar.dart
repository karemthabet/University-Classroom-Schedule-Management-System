import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../utils/routers/routes_name.dart';

class Sidebar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onItemSelected;
  final int requestCount; // Add request count parameter

  const Sidebar({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
    this.requestCount = 0, // Default to 0
  });

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  final List<SidebarItem> _items = [
    SidebarItem(icon: Icons.home, title: 'Home', route: Routes.home, index: 0),
    SidebarItem(
      icon: Icons.school,
      title: 'All Faculties',
      route: '/faculties',
      index: 1,
    ),
    SidebarItem(
      icon: Icons.apartment,
      title: 'All Halls',
      route: '/halls',
      index: 2,
    ),
    SidebarItem(
      icon: Icons.admin_panel_settings,
      title: 'Faculty Admins',
      route: Routes.facultyadmin,
      index: 3,
    ),
    SidebarItem(
      icon: Icons.request_page,
      title: 'Requests',
      route: '/requests',
      index: 4,
    ),
    SidebarItem(
      icon: Icons.dashboard,
      title: 'Dashboard',
      route: '/dashboard',
      index: 5,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      height: MediaQuery.of(context).size.height,
      color: const Color(0xFF28658F),
      child: Column(
        children: [
          Container(
            width: 140,
            height: 100,
            margin: const EdgeInsets.only(top: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  height: 50,
                  width: 50,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 8),
                Text(
                  'جامعة 6 أكتوبر',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: const Color(0xFFF5F6F7),
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  'OCTOBER 6 UNIVERSITY',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    fontSize: 10,
                    color: const Color(0xFFF5F6F7),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: SizedBox(
              width: 160,
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return _buildSidebarItem(item);
                },
              ),
            ),
          ),

          Container(
            width: 160,
            height: 40,
            margin: const EdgeInsets.only(bottom: 30),
            child: TextButton(
              onPressed: () {
                Navigator.pushNamed(context, Routes.login);
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.logout, color: Color(0xFFCCD6E0), size: 18),
                  const SizedBox(width: 6),
                  Text(
                    'Log out',
                    style: GoogleFonts.rethinkSans(
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                      color: const Color(0xFFCCD6E0),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(SidebarItem item) {
    final isSelected = widget.currentIndex == item.index;
    // Check if this is the Requests item and has pending requests
    final hasNotifications = item.index == 4 && widget.requestCount > 0;

    return Container(
      width: 160,
      height: 48,
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF12527F) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Stack(
        children: [
          TextButton(
            onPressed: () {
              widget.onItemSelected(item.index);
            },
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  color: isSelected
                      ? const Color(0xFFF5F6F7)
                      : const Color(0xFFCCD6E0),
                  size: 22,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.title,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: isSelected
                          ? const Color(0xFFF5F6F7)
                          : const Color(0xFFCCD6E0),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          // Notification badge - only for Requests item (index 4)
          if (hasNotifications)
            Positioned(
              right: 6,
              top: 6,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                child: Text(
                  widget.requestCount > 99
                      ? '99+'
                      : widget.requestCount.toString(),
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class SidebarItem {
  final IconData icon;
  final String title;
  final String route;
  final int index;

  SidebarItem({
    required this.icon,
    required this.title,
    required this.route,
    required this.index,
  });
}
