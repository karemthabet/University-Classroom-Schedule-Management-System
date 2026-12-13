import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/constants/api_constants.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/core/utils/routers/routes_name.dart';
import 'package:whatsapp/features/all_halls_faculty_admin/presentation/views/widgets/all_halls_faculty_admin_body.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/create_schedule_view.dart';
import 'package:whatsapp/features/home/presentation/views/widgets/home_faculty_view_body.dart';
import 'package:whatsapp/features/request_hall/presentation/views/request_status_view.dart';
import 'package:whatsapp/features/request_hall/presentation/views/request_hall_view.dart';
import 'package:whatsapp/features/request_hall/presentation/views/exam_request_hall_view.dart';
import 'package:whatsapp/features/request_hall/presentation/views/widgets/exam_request_status_view_body.dart';
import '../home/presentation/views/widgets/home_admin_view_body.dart';


import 'package:whatsapp/features/staff_schedules/presentation/views/staff_schedules_view.dart';
import 'package:whatsapp/core/widgets/header.dart';
import 'package:flutter_svg/svg.dart';
import 'package:whatsapp/core/widgets/custom_language_switcher.dart';
import 'package:whatsapp/l10n/app_localizations.dart';
import 'package:whatsapp/features/faculty_management/presentation/views/faculty_structure_view.dart';
import 'package:whatsapp/features/faculty_management/presentation/views/faculty_resources_view.dart';
import 'package:whatsapp/features/faculty_management/data/models/faculty_structure_models.dart';
import 'package:whatsapp/features/staff_schedules/presentation/views/doctor_schedule_view.dart';
import 'package:whatsapp/features/level_schedules/presentation/views/level_schedules_view.dart';


class MainLayoutFacultyAdmin extends StatefulWidget {
  const MainLayoutFacultyAdmin({super.key});

  @override
  State<MainLayoutFacultyAdmin> createState() =>
      _MainLayoutUniversityAdminState();
}

class _MainLayoutUniversityAdminState extends State<MainLayoutFacultyAdmin> {
  int _currentIndex = 0;
  bool _isSidebarVisible = true;
  late Widget _currentBody;
  String? _initialStaffSearchQuery;
  late String _mode;

  @override
  void initState() {
    super.initState();
    _mode = GetStoragePrefs.read<String>(AppConstants.facultyMode) ?? AppConstants.studyMode;
    _updateBodyFromIndex(_currentIndex);
  }

  void _updateBodyFromIndex(int index) {
    setState(() {
      _currentIndex = index;
      if (_mode == AppConstants.studyMode) {
        switch (index) {
          case 0: _currentBody = HomeFacultyViewBody(onQuickAccessTap: _onQuickAccessTap); break;
          case 1: _currentBody = const AllHallsFacultyAdminView(); break;
          case 2: _currentBody = const CreateScheduleView(); break;
          case 3: _currentBody = const LevelSchedulesView(); break;
          case 4:
            _currentBody = StaffSchedulesView(initialSearchQuery: _initialStaffSearchQuery);
            _initialStaffSearchQuery = null;
            break;
          case 5: _currentBody = const RequestHallView(); break;
          case 6: _currentBody = const RequestStausViewBody(); break;
          case 7: _currentBody = const FacultyStructureView(); break;
          case 8:
            _currentBody = FacultyResourcesView(
              onDoctorTap: (doctor) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DoctorScheduleView(
                      instructorId: doctor.id,
                      instructorName: doctor.name,
                    ),
                  ),
                );
              },
            );
            break;
          default: _currentBody = HomeAdminViewBody(onQuickAccessTap: _onQuickAccessTap);
        }
      } else {
        // Exam Mode
        switch (index) {
          case 0: _currentBody = HomeFacultyViewBody(onQuickAccessTap: _onQuickAccessTap); break;
          case 1: _currentBody = const AllHallsFacultyAdminView(); break;
          case 2: _currentBody = const CreateScheduleView(); break;
          case 3: _currentBody = LevelSchedulesView(reservationType: 3, title: AppLocalizations.of(context)!.midtermSchedule); break;
          case 4: _currentBody = LevelSchedulesView(reservationType: 4, title: AppLocalizations.of(context)!.finalSchedule); break;
          case 5: _currentBody = const ExamRequestHallView(); break;
          case 6: _currentBody = const ExamRequestStatusViewBody(); break;

          default: _currentBody = HomeAdminViewBody(onQuickAccessTap: _onQuickAccessTap);
        }
      }
    });
  }

  Widget _buildPlaceholderView(String title) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_today, size: 64, color: const Color(0xFF28658F).withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF28658F),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.comingSoon,
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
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

        if (_currentIndex != 0) {
          _updateBodyFromIndex(0);
        } else {
          _showExitDialog(context);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6F7),
        body: Row(
          children: [
            if (_isSidebarVisible)
              SidebarFacultyAdmin(
                currentIndex: _currentIndex,
                onItemSelected: _onItemSelected,
              ),
            Expanded(
              child: Column(
                children: [
                   Header(
                    onMenuTap: () {
                      setState(() => _isSidebarVisible = !_isSidebarVisible);
                    },
                    isMenuOpen: _isSidebarVisible,
                  ),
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
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.exitApp),
        content: Text(l10n.doYouWantToExitTheApplication),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text(l10n.exit),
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
  void didChangeDependencies() {
    super.didChangeDependencies();
    final mode = GetStoragePrefs.read<String>(AppConstants.facultyMode) ?? AppConstants.studyMode;
    
    if (mode == AppConstants.studyMode) {
      _items = [
        SidebarItem(icon: Icons.home, title: AppLocalizations.of(context)!.home, route: Routes.home, index: 0),
        SidebarItem(icon: Icons.apartment, title: AppLocalizations.of(context)!.allHalls, route: '/Halls', index: 1),
        SidebarItem(icon: Icons.calendar_today, title: AppLocalizations.of(context)!.createSchedule, route: '/create schedule', index: 2),
        SidebarItem(icon: Icons.layers, title: AppLocalizations.of(context)!.levelSchedules, route: '/levels', index: 3),
        SidebarItem(icon: Icons.people_alt, title: AppLocalizations.of(context)!.staffSchedules, route: '/staff', index: 4),
        SidebarItem(icon: Icons.message, title: AppLocalizations.of(context)!.requestHall, route: '/requests', index: 5),
        SidebarItem(icon: Icons.assignment, title: AppLocalizations.of(context)!.requestStatuse, route: '/request status', index: 6),
        SidebarItem(icon: Icons.account_tree, title: AppLocalizations.of(context)!.facultyStructure, route: '/structure', index: 7),
        SidebarItem(icon: Icons.people_alt, title: AppLocalizations.of(context)!.facultyResources, route: '/resources', index: 8),
      ];
    } else {
      _items = [
        SidebarItem(icon: Icons.home, title: AppLocalizations.of(context)!.home, route: Routes.home, index: 0),
        SidebarItem(icon: Icons.apartment, title: AppLocalizations.of(context)!.allHalls, route: '/Halls', index: 1),
        SidebarItem(icon: Icons.calendar_today, title: AppLocalizations.of(context)!.createSchedule, route: '/create schedule', index: 2),
        SidebarItem(icon: Icons.assignment_turned_in_rounded, title: AppLocalizations.of(context)!.midtermSchedule, route: '/midterm', index: 3),
        SidebarItem(icon: Icons.task_rounded, title: AppLocalizations.of(context)!.finalSchedule, route: '/final', index: 4),
        SidebarItem(icon: Icons.message, title: AppLocalizations.of(context)!.requestHall, route: '/requests', index: 5),
        SidebarItem(icon: Icons.assignment, title: AppLocalizations.of(context)!.requestStatuse, route: '/request status', index: 6),
      ];
    }
  }

  void _showLogoPreview(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              constraints: BoxConstraints(
                maxWidth: 400.w,
                maxHeight: 450.h,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              padding: EdgeInsets.all(20.r),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'شعار الكلية',
                        style: GoogleFonts.cairo(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF28658F),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.close_rounded, color: Colors.grey[700], size: 24.sp),
                      ),
                    ],
                  ),
                  const Divider(),
                  SizedBox(height: 12.h),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: InteractiveViewer(
                        clipBehavior: Clip.none,
                        maxScale: 4.0,
                        child: CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                          placeholder: (context, url) => const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF28658F),
                            ),
                          ),
                          errorWidget: (context, url, error) => Icon(
                            Icons.broken_image,
                            size: 48.sp,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'يمكنك تكبير الشعار (Zoom) لرؤية التفاصيل بوضوح',
                    style: GoogleFonts.cairo(
                      fontSize: 12.sp,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? rawLogoUrl =
        GetStoragePrefs.read<String>(AppConstants.facultyLogoUrl);
    final String? storedFacultyName =
        GetStoragePrefs.read<String>(AppConstants.facultyName);
    final String? facultyLogoUrl = (rawLogoUrl != null && rawLogoUrl.isNotEmpty)
        ? ApiBase.resolveUrl(rawLogoUrl)
        : null;

    return Container(
      width: 180.w,
      height: MediaQuery.of(context).size.height,
      color: const Color(0xFF28658F),
      child: Column(
        children: [
          // ── University branding ──
          Container(
            width: 160.w,
            margin: EdgeInsets.only(top: 36.h, bottom: 12.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  height: 38.h,
                  width: 38.h,
                  fit: BoxFit.contain,
                ),
                4.h.ph,
                Text(
                  AppLocalizations.of(context)!.university6October,
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w600,
                    fontSize: 11.sp,
                    color: const Color(0xFFE8F1F8),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // ── Divider ──
          Container(
            width: 140.w,
            height: 1,
            color: Colors.white.withOpacity(0.2),
          ),

          // ── Faculty branding ──
          Container(
            width: 160.w,
            margin: EdgeInsets.symmetric(vertical: 12.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Faculty logo — large enough for text inside to be readable
                Container(
                  width: 110.w,
                  height: 110.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: facultyLogoUrl != null
                        ? GestureDetector(
                            onTap: () => _showLogoPreview(context, facultyLogoUrl),
                            child: MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: Tooltip(
                                message: 'اضغط لتكبير الشعار',
                                child: CachedNetworkImage(
                                  imageUrl: facultyLogoUrl,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.high,
                                  placeholder: (context, url) => Center(
                                    child: SizedBox(
                                      width: 22.r,
                                      height: 22.r,
                                      child: const CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFF28658F),
                                      ),
                                    ),
                                  ),
                                  errorWidget: (context, url, error) => Icon(
                                    Icons.school_rounded,
                                    color: const Color(0xFF28658F),
                                    size: 36.sp,
                                  ),
                                ),
                              ),
                            ),
                          )
                        : Icon(
                            Icons.school_rounded,
                            color: const Color(0xFF28658F),
                            size: 36.sp,
                          ),
                  ),
                ),
                8.h.ph,
                if (storedFacultyName != null && storedFacultyName.isNotEmpty)
                  Text(
                    storedFacultyName,
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w700,
                      fontSize: 11.sp,
                      color: const Color(0xFFFFFFFF),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),

          // ── Divider ──
          Container(
            width: 140.w,
            height: 1,
            margin: EdgeInsets.only(bottom: 16.h),
            color: Colors.white.withOpacity(0.15),
          ),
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
          
          // Custom Language Switcher
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: CustomLanguageSwitcher(),
          ),

          // Switch Mode Button
          Container(
            width: 160.w,
            height: 40.h,
            margin: EdgeInsets.only(bottom: 12.h),
            child: TextButton(
              onPressed: () {
                Navigator.pushReplacementNamed(context, Routes.facultyModeSelection);
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                backgroundColor: Colors.white.withOpacity(0.05),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.swap_horiz_rounded,
                    color: Color(0xFFCCD6E0),
                    size: 20,
                  ),
                  8.w.pw,
                  Text(
                    AppLocalizations.of(context)!.switchSystem,
                    style: GoogleFonts.cairo(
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
                await GetStoragePrefs.remove(AppConstants.facultyLogoUrl);
                await GetStoragePrefs.remove(AppConstants.facultyName);
                await GetStoragePrefs.remove(AppConstants.facultyId);
                await GetStoragePrefs.remove(AppConstants.userName);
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
