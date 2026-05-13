import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_state.dart';
import 'package:whatsapp/features/faculty_management/data/models/faculty_structure_models.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_request_model.dart';
import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';
import 'package:intl/intl.dart';
import 'package:whatsapp/features/requests/data/models/exam_request_model.dart';
import 'package:whatsapp/features/requests/data/services/request_service.dart';
import 'package:whatsapp/l10n/app_localizations.dart';
import 'package:dropdown_button2/dropdown_button2.dart';


class ExamRequestHallBody extends StatefulWidget {
  const ExamRequestHallBody({super.key});

  @override
  State<ExamRequestHallBody> createState() => _ExamRequestHallBodyState();
}

class _ExamRequestHallBodyState extends State<ExamRequestHallBody> {
  late final RequestsService _service;
  
  int? _levelId;
  int? _courseId;
  int _reservationType = 3; // 3 for Mid, 4 for Final
  DateTime? _selectedDate;
  int? _selectedDayId;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  final TextEditingController _studentsCountController = TextEditingController();

  List<Map<String, dynamic>> _getDays(AppLocalizations l10n) => [
    {'id': 1, 'name': l10n.saturday, 'eng': 'Saturday'},
    {'id': 2, 'name': l10n.sunday, 'eng': 'Sunday'},
    {'id': 3, 'name': l10n.monday, 'eng': 'Monday'},
    {'id': 4, 'name': l10n.tuesday, 'eng': 'Tuesday'},
    {'id': 5, 'name': l10n.wednesday, 'eng': 'Wednesday'},
    {'id': 6, 'name': l10n.thursday, 'eng': 'Thursday'},
    {'id': 7, 'name': l10n.friday, 'eng': 'Friday'},
  ];

  List<TimeSlotModel> _timeSlots = [];
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _service = RequestsService(getIt<ApiService>());
    _loadData();
  }

  @override
  void dispose() {
    _studentsCountController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final slots = await _service.getAllSlots();
      if (mounted) {
        setState(() {
          _timeSlots = slots;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const primaryBlue = Color(0xFF28658F);

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: primaryBlue));
    }

    return BlocBuilder<FacultyManagementCubit, FacultyManagementState>(
      builder: (context, state) {
        final selectedLevel = _levelId != null ? state.levels.where((l) => l.id == _levelId).firstOrNull : null;

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(32.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                _buildHeader(l10n),
                32.h.ph,

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Form Section
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          _buildSelectionCard(
                            title: l10n.examDetails,
                            icon: Icons.assignment_rounded,
                            child: Column(
                              children: [
                                _buildTypeSelector(l10n),
                                24.h.ph,
                                _buildLevelPicker(l10n, state),
                                24.h.ph,
                                _buildCourseDropdown(l10n, selectedLevel, state),
                              ],
                            ),
                          ),
                          24.h.ph,
                          _buildSelectionCard(
                            title: l10n.timingAndStudents,
                            icon: Icons.calendar_month_rounded,
                            child: Column(
                              children: [
                                _buildDatePicker(l10n),
                                24.h.ph,
                                _buildDayPicker(l10n),
                                24.h.ph,
                                Row(
                                  children: [
                                    Expanded(child: _buildTimePickerField(l10n, l10n.startTimeLabel, true)),
                                    24.w.pw,
                                    Expanded(child: _buildTimePickerField(l10n, l10n.endTimeLabel, false)),
                                  ],
                                ),
                                24.h.ph,
                                _buildStudentsField(l10n),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    32.w.pw,
                    // Summary Section
                    Expanded(
                      flex: 1,
                      child: _buildSummaryCard(l10n, selectedLevel),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Container(
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF28658F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(16.r)),
            child: Icon(Icons.add_task_rounded, color: Colors.white, size: 28.sp),
          ),
          20.w.pw,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.examHallRequestTitle,
                style: GoogleFonts.cairo(fontSize: 24.sp, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              Text(
                l10n.examHallRequestSubtitle,
                style: GoogleFonts.cairo(fontSize: 14.sp, color: Colors.white.withOpacity(0.7)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionCard({required String title, required IconData icon, required Widget child}) {
    return Container(
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF28658F), size: 22.sp),
              12.w.pw,
              Text(title, style: GoogleFonts.cairo(fontSize: 18.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
            ],
          ),
          24.h.ph,
          child,
        ],
      ),
    );
  }

  Widget _buildTypeSelector(AppLocalizations l10n) {
    return Row(
      children: [
        _buildTypeOption(3, l10n.midterm),
        16.w.pw,
        _buildTypeOption(4, l10n.finalExam),
      ],
    );
  }

  Widget _buildTypeOption(int type, String label) {
    final isSelected = _reservationType == type;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _reservationType = type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF28658F) : Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: isSelected ? const Color(0xFF28658F) : const Color(0xFFE2E8F0)),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.cairo(
              color: isSelected ? Colors.white : const Color(0xFF64748B),
              fontWeight: FontWeight.bold,
              fontSize: 14.sp,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLevelPicker(AppLocalizations l10n, FacultyManagementState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.level, style: GoogleFonts.cairo(fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
        12.h.ph,
        Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children: state.levels.map((level) {
            final isSelected = _levelId == level.id;
            return ChoiceChip(
              label: Text(level.name, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
              selected: isSelected,
              onSelected: (val) {
                if (val) {
                  setState(() {
                    _levelId = level.id;
                    _courseId = null;
                  });
                  context.read<FacultyManagementCubit>().fetchCourses(level.id);
                }
              },
              selectedColor: const Color(0xFF28658F),
              labelStyle: TextStyle(color: isSelected ? Colors.white : const Color(0xFF64748B)),
              backgroundColor: const Color(0xFFF1F5F9),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCourseDropdown(AppLocalizations l10n, LevelModel? selectedLevel, FacultyManagementState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.subjects, style: GoogleFonts.cairo(fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
        12.h.ph,
        DropdownButtonHideUnderline(
          child: DropdownButton2<int>(
            isExpanded: true,
            hint: Text(l10n.chooseSubject, style: GoogleFonts.cairo(fontSize: 14.sp, color: Colors.grey)),
            items: (selectedLevel?.subjects ?? []).map((s) => DropdownMenuItem(
              value: s.id,
              child: Text(s.name, style: GoogleFonts.cairo(fontSize: 14.sp)),
            )).toList(),
            value: _courseId,
            onChanged: (val) => setState(() => _courseId = val),
            buttonStyleData: ButtonStyleData(
              height: 50.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.r), border: Border.all(color: const Color(0xFFE2E8F0)), color: const Color(0xFFF8FAFC)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.dayAndDate, style: GoogleFonts.cairo(fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
        12.h.ph,
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (date != null) {
              setState(() {
                _selectedDate = date;
                _selectedDayId = _getDayIdFromDate(date);
              });
            }
          },
          child: Container(
            height: 50.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.r), border: Border.all(color: const Color(0xFFE2E8F0)), color: const Color(0xFFF8FAFC)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedDate == null ? l10n.chooseDate : '${_selectedDate!.year}/${_selectedDate!.month}/${_selectedDate!.day}',
                  style: GoogleFonts.cairo(fontSize: 14.sp, color: _selectedDate == null ? Colors.grey : Colors.black),
                ),
                const Icon(Icons.calendar_today_rounded, color: Color(0xFF64748B)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDayPicker(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.dayLabel, style: GoogleFonts.cairo(fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
        12.h.ph,
        DropdownButtonHideUnderline(
          child: DropdownButton2<int>(
            isExpanded: true,
            hint: Text(l10n.selectDay, style: GoogleFonts.cairo(fontSize: 14.sp, color: Colors.grey)),
            items: _getDays(l10n).map((d) => DropdownMenuItem(
              value: d['id'] as int,
              child: Text(d['name'] as String, style: GoogleFonts.cairo(fontSize: 14.sp)),
            )).toList(),
            value: _selectedDayId,
            onChanged: (val) => setState(() => _selectedDayId = val),
            buttonStyleData: ButtonStyleData(
              height: 50.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.r), border: Border.all(color: const Color(0xFFE2E8F0)), color: const Color(0xFFF8FAFC)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimePickerField(AppLocalizations l10n, String label, bool isStart) {
    final time = isStart ? _startTime : _endTime;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.cairo(fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
        12.h.ph,
        InkWell(
          onTap: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: time ?? TimeOfDay.now(),
            );
            if (picked != null) {
              setState(() {
                if (isStart) _startTime = picked;
                else _endTime = picked;
              });
            }
          },
          child: Container(
            height: 50.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.r), border: Border.all(color: const Color(0xFFE2E8F0)), color: const Color(0xFFF8FAFC)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  time == null ? l10n.chooseTime : time.format(context),
                  style: GoogleFonts.cairo(fontSize: 14.sp, color: time == null ? Colors.grey : Colors.black),
                ),
                const Icon(Icons.access_time_rounded, color: Color(0xFF64748B)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStudentsField(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.registeredStudentsCount, style: GoogleFonts.cairo(fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
        12.h.ph,
        TextField(
          controller: _studentsCountController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: l10n.enterStudentCount,
            hintStyle: GoogleFonts.cairo(fontSize: 14.sp, color: Colors.grey),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(AppLocalizations l10n, LevelModel? selectedLevel) {
    final String subjectName = selectedLevel?.subjects.where((s) => s.id == _courseId).firstOrNull?.name ?? '---';
    final String levelName = selectedLevel?.name ?? '---';
    
    return Container(
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.requestSummary, style: GoogleFonts.cairo(color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.bold)),
          24.h.ph,
          _buildSummaryItem(l10n.type, _reservationType == 3 ? l10n.midterm : l10n.finalExam),
          _buildSummaryItem(l10n.level, levelName),
          _buildSummaryItem(l10n.subjects, subjectName),
          _buildSummaryItem(l10n.date, _selectedDate == null ? '---' : '${_selectedDate!.year}/${_selectedDate!.month}/${_selectedDate!.day}'),
          _buildSummaryItem(l10n.dayLabel, _getDays(l10n).where((d) => d['id'] == _selectedDayId).firstOrNull?['name'] ?? '---'),
          _buildSummaryItem(l10n.timeLabel, '${_startTime?.format(context) ?? "--"} - ${_endTime?.format(context) ?? "--"}'),
          _buildSummaryItem(l10n.registeredCount, _studentsCountController.text.isEmpty ? '---' : _studentsCountController.text),
          40.h.ph,
          ElevatedButton(
            onPressed: _isSubmitting ? null : _handleSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF28658F),
              minimumSize: Size(double.infinity, 54.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
            ),
            child: _isSubmitting 
                ? const CircularProgressIndicator(color: Colors.white)
                : Text(l10n.sendRequest, style: GoogleFonts.cairo(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.cairo(color: Colors.white.withOpacity(0.6), fontSize: 14.sp)),
          Text(value, style: GoogleFonts.cairo(color: Colors.white, fontSize: 14.sp, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Future<void> _handleSubmit() async {
    final l10n = AppLocalizations.of(context)!;
    if (_levelId == null || _courseId == null || _selectedDate == null || _selectedDayId == null || _startTime == null || _endTime == null || _studentsCountController.text.isEmpty) {
      AppSnackBar.error(context, AppLocalizations.of(context)!.pleaseCompleteAllRequiredData);
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final String formattedStartTime = '${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}:00';
      final String formattedEndTime = '${_endTime!.hour.toString().padLeft(2, '0')}:${_endTime!.minute.toString().padLeft(2, '0')}:00';
      
      final examRequest = ExamRequestModel(
        courseId: _courseId!,
        levelId: _levelId!,
        examType: _reservationType == 3 ? 0 : 1, // 3 -> Midterm(0), 4 -> Final(1)
        examDate: _selectedDate!,
        dayName: _getDays(l10n).where((d) => d['id'] == _selectedDayId).firstOrNull?['eng'] ?? 'Saturday',

        startTime: formattedStartTime,
        endTime: formattedEndTime,
        registeredStudentsCount: int.tryParse(_studentsCountController.text.trim()) ?? 0,
      );

      final success = await _service.createExamRequest(examRequest);
      if (success && mounted) {
        AppSnackBar.success(context, l10n.examHallRequestSentSuccessfully);
        _resetForm();
      }
    } catch (e) {
      if (mounted) AppSnackBar.error(context, 'Error: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _resetForm() {
    setState(() {
      _levelId = null;
      _courseId = null;
      _selectedDate = null;
      _selectedDayId = null;
      _startTime = null;
      _endTime = null;
      _studentsCountController.clear();
      _reservationType = 3;
    });
  }

  int _getDayIdFromDate(DateTime date) {
    // weekday: 1:Mon ... 7:Sun
    // Mapping to our _days list: 1:Sat, 2:Sun, 3:Mon, 4:Tue, 5:Wed, 6:Thu, 7:Fri
    Map<int, int> weekdayToId = {
      6: 1, // Sat
      7: 2, // Sun
      1: 3, // Mon
      2: 4, // Tue
      3: 5, // Wed
      4: 6, // Thu
      5: 7, // Fri
    };
    return weekdayToId[date.weekday] ?? 1;
  }

}
