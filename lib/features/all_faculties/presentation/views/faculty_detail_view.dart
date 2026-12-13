import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/constants/api_constants.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/faculty_management/presentation/views/faculty_resources_view.dart';
import 'package:whatsapp/features/faculty_management/presentation/views/faculty_structure_view.dart';
import 'package:whatsapp/features/level_schedules/presentation/manager/level_schedules_cubit.dart';
import 'package:whatsapp/features/level_schedules/presentation/views/widgets/level_schedules_body.dart';
import 'package:whatsapp/features/staff_schedules/presentation/views/staff_schedules_view.dart';
import 'package:whatsapp/features/faculty_management/data/models/faculty_structure_models.dart';
import 'package:whatsapp/features/staff_schedules/presentation/views/doctor_schedule_view.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class FacultyDetailView extends StatefulWidget {
  final int facultyId;
  final String facultyName;
  final VoidCallback onBack;

  const FacultyDetailView({
    super.key,
    required this.facultyId,
    required this.facultyName,
    required this.onBack,
  });

  @override
  State<FacultyDetailView> createState() => _FacultyDetailViewState();
}

class _FacultyDetailViewState extends State<FacultyDetailView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late LevelSchedulesCubit _levelSchedulesCubit;
  String? _loadedFacultyLogoUrl;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _levelSchedulesCubit = getIt<LevelSchedulesCubit>();
    _levelSchedulesCubit.fetchFacultySchedules(widget.facultyId);
    
    _levelSchedulesCubit.stream.listen((state) {
      if (state.status == LevelSchedulesStatus.success && state.facultyImageUrl != null) {
        if (mounted) {
          setState(() {
            _loadedFacultyLogoUrl = state.facultyImageUrl;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          _buildHeader(context, loc),
          _buildTabBar(context, loc),
          Expanded(child: _buildTabBarView(context, loc)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations loc) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: 20.h,
        bottom: 28.h,
        left: 24.w,
        right: 24.w,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF12527F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28.r),
          bottomRight: Radius.circular(28.r),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF12527F).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative circle
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 120.r,
              height: 120.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
          ),
          // Back button — top start
          Positioned(
            top: 0,
            left: 0,
            child: InkWell(
              onTap: widget.onBack,
              borderRadius: BorderRadius.circular(14.r),
              child: Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: 22.sp,
                ),
              ),
            ),
          ),
          // Centered logo + name
          Padding(
            padding: EdgeInsets.only(top: 8.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Faculty logo — large & prominent
                BlocBuilder<LevelSchedulesCubit, LevelSchedulesState>(
                  bloc: _levelSchedulesCubit,
                  builder: (context, state) {
                    final rawLogoUrl = _loadedFacultyLogoUrl ?? state.facultyImageUrl;
                    final String? facultyLogoUrl = (rawLogoUrl != null && rawLogoUrl.isNotEmpty)
                        ? ApiBase.resolveUrl(rawLogoUrl)
                        : null;

                    return Container(
                      width: 130.r,
                      height: 130.r,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22.r),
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
                                          width: 24.r,
                                          height: 24.r,
                                          child: const CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Color(0xFF28658F),
                                          ),
                                        ),
                                      ),
                                      errorWidget: (context, url, error) => Icon(
                                        Icons.school_rounded,
                                        color: const Color(0xFF28658F),
                                        size: 44.sp,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : Icon(
                                Icons.school_rounded,
                                color: const Color(0xFF28658F),
                                size: 44.sp,
                              ),
                      ),
                    );
                  },
                ),
                16.h.ph,
                Text(
                  widget.facultyName,
                  style: GoogleFonts.cairo(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                4.h.ph,
                Text(
                  loc.exploreAllFacultiesAndTheirLectureHalls,
                  style: GoogleFonts.cairo(
                    fontSize: 12.sp,
                    color: Colors.white.withValues(alpha: 0.6),
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],

      ),
    );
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

  Widget _buildTabBar(BuildContext context, AppLocalizations loc) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        labelColor: Colors.white,
        unselectedLabelColor: const Color(0xFF64748B),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF12527F), Color(0xFF1E6FAD)],
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        labelStyle: GoogleFonts.cairo(
          fontSize: 13.sp,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: GoogleFonts.cairo(
          fontSize: 13.sp,
          fontWeight: FontWeight.w500,
        ),
        padding: EdgeInsets.all(6.r),
        labelPadding: EdgeInsets.symmetric(horizontal: 16.w),
        tabAlignment: TabAlignment.start,
        tabs: [
          _buildTab(Icons.calendar_month_rounded, loc.levelSchedules),
          _buildTab(Icons.quiz_rounded, loc.midtermSchedule),
          _buildTab(Icons.school_rounded, loc.finalSchedule),
          _buildTab(Icons.people_rounded, '${loc.doctors} & ${loc.departments}'),
          _buildTab(Icons.account_tree_rounded, loc.levels),
        ],
      ),
    );
  }

  Widget _buildTab(IconData icon, String title) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18.sp),
          8.w.pw,
          Text(title),
        ],
      ),
    );
  }

  Widget _buildTabBarView(BuildContext context, AppLocalizations loc) {
    return TabBarView(
      controller: _tabController,
      children: [
        // Tab 1: Level Schedules
        _buildLevelSchedulesTab(),

        // Tab 2: Midterm Schedules
        _buildMidtermSchedulesTab(),

        // Tab 3: Final Schedules
        _buildFinalSchedulesTab(),

        // Tab 4: Staff & Departments
        _buildStaffAndDepartmentsTab(),

        // Tab 5: Structure (Levels, Subjects, Groups)
        _buildStructureTab(),
      ],
    );
  }

  Widget _buildLevelSchedulesTab() {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _levelSchedulesCubit),
        BlocProvider(create: (_) => getIt<FacultyManagementCubit>()),
      ],
      child: LevelSchedulesBody(
        facultyId: widget.facultyId,
        facultyName: widget.facultyName,
        facultyLogoUrl: _loadedFacultyLogoUrl,
        isReadOnly: true,
        hideHeader: true,
      ),
    );
  }

  Widget _buildMidtermSchedulesTab() {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<LevelSchedulesCubit>()),
        BlocProvider(create: (_) => getIt<FacultyManagementCubit>()),
      ],
      child: LevelSchedulesBody(
        reservationType: 3,
        facultyId: widget.facultyId,
        facultyName: widget.facultyName,
        facultyLogoUrl: _loadedFacultyLogoUrl,
        isReadOnly: true,
        hideHeader: true,
      ),
    );
  }

  Widget _buildFinalSchedulesTab() {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<LevelSchedulesCubit>()),
        BlocProvider(create: (_) => getIt<FacultyManagementCubit>()),
      ],
      child: LevelSchedulesBody(
        reservationType: 4,
        facultyId: widget.facultyId,
        facultyName: widget.facultyName,
        facultyLogoUrl: _loadedFacultyLogoUrl,
        isReadOnly: true,
        hideHeader: true,
      ),
    );
  }

  Widget _buildStaffAndDepartmentsTab() {
    return FacultyResourcesView(
      facultyId: widget.facultyId,
      isReadOnly: true,
      hideHeader: true,
      onDoctorTap: (doctor) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DoctorScheduleView(
              instructorId: doctor.id,
              instructorName: doctor.name,
              facultyName: widget.facultyName,
              facultyLogoUrl: _loadedFacultyLogoUrl,
            ),
          ),
        );
      },
    );
  }

  Widget _buildStructureTab() {
    return FacultyStructureView(
      facultyId: widget.facultyId,
      isReadOnly: true,
      hideHeader: true,
    );
  }
}
