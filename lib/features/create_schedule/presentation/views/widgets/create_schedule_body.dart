import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_state.dart';
import 'package:whatsapp/features/create_schedule/presentation/manager/create_schedule_cubit.dart';
import 'package:whatsapp/features/create_schedule/presentation/manager/create_schedule_state.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/widgets/custom_drop_down.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/widgets/custom_input_field.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class CreateScheduleBody extends StatefulWidget {
  const CreateScheduleBody({super.key});

  @override
  State<CreateScheduleBody> createState() => _CreateScheduleBodyState();
}

class _CreateScheduleBodyState extends State<CreateScheduleBody> {
  @override
  void initState() {
    super.initState();
    _loadFirstPage();
  }

  void _loadFirstPage() {
    context.read<CollegeHallsCubit>().getCollegeHallsWithFilters(
      queryParams: {'Primary': true, 'facultyId': 6},
      pageNumber: 1,
      pageSize: 10,
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF12527F);
    const backgroundGray = Color(0xFFF5F6F7);

    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: backgroundGray,
      body: BlocListener<CreateScheduleCubit, CreateScheduleState>(
        listener: (context, state) {
          if (state.status == CreateScheduleStatus.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.scheduleCreatedSuccessfully),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state.status == CreateScheduleStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'An error occurred'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.arrow_back, color: primaryBlue),
                  ),
                  Text(
                    l10n.createSchedule,
                    style: GoogleFonts.poppins(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: primaryBlue,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(32.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader(
                      l10n.courseInformation,
                      Icons.school_outlined,
                      primaryBlue,
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Expanded(
                          child: CustomInputField(
                            label: l10n.doctorName,
                            hintText: l10n.enterDoctorName,
                            onChanged:
                                (val) => context
                                    .read<CreateScheduleCubit>()
                                    .updateDoctorName(val),
                          ),
                        ),
                        SizedBox(width: 24.w),
                        Expanded(
                          child: CustomInputField(
                            label: l10n.courseName,
                            hintText: l10n.enterCourseName,
                            onChanged:
                                (val) => context
                                    .read<CreateScheduleCubit>()
                                    .updateSubjectName(val),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 32.h),

                    _buildSectionHeader(
                      l10n.selectHall,
                      Icons.meeting_room_outlined,
                      primaryBlue,
                    ),
                    SizedBox(height: 16.h),

                    // Replaced with a clickable selector that opens a paginated dialog
                    BlocBuilder<CreateScheduleCubit, CreateScheduleState>(
                      builder: (context, scheduleState) {
                        return BlocBuilder<
                          CollegeHallsCubit,
                          CollegeHallsState
                        >(
                          builder: (context, hallState) {
                            String hallText = l10n.selectHall;
                            if (scheduleState.hallId != null) {
                              if (hallState is CollegeHallsPaginationSuccess) {
                                try {
                                  hallText =
                                      hallState.halls
                                          .firstWhere(
                                            (h) => h.id == scheduleState.hallId,
                                          )
                                          .number;
                                } catch (_) {}
                              }
                            }

                            return GestureDetector(
                              onTap: () async {
                                final selectedHall =
                                    await showDialog<CollegeHall>(
                                      context: context,
                                      builder:
                                          (ctx) => BlocProvider.value(
                                            value:
                                                context
                                                    .read<CollegeHallsCubit>(),
                                            child: const _HallSelectionDialog(),
                                          ),
                                    );
                                if (selectedHall != null && mounted) {
                                  context
                                      .read<CreateScheduleCubit>()
                                      .updateHallId(selectedHall.id);
                                }
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 16.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F3F3),
                                  border: Border.all(
                                    color: const Color(0xFFCECECE),
                                  ),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      hallText,
                                      style: TextStyle(
                                        color:
                                            scheduleState.hallId != null
                                                ? const Color(0xFF061023)
                                                : const Color(0xFF7E7E7E),
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_drop_down,
                                      color: Color(0xFF7E7E7E),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                    SizedBox(height: 32.h),

                    _buildSectionHeader(
                      l10n.selectDay,
                      Icons.calendar_month_outlined,
                      primaryBlue,
                    ),
                    SizedBox(height: 16.h),
                    _buildDayChips(context, primaryBlue),
                    SizedBox(height: 32.h),

                    _buildSectionHeader(
                      l10n.selectTime,
                      Icons.access_time_outlined,
                      primaryBlue,
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Expanded(
                          child: BlocBuilder<
                            CreateScheduleCubit,
                            CreateScheduleState
                          >(
                            builder: (context, state) {
                              return CustomDropdown(
                                value: state.startSlotId?.toString(),
                                hintText: l10n.startSlot,
                                items: List.generate(
                                  12,
                                  (index) => (index + 1).toString(),
                                ),
                                width: double.infinity,
                                onChanged: (val) {
                                  if (val != null) {
                                    context
                                        .read<CreateScheduleCubit>()
                                        .updateStartSlotId(int.parse(val));
                                  }
                                },
                              );
                            },
                          ),
                        ),
                        SizedBox(width: 24.w),
                        Expanded(
                          child: BlocBuilder<
                            CreateScheduleCubit,
                            CreateScheduleState
                          >(
                            builder: (context, state) {
                              return CustomDropdown(
                                value: state.duration?.toString(),
                                hintText: l10n.durationSlots,
                                items: const ['1', '2', '3', '4'],
                                width: double.infinity,
                                onChanged: (val) {
                                  if (val != null) {
                                    context
                                        .read<CreateScheduleCubit>()
                                        .updateDuration(int.parse(val));
                                  }
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 32.h),

                    _buildSectionHeader(
                      l10n.selectGroup,
                      Icons.groups_outlined,
                      primaryBlue,
                    ),
                    SizedBox(height: 12.h),
                    _buildGroupChips(context, primaryBlue),
                    SizedBox(height: 32.h),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionHeader(
                                l10n.selectType,
                                Icons.category_outlined,
                                primaryBlue,
                              ),
                              SizedBox(height: 12.h),
                              BlocBuilder<
                                CreateScheduleCubit,
                                CreateScheduleState
                              >(
                                builder: (context, state) {
                                  return CustomDropdown(
                                    value: state.type,
                                    hintText: l10n.type,
                                    items: [l10n.lecture, l10n.section],
                                    width: double.infinity,
                                    onChanged:
                                        (val) => context
                                            .read<CreateScheduleCubit>()
                                            .updateType(val!),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 24.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionHeader(
                                l10n.level,
                                Icons.layers_outlined,
                                primaryBlue,
                              ),
                              SizedBox(height: 12.h),
                              BlocBuilder<
                                CreateScheduleCubit,
                                CreateScheduleState
                              >(
                                builder: (context, state) {
                                  return CustomDropdown(
                                    value: state.level?.toString(),
                                    hintText: l10n.level,
                                    items: const ['1', '2', '3', '4'],
                                    width: double.infinity,
                                    onChanged: (val) {
                                      if (val != null) {
                                        context
                                            .read<CreateScheduleCubit>()
                                            .updateLevel(int.parse(val));
                                      }
                                    },
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 32.h),

                    _buildSectionHeader(
                      l10n.department,
                      Icons.business_outlined,
                      primaryBlue,
                    ),
                    SizedBox(height: 12.h),
                    _buildDepartmentChips(context, primaryBlue),
                    SizedBox(height: 48.h),

                    Align(
                      alignment: Alignment.centerRight,
                      child: BlocBuilder<
                        CreateScheduleCubit,
                        CreateScheduleState
                      >(
                        builder: (context, state) {
                          return SizedBox(
                            width: 200.w,
                            height: 50.h,
                            child: ElevatedButton(
                              onPressed:
                                  state.status == CreateScheduleStatus.loading
                                      ? null
                                      : () =>
                                          context
                                              .read<CreateScheduleCubit>()
                                              .createSchedule(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                elevation: 0,
                              ),
                              child:
                                  state.status == CreateScheduleStatus.loading
                                      ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                      : Text(
                                        l10n.create,
                                        style: GoogleFonts.poppins(
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22.sp),
        SizedBox(width: 10.w),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1E293B),
          ),
        ),
      ],
    );
  }

  Widget _buildDayChips(BuildContext context, Color primaryColor) {
    final l10n = AppLocalizations.of(context)!;
    final days = [
      l10n.saturday,
      l10n.sunday,
      l10n.monday,
      l10n.tuesday,
      l10n.wednesday,
      l10n.thursday,
    ];
    return BlocBuilder<CreateScheduleCubit, CreateScheduleState>(
      builder: (context, state) {
        return Wrap(
          spacing: 10.w,
          runSpacing: 10.h,
          children:
              days.map((day) {
                final isSelected = state.day == day.toLowerCase();
                return InkWell(
                  onTap:
                      () => context.read<CreateScheduleCubit>().updateDay(
                        day.toLowerCase(),
                      ),
                  borderRadius: BorderRadius.circular(20.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? primaryColor : Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color:
                            isSelected ? primaryColor : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Text(
                      day,
                      style: GoogleFonts.poppins(
                        fontSize: 12.sp,
                        color:
                            isSelected ? Colors.white : const Color(0xFF64748B),
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList(),
        );
      },
    );
  }

  Widget _buildGroupChips(BuildContext context, Color primaryColor) {
    final groups = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H'];
    return BlocBuilder<CreateScheduleCubit, CreateScheduleState>(
      builder: (context, state) {
        return Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children:
              groups.map((group) {
                final isSelected = state.selectedGroups.contains(group);
                return FilterChip(
                  label: Text(group),
                  selected: isSelected,
                  onSelected:
                      (_) => context.read<CreateScheduleCubit>().toggleGroup(
                        group,
                      ),
                  selectedColor: primaryColor.withOpacity(0.1),
                  checkmarkColor: primaryColor,
                  labelStyle: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    color: isSelected ? primaryColor : const Color(0xFF64748B),
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                  backgroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6.r),
                    side: BorderSide(
                      color:
                          isSelected ? primaryColor : const Color(0xFFE2E8F0),
                    ),
                  ),
                );
              }).toList(),
        );
      },
    );
  }

  Widget _buildDepartmentChips(BuildContext context, Color primaryColor) {
    final departments = ['General', 'CS', 'AI', 'IS', 'NET'];
    return BlocBuilder<CreateScheduleCubit, CreateScheduleState>(
      builder: (context, state) {
        return Wrap(
          spacing: 10.w,
          runSpacing: 10.h,
          children:
              departments.map((dept) {
                final isSelected = state.department == dept.toLowerCase();
                return ChoiceChip(
                  label: Text(dept),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      context.read<CreateScheduleCubit>().updateDepartment(
                        dept.toLowerCase(),
                      );
                    }
                  },
                  selectedColor: primaryColor,
                  labelStyle: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    color: isSelected ? Colors.white : const Color(0xFF64748B),
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                    side: BorderSide(
                      color:
                          isSelected ? primaryColor : const Color(0xFFE2E8F0),
                    ),
                  ),
                );
              }).toList(),
        );
      },
    );
  }
}

// Separate component for paginated hall selection
class _HallSelectionDialog extends StatefulWidget {
  const _HallSelectionDialog();

  @override
  State<_HallSelectionDialog> createState() => _HallSelectionDialogState();
}

class _HallSelectionDialogState extends State<_HallSelectionDialog> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      final cubit = context.read<CollegeHallsCubit>();
      final state = cubit.state;
      if (state is CollegeHallsPaginationSuccess &&
          state.hasNextPage &&
          !state.isLoadingMore) {
        cubit.getCollegeHallsWithFilters(
          queryParams: {'Primary': true, 'facultyId': 6},
          pageNumber: state.pageNumber + 1,
          pageSize: 10,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Container(
        width: 400.w,
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.selectHall,
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF12527F),
              ),
            ),
            SizedBox(height: 16.h),
            Flexible(
              child: BlocBuilder<CollegeHallsCubit, CollegeHallsState>(
                builder: (context, state) {
                  if (state is CollegeHallsLoading &&
                      state is! CollegeHallsPaginationSuccess) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  List<CollegeHall> halls = [];
                  bool isLoadingMore = false;

                  if (state is CollegeHallsPaginationSuccess) {
                    halls = state.halls;
                    isLoadingMore = state.isLoadingMore;
                  } else if (state is CollegeHallsSuccess) {
                    halls = state.halls;
                  } else if (state is CollegeHallsFailure) {
                    return Center(
                      child: Text(
                        state.errorMessage,
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                    if (halls.isEmpty) {
                      return Center(child: Text(l10n.noHallsFoundWithDot));
                    }

                  return ListView.separated(
                    shrinkWrap: true,
                    controller: _scrollController,
                    itemCount: halls.length + (isLoadingMore ? 1 : 0),
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      if (index < halls.length) {
                        final hall = halls[index];
                        return ListTile(
                          title: Text(
                            l10n.hallNumber(hall.number),
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 15.sp,
                            ),
                          ),
                          subtitle: Text(
                            hall.hallTypeName,
                            style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              color: Colors.grey,
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_right, size: 18),
                          onTap: () {
                            Navigator.pop(context, hall);
                          },
                        );
                      } else {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(8.0),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
