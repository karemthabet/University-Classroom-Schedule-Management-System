import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/routers/routes_name.dart';
import 'package:whatsapp/features/all_halls_faculty_admin/presentation/views/widgets/all_halls_faculty_admin_body.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/widgets/create_schedule_body.dart';
import 'package:whatsapp/features/home/presentation/views/widgets/home_faculty_view_body.dart';
import 'package:whatsapp/features/request_hall/presentation/views/request_status_view.dart';
import 'package:whatsapp/features/request_hall/presentation/views/widgets/request_hall_body.dart';
import '../home/presentation/views/widgets/home_admin_view_body.dart';
import 'package:whatsapp/core/widgets/header.dart';
import 'package:flutter_svg/svg.dart';
import 'package:whatsapp/l10n/app_localizations.dart';
import 'package:whatsapp/my_app.dart';

class MainLayoutFacultyAdmin extends StatefulWidget {
  const MainLayoutFacultyAdmin({super.key});

  @override
  State<MainLayoutFacultyAdmin> createState() =>
      _MainLayoutUniversityAdminState();
}

class _MainLayoutUniversityAdminState extends State<MainLayoutFacultyAdmin> {
  int _currentIndex = 0;
  late Widget _currentBody;

  @override
  void initState() {
    super.initState();
    _updateBodyFromIndex(_currentIndex);
  }

  void _updateBodyFromIndex(int index) {
    setState(() {
      _currentIndex = index;

      switch (index) {
        case 0:
          _currentBody = HomeFacultyViewBody(
            onQuickAccessTap: _onQuickAccessTap,
          );
          break;
        case 1:
          _currentBody = const AllHallsFacultyAdminView();
          break;
        case 2:
          _currentBody = const CreateScheduleBody();
          break;
        // case 3:
        //   _currentBody = const SchedulesBody();
        //   break;
        case 4:
          _currentBody = const RequestHallBody();
          break;
        case 5:
          _currentBody = const RequestStausViewBody();
          break;
        default:
          _currentBody = HomeAdminViewBody(onQuickAccessTap: _onQuickAccessTap);
      }
    });
  }

  void _onItemSelected(int index) {
    _updateBodyFromIndex(index);
  }

  void _onQuickAccessTap(int index) {
    _updateBodyFromIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) {
        if (didPop) return;

        // If not on home screen, go to home
        if (_currentIndex != 0) {
          _updateBodyFromIndex(0);
        } else {
          // If already on home, show exit dialog
          _showExitDialog(context);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6F7),
        body: Row(
          children: [
            SidebarFacultyAdmin(
              currentIndex: _currentIndex,
              onItemSelected: _onItemSelected,
            ),
            Expanded(
              child: Column(
                children: [
                  Header(onMenuTap: () {}),
                  Expanded(child: _currentBody),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit App'),
        content: const Text('Do you want to exit the application?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Exit app (you might want to use SystemNavigator.pop() or exit(0))
            },
            child: const Text('Exit'),
          ),
        ],
      ),
    );
  }
}

class SidebarFacultyAdmin extends StatefulWidget {
  final int currentIndex;
  final Function(int) onItemSelected;
  final int requestCount;

  const SidebarFacultyAdmin({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
    this.requestCount = 0,
  });

  @override
  State<SidebarFacultyAdmin> createState() => _SidebarFacultyAdminState();
}

class _SidebarFacultyAdminState extends State<SidebarFacultyAdmin> {
  late List<SidebarItem> _items;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Initialize items with localization
    _items = [
      SidebarItem(
        icon: Icons.home,
        title: AppLocalizations.of(context)!.home,
        route: Routes.home,
        index: 0,
      ),
      SidebarItem(
        icon: Icons.apartment,
        title: AppLocalizations.of(context)!.allHalls,
        route: '/Halls',
        index: 1,
      ),
      SidebarItem(
        icon: Icons.calendar_today,
        title: AppLocalizations.of(context)!.createSchedule,
        route: '/create schedule',
        index: 2,
      ),
      // SidebarItem(
      //   icon: Icons.calendar_today,
      //   title: 'Schedules',
      //   route: '/schedules',
      //   index: 3,
      // ),
      SidebarItem(
        icon: Icons.request_page,
        title: AppLocalizations.of(context)!.requestHall,
        route: '/requests',
        index: 4,
      ),
      SidebarItem(
        icon: Icons.request_page_outlined,
        title: AppLocalizations.of(context)!.requestStatuse,
        route: '/request status',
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
        width: 180.w,
        height: MediaQuery.of(context).size.height,
        color: const Color(0xFF28658F),
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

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

          // =========================================================================
          80.h.ph,

          // Menu items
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
          // =================================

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

  // Sidebar item widget
  Widget _buildSidebarItem(SidebarItem item) {
    final isSelected = widget.currentIndex == item.index;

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
            Icon(
              item.icon,
              color: isSelected
                  ? const Color(0xFFF5F6F7)
                  : const Color(0xFFCCD6E0),
              size: 22.sp,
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
          ],
        ),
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
