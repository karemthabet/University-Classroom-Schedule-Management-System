import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/routers/routes_name.dart';
import 'package:flutter_svg/svg.dart';
import 'package:whatsapp/core/widgets/custom_language_switcher.dart';
import 'package:whatsapp/l10n/app_localizations.dart';


class FacultySidebar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onItemSelected;

  const FacultySidebar({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
  });

  @override
  State<FacultySidebar> createState() => _FacultySidebarState();
}

class _FacultySidebarState extends State<FacultySidebar> {
  late List<SidebarItem> _items;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _items = [
      SidebarItem(
        icon: Icons.home,
        title: AppLocalizations.of(context)!.home,
        index: 0,
      ),
      SidebarItem(
        icon: Icons.meeting_room,
        title: AppLocalizations.of(context)!.allHalls,
        index: 1,
      ),
      SidebarItem(
        icon: Icons.schedule,
        title: AppLocalizations.of(context)!.createSchedule,
        index: 2,
      ),
      SidebarItem(
        icon: Icons.calendar_today,
        title: AppLocalizations.of(context)!.schedules,
        index: 3,
      ),
      SidebarItem(
        icon: Icons.send,
        title: AppLocalizations.of(context)!.requestHall,
        index: 4,
      ),
      SidebarItem(
        icon: Icons.document_scanner,
        title: AppLocalizations.of(context)!.requestStatuse,
        index: 5,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = AppLocalizations.of(context)?.localeName == 'ar';

    return Container(
      width: 180,
      height: MediaQuery.of(context).size.height,
      color: const Color(0xFF28658F),
      child: Column(
        children: [
          Container(
            width: 140,
            height: 130,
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
                  isArabic ? 'جامعة 6 أكتوبر' : 'October 6 University',
                  style: isArabic
                      ? GoogleFonts.cairo(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          color: const Color(0xFFF5F6F7),
                        )
                      : GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          color: const Color(0xFFF5F6F7),
                        ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Menu items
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

          // Custom Language Switcher
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: CustomLanguageSwitcher(),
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
                    AppLocalizations.of(context)!.logOut,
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

  Widget _buildSidebarItem(SidebarItem item) {
    final isSelected = widget.currentIndex == item.index;

    return Container(
      width: 160.w,
      height: 48.h,
      margin: EdgeInsets.only(bottom: 6.h),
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
            Icon(
              item.icon,
              color: isSelected
                  ? const Color(0xFFF5F6F7)
                  : const Color(0xFFCCD6E0),
              size: 22.sp,
            ),
            SizedBox(width: 8.w),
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
          ],
        ),
      ),
    );
  }
}

class SidebarItem {
  final IconData icon;
  final String title;
  final int index;

  SidebarItem({required this.icon, required this.title, required this.index});
}
