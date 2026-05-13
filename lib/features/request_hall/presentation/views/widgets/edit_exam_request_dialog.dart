import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_state.dart';
import 'package:whatsapp/features/requests/data/models/exam_request_model.dart';
import 'package:whatsapp/features/requests/data/models/exam_request_status_model.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class EditExamRequestDialog extends StatefulWidget {
  final ExamRequestStatusModel request;
  final Function(ExamRequestModel) onUpdate;

  const EditExamRequestDialog({
    super.key,
    required this.request,
    required this.onUpdate,
  });

  @override
  State<EditExamRequestDialog> createState() => _EditExamRequestDialogState();
}

class _EditExamRequestDialogState extends State<EditExamRequestDialog> {
  late int _reservationType;
  late int? _levelId;
  late int? _courseId;
  late DateTime? _selectedDate;
  late TimeOfDay? _startTime;
  late TimeOfDay? _endTime;
  final TextEditingController _studentsCountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _reservationType = widget.request.examType == 0 ? 3 : 4; // Map back to 3/4
    _levelId = widget.request.levelId;
    _courseId = widget.request.courseId;
    _selectedDate = widget.request.examDate;
    
    final startParts = widget.request.startTime.split(':');
    _startTime = TimeOfDay(hour: int.parse(startParts[0]), minute: int.parse(startParts[1]));
    
    final endParts = widget.request.endTime.split(':');
    _endTime = TimeOfDay(hour: int.parse(endParts[0]), minute: int.parse(endParts[1]));
    
    _studentsCountController.text = widget.request.registeredStudentsCount.toString();
    
    // Fetch courses for the initial level
    context.read<FacultyManagementCubit>().fetchCourses(_levelId!);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      backgroundColor: Colors.white,
      child: Container(
        width: 600.w,
        padding: EdgeInsets.all(32.r),
        child: SingleChildScrollView(
          child: BlocBuilder<FacultyManagementCubit, FacultyManagementState>(
            builder: (context, state) {
              final l10n = AppLocalizations.of(context)!;
              final levels = state.levels.where((l) => l.id == _levelId).toList();
              final selectedLevel = levels.isNotEmpty ? levels.first : null;

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.editExamRequest, style: GoogleFonts.cairo(fontSize: 22.sp, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A))),
                      IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                    ],
                  ),
                  24.h.ph,
                  
                  // Type Selector
                  _buildLabel(l10n.examTypeLabel),
                  Row(
                    children: [
                      _buildTypeOption(3, l10n.midterm),
                      16.w.pw,
                      _buildTypeOption(4, l10n.finalExam),
                    ],
                  ),
                  20.h.ph,

                  // Level & Course
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel(l10n.level),
                            _buildLevelDropdown(state),
                          ],
                        ),
                      ),
                      20.w.pw,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel(l10n.subjects),
                            _buildCourseDropdown(l10n, selectedLevel),
                          ],
                        ),
                      ),
                    ],
                  ),
                  20.h.ph,

                  // Date & Students
                  Row(
                    children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_buildLabel(l10n.date), _buildDatePicker(l10n)])),
                      20.w.pw,
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_buildLabel(l10n.expectedStudentCount), _buildStudentsField()])),
                    ],
                  ),
                  20.h.ph,

                  // Times
                  Row(
                    children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_buildLabel(l10n.startTimeLabel), _buildTimePickerField(l10n, true)])),
                      20.w.pw,
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_buildLabel(l10n.endTimeLabel), _buildTimePickerField(l10n, false)])),
                    ],
                  ),
                  32.h.ph,

                  // Submit Button
                  ElevatedButton(
                    onPressed: _handleUpdate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF28658F),
                      minimumSize: Size(double.infinity, 54.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                    ),
                    child: Text(l10n.saveChanges, style: GoogleFonts.cairo(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(padding: EdgeInsets.only(bottom: 8.h), child: Text(text, style: GoogleFonts.cairo(fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))));

  Widget _buildTypeOption(int type, String label) {
    final isSelected = _reservationType == type;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _reservationType = type),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF28658F) : Colors.white,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: isSelected ? const Color(0xFF28658F) : const Color(0xFFE2E8F0)),
          ),
          alignment: Alignment.center,
          child: Text(label, style: GoogleFonts.cairo(color: isSelected ? Colors.white : const Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 13.sp)),
        ),
      ),
    );
  }

  Widget _buildLevelDropdown(FacultyManagementState state) {
    return DropdownButtonHideUnderline(
      child: DropdownButton2<int>(
        isExpanded: true,
        items: state.levels.map((l) => DropdownMenuItem(value: l.id, child: Text(l.name, style: GoogleFonts.cairo(fontSize: 14.sp)))).toList(),
        value: _levelId,
        onChanged: (val) {
          setState(() { _levelId = val; _courseId = null; });
          context.read<FacultyManagementCubit>().fetchCourses(val!);
        },
        buttonStyleData: ButtonStyleData(height: 48.h, padding: EdgeInsets.symmetric(horizontal: 16.w), decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.r), border: Border.all(color: const Color(0xFFE2E8F0)), color: const Color(0xFFF8FAFC))),
      ),
    );
  }

  Widget _buildCourseDropdown(AppLocalizations l10n, dynamic selectedLevel) {
    return DropdownButtonHideUnderline(
      child: DropdownButton2<int>(
        isExpanded: true,
        hint: Text(l10n.chooseSubject, style: GoogleFonts.cairo(fontSize: 14.sp, color: Colors.grey)),
        items: (selectedLevel?.subjects ?? []).map<DropdownMenuItem<int>>((s) => DropdownMenuItem<int>(value: s.id, child: Text(s.name, style: GoogleFonts.cairo(fontSize: 14.sp)))).toList(),
        value: _courseId,
        onChanged: (val) => setState(() => _courseId = val),
        buttonStyleData: ButtonStyleData(height: 48.h, padding: EdgeInsets.symmetric(horizontal: 16.w), decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.r), border: Border.all(color: const Color(0xFFE2E8F0)), color: const Color(0xFFF8FAFC))),
      ),
    );
  }

  Widget _buildDatePicker(AppLocalizations l10n) {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(context: context, initialDate: _selectedDate ?? DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
        if (date != null) setState(() => _selectedDate = date);
      },
      child: Container(
        height: 48.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.r), border: Border.all(color: const Color(0xFFE2E8F0)), color: const Color(0xFFF8FAFC)),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(_selectedDate == null ? l10n.chooseDate : DateFormat('yyyy/MM/dd').format(_selectedDate!), style: GoogleFonts.cairo(fontSize: 14.sp)),
          const Icon(Icons.calendar_today_rounded, color: Color(0xFF64748B), size: 20),
        ]),
      ),
    );
  }

  Widget _buildTimePickerField(AppLocalizations l10n, bool isStart) {
    final time = isStart ? _startTime : _endTime;
    return InkWell(
      onTap: () async {
        final picked = await showTimePicker(context: context, initialTime: time ?? TimeOfDay.now());
        if (picked != null) setState(() { if (isStart) _startTime = picked; else _endTime = picked; });
      },
      child: Container(
        height: 48.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.r), border: Border.all(color: const Color(0xFFE2E8F0)), color: const Color(0xFFF8FAFC)),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(time == null ? l10n.chooseTime : time.format(context), style: GoogleFonts.cairo(fontSize: 14.sp)),
          const Icon(Icons.access_time_rounded, color: Color(0xFF64748B), size: 20),
        ]),
      ),
    );
  }

  Widget _buildStudentsField() {
    return TextField(
      controller: _studentsCountController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        filled: true, fillColor: const Color(0xFFF8FAFC),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.r), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10.r), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
      ),
    );
  }

  void _handleUpdate() {
    if (_levelId == null || _courseId == null || _selectedDate == null || _startTime == null || _endTime == null || _studentsCountController.text.isEmpty) {
      return;
    }

    final formattedStartTime = '${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}:00';
    final formattedEndTime = '${_endTime!.hour.toString().padLeft(2, '0')}:${_endTime!.minute.toString().padLeft(2, '0')}:00';

    final updatedModel = ExamRequestModel(
      courseId: _courseId!,
      levelId: _levelId!,
      examType: _reservationType == 3 ? 0 : 1,
      examDate: _selectedDate!,
      dayName: DateFormat('E').format(_selectedDate!),
      startTime: formattedStartTime,
      endTime: formattedEndTime,
      registeredStudentsCount: int.tryParse(_studentsCountController.text) ?? 0,
    );


    widget.onUpdate(updatedModel);
  }
}
