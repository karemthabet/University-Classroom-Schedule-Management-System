import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/routers/routes_name.dart';
import 'package:flutter_svg/svg.dart';
import 'package:whatsapp/l10n/app_localizations.dart';
import 'package:whatsapp/my_app.dart';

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
  void initState() {
    super.initState();
  }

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

  void _changeLanguage(Locale newLocale) {
    MyApp.setLocale(context, newLocale);
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.selectLanguage),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(AppLocalizations.of(context)!.english),
                onTap: () {
                  _changeLanguage(const Locale('en'));
                  Navigator.pop(dialogContext);
                },
              ),
              ListTile(
                title: Text(AppLocalizations.of(context)!.arabic),
                onTap: () {
                  _changeLanguage(const Locale('ar'));
                  Navigator.pop(dialogContext);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_items == null) {
      return Container(
        width: 180,
        height: MediaQuery.of(context).size.height,
        color: const Color(0xFF28658F),
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    final isArabic = AppLocalizations.of(context)?.localeName == 'ar';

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

          Container(
            width: 160.w,
            height: 40.h,
            margin: EdgeInsets.only(bottom: 16.h),
            child: TextButton(
              onPressed: _showLanguageDialog,
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.language,
                    size: 22.w,
                    color: const Color.fromARGB(185, 255, 255, 255),
                  ),
                  8.w.pw,
                  Text(
                    AppLocalizations.of(context)!.language,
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
