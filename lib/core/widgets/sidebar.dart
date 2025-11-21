import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/helper/extensions.dart';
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
    SidebarItem(
      iconUrl: 'assets/icons/home.svg',
      title: 'Home',
      route: Routes.home,
      index: 0,
    ),
    SidebarItem(
      iconUrl: 'assets/icons/faculty.svg',
      title: 'All Faculties',
      route: '/faculties',
      index: 1,
    ),
    SidebarItem(
      iconUrl: 'assets/icons/type.svg',
      title: 'All Halls',
      route: '/halls',
      index: 2,
    ),
    SidebarItem(
      iconUrl: 'assets/icons/user-group.svg',
      title: 'Faculty Admins',
      route: Routes.universityAdmin,
      index: 3,
    ),
    SidebarItem(
      iconUrl: 'assets/icons/document-chart-bar.svg',
      title: 'Requests',
      route: '/requests',
      index: 4,
    ),
    SidebarItem(
      iconUrl: 'assets/icons/Dashboard.svg',
      title: 'Dashboard',
      route: '/dashboard',
      index: 5,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180.w,
      height: MediaQuery.of(context).size.height,
      color: const Color(0xFF28658F),
      child: Column(
        children: [
          Container(
            width: 140.w,
            height: 110.h,
            margin: EdgeInsets.only(top: 48.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  height: 50.h,
                  width: 50.h,
                  fit: BoxFit.contain,
                ),
                8.h.ph,
                Text(
                  'جامعة 6 أكتوبر',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w500,
                    fontSize: 14.sp,
                    color: const Color(0xFFF5F6F7),
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  'OCTOBER 6 UNIVERSITY',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    fontSize: 10.sp,
                    color: const Color(0xFFF5F6F7),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          80.h.ph,
          Expanded(
            child: SizedBox(
              width: 160.w,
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
          // Log out Button
          Container(
            width: 160.w,
            height: 40.h,
            margin: EdgeInsets.only(bottom: 30.h),
            child: TextButton(
              onPressed: () async {
                await SecureStorageService.deleteAccessToken();
                await GetStoragePrefs.deleteRole();
                Navigator.pushReplacementNamed(context, Routes.login);
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/icons/logout.svg',
                    height: 18.w,
                    width: 18.w,
                  ),
                  8.w.pw,
                  Text(
                    'Log out',
                    style: GoogleFonts.rethinkSans(
                      fontWeight: FontWeight.w500,
                      fontSize: 13.sp,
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

  // Sidebar item widget
  Widget _buildSidebarItem(SidebarItem item) {
    final isSelected = widget.currentIndex == item.index;
    // Check if this is the Requests item and has pending requests
    final hasNotifications = item.index == 4 && widget.requestCount > 0;

    return Container(
      width: 160.w,
      height: 48.h,
      margin: EdgeInsets.only(bottom: 24.h),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF12527F) : Colors.transparent,
        borderRadius: BorderRadius.circular(8.r),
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
      child: TextButton(
        onPressed: () {
          widget.onItemSelected(item.index);
        },
        style: TextButton.styleFrom(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        child: Row(
          children: [
            SvgPicture.asset(
              item.iconUrl,
              colorFilter: ColorFilter.mode(
                isSelected ? const Color(0xFFF5F6F7) : const Color(0xFFCCD6E0),
                BlendMode.srcIn,
              ),
              height: 22.w,
              width: 22.w,
            ),
            8.w.pw,
            Expanded(
              child: Text(
                item.title,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w500,
                  fontSize: 14.sp,
                  color: isSelected
                      ? const Color(0xFFF5F6F7)
                      : const Color(0xFFCCD6E0),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Notification badge - only for Requests item (index 4)
            if (hasNotifications)
              Stack(
                children: [
                  // Empty container to maintain space in the row
                  const SizedBox(width: 16, height: 16),
                  // Positioned badge
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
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
          ],
        ),
      ),
    );
  }
}

class SidebarItem {
  final String iconUrl;
  final String title;
  final String route;
  final int index;

  SidebarItem({
    required this.iconUrl,
    required this.title,
    required this.route,
    required this.index,
  });
}
