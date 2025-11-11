import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/features/faculty_admin_role/presentation/views/widgets/faculty_admin_role_customcard.dart';

class FacultyAdminroleBody extends StatefulWidget {
  final Function(int) onQuickAccessTap;

  const FacultyAdminroleBody({super.key, required this.onQuickAccessTap});

  @override
  State<FacultyAdminroleBody> createState() => _FacultyAdminBodyState();
}

class _FacultyAdminBodyState extends State<FacultyAdminroleBody> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 50.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 340.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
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
                  Positioned(
                    top: 40.h,
                    left: 60.w,
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/images/logo.png',
                          width: 50.w,
                          height: 50.h,
                          fit: BoxFit.contain,
                        ),
                        16.w.pw,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'جامعة 6 أكتوبر',
                              style: AppTextStyles.titleLarge(context).copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.w600,
                                height: 1.2,
                              ),
                            ),
                            4.h.ph,
                            Text(
                              'OCTOBER 6 UNIVERSITY',
                              style: AppTextStyles.bodyMedium(context).copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.w500,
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
                    top: 120.h,
                    left: 60.w,
                    right: 60.w,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Faculty Hall Management System',
                          style: AppTextStyles.displayMedium(context).copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                        20.h.ph,
                        SizedBox(
                          width: 600.w,
                          child: Text(
                            'Welcome to the Faculty of Engineering administration portal. Manage your halls, schedules, and requests efficiently.',
                            style: AppTextStyles.bodyLarge(context).copyWith(
                              color: AppColors.white.withOpacity(0.9),
                              fontWeight: FontWeight.w400,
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

            96.h.ph,

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 8.w, bottom: 24.h),
                  child: Text(
                    'Quick Access',
                    style: AppTextStyles.titleLarge(context).copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                      height: 1.0,
                    ),
                  ),
                ),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final screenWidth = constraints.maxWidth;

                    if (screenWidth < 600) {
                      return Column(
                        children: [
                          _buildCustomCard(
                            title: 'All Halls',
                            description:
                                'Manage and view all faculty halls and their availability',
                            icon: Icons.meeting_room,
                            iconColor: AppColors.success,
                            index: 1,
                          ),
                          16.h.ph,
                          _buildCustomCard(
                            title: 'Create Schedule',
                            description:
                                'Create new schedules for faculty halls and classes',
                            icon: Icons.schedule,
                            iconColor: const Color(0xFF155DFC),
                            index: 2,
                          ),
                          16.h.ph,
                          _buildCustomCard(
                            title: 'Request Hall',
                            description:
                                'Submit requests for hall reservations and usage',
                            icon: Icons.request_quote,
                            iconColor: AppColors.warning,
                            index: 4,
                          ),
                        ],
                      );
                    } else if (screenWidth < 1000) {
                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildCustomCard(
                                  title: 'All Halls',
                                  description:
                                      'Manage and view all faculty halls and their availability',
                                  icon: Icons.meeting_room,
                                  iconColor: AppColors.success,
                                  index: 1,
                                ),
                              ),
                              16.w.pw,
                              Expanded(
                                child: _buildCustomCard(
                                  title: 'Create Schedule',
                                  description:
                                      'Create new schedules for faculty halls and classes',
                                  icon: Icons.schedule,
                                  iconColor: const Color(0xFF155DFC),
                                  index: 2,
                                ),
                              ),
                            ],
                          ),
                          16.h.ph,
                          Row(
                            children: [
                              Expanded(
                                child: _buildCustomCard(
                                  title: 'Request Hall',
                                  description:
                                      'Submit requests for hall reservations and usage',
                                  icon: Icons.request_quote,
                                  iconColor: AppColors.warning,
                                  index: 4,
                                ),
                              ),
                              Expanded(child: Container()),
                            ],
                          ),
                        ],
                      );
                    } else {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildCustomCard(
                            title: 'All Halls',
                            description:
                                'Manage and view all faculty halls and their availability',
                            icon: Icons.meeting_room,
                            iconColor: AppColors.success,
                            index: 1,
                          ),
                          _buildCustomCard(
                            title: 'Create Schedule',
                            description:
                                'Create new schedules for faculty halls and classes',
                            icon: Icons.schedule,
                            iconColor: const Color(0xFF155DFC),
                            index: 2,
                          ),
                          _buildCustomCard(
                            title: 'Request Hall',
                            description:
                                'Submit requests for hall reservations and usage',
                            icon: Icons.request_quote,
                            iconColor: AppColors.warning,
                            index: 4,
                          ),
                        ],
                      );
                    }
                  },
                ),
              ],
            ),
            40.h.ph,
          ],
        ),
      ),
    );
  }

  Widget _buildCustomCard({
    required String title,
    required String description,
    required IconData icon,
    required Color iconColor,
    required int index,
  }) {
    return CustomCard(
      title: title,
      description: description,
      icon: icon,
      iconColor: iconColor,
      onTap: () {
        widget.onQuickAccessTap(index);
      },
    );
  }
}
