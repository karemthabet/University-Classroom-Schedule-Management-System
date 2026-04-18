import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/app_snack_bar.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_type_model.dart';
import 'package:whatsapp/features/request_hall/data/models/day_model.dart';
import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_request_model.dart';
import 'package:whatsapp/features/requests/data/services/request_service.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class RequestHallBody extends StatefulWidget {
  const RequestHallBody({super.key});

  @override
  State<RequestHallBody> createState() => _RequestHallBodyState();
}

class _RequestHallBodyState extends State<RequestHallBody> {
  final TextEditingController _doctorNameController = TextEditingController();
  final TextEditingController _subjectNameController = TextEditingController();
  final TextEditingController _capacityController = TextEditingController();
  late final RequestsService _service;

  List<String> get _purposeOptions => [
    AppLocalizations.of(context)!.midterm,
    AppLocalizations.of(context)!.finalText,
    AppLocalizations.of(context)!.conference,
    AppLocalizations.of(context)!.studySchedule,
  ];

  String? _selectedPurpose;
  HallTypeModel? _selectedHallType;
  DayModel? _selectedDay;
  TimeSlotModel? _selectedTimeSlot;

  List<HallTypeModel> _hallTypes = [];
  List<DayModel> _days = [];
  List<TimeSlotModel> _timeSlots = [];

  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  bool _isLoadingTypes = true;
  bool _isLoadingDays = true;
  bool _isLoadingSlots = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _service = RequestsService(getIt<ApiService>());
    _loadAllData();
  }

  @override
  void dispose() {
    _doctorNameController.dispose();
    _subjectNameController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      await Future.wait([_loadHallTypes(), _loadDays(), _loadTimeSlots()]);
      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) setState(() { _isLoading = false; _hasError = true; _errorMessage = e.toString(); });
    }
  }

  Future<void> _loadHallTypes() async {
    final types = await _service.getAllTypes();
    if (mounted) setState(() { _hallTypes = types; _isLoadingTypes = false; });
  }

  Future<void> _loadDays() async {
    final days = await _service.getAllDays();
    if (mounted) setState(() { _days = days; _isLoadingDays = false; });
  }

  Future<void> _loadTimeSlots() async {
    final slots = await _service.getAllSlots();
    if (mounted) setState(() { _timeSlots = slots; _isLoadingSlots = false; });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const primaryBlue = Color(0xFF2C6D9E);
    const backgroundGray = Color(0xFFF8FAFC);

    if (_isLoading) return const Center(child: CircularProgressIndicator(color: primaryBlue));
    if (_hasError) return _buildErrorState(l10n);

    return Scaffold(
      backgroundColor: backgroundGray,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 32.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(l10n, primaryBlue),
            SizedBox(height: 32.h),
            
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      _buildSectionCard(
                        title: l10n.courseInformation,
                        icon: Icons.school_outlined,
                        child: Column(
                          children: [
                            _buildPurposeDropdown(l10n),
                            SizedBox(height: 24.h),
                            Row(
                              children: [
                                Expanded(child: _buildTextField(label: l10n.doctorName, controller: _doctorNameController, hint: l10n.enterDoctorName, icon: Icons.person_outline)),
                                SizedBox(width: 24.w),
                                Expanded(child: _buildTextField(label: l10n.subjectName, controller: _subjectNameController, hint: l10n.enterSubjectName, icon: Icons.book_outlined)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 24.h),
                      _buildSectionCard(
                        title: 'التوقيت والمقر',
                        icon: Icons.event_available_outlined,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(child: _buildModelDropdown<DayModel>(label: l10n.day, value: _selectedDay, items: _days, itemLabel: (d) => d.name, hint: l10n.chooseDay, onChanged: (v) => setState(() => _selectedDay = v))),
                                SizedBox(width: 24.w),
                                Expanded(child: _buildModelDropdown<TimeSlotModel>(label: l10n.timePeriod, value: _selectedTimeSlot, items: _timeSlots, itemLabel: (s) => s.displayTime, hint: l10n.chooseTimeSlot, onChanged: (v) => setState(() => _selectedTimeSlot = v))),
                              ],
                            ),
                            SizedBox(height: 24.h),
                            Row(
                              children: [
                                Expanded(child: _buildModelDropdown<HallTypeModel>(label: l10n.hallType, value: _selectedHallType, items: _hallTypes, itemLabel: (t) => t.typeName, hint: l10n.chooseHallType, onChanged: (v) => setState(() => _selectedHallType = v))),
                                SizedBox(width: 24.w),
                                Expanded(child: _buildTextField(label: l10n.capacity, controller: _capacityController, hint: 'عدد الطلاب المتوقع', keyboardType: TextInputType.number, icon: Icons.people_outline)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 32.w),
                Expanded(
                  flex: 1,
                  child: _buildSummaryCard(l10n, primaryBlue),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.newHallRequest, style: GoogleFonts.cairo(fontSize: 32.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
        Text(l10n.fillInTheDetailsBelowToRequestAHallFromA, style: GoogleFonts.cairo(fontSize: 16.sp, color: const Color(0xFF64748B))),
      ],
    );
  }

  Widget _buildSectionCard({required String title, required IconData icon, required Widget child}) {
    return Container(
      padding: EdgeInsets.all(32.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(padding: EdgeInsets.all(10.w), decoration: BoxDecoration(color: const Color(0xFF2C6D9E).withOpacity(0.1), borderRadius: BorderRadius.circular(12.r)), child: Icon(icon, color: const Color(0xFF2C6D9E), size: 24.sp)),
              SizedBox(width: 16.w),
              Text(title, style: GoogleFonts.cairo(fontSize: 20.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
            ],
          ),
          SizedBox(height: 32.h),
          child,
        ],
      ),
    );
  }

  Widget _buildTextField({required String label, required TextEditingController controller, required String hint, TextInputType? keyboardType, required IconData icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.cairo(fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
        SizedBox(height: 10.h),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: GoogleFonts.cairo(),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20.sp),
            hintText: hint,
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFF2C6D9E), width: 2)),
          ),
        ),
      ],
    );
  }

  Widget _buildPurposeDropdown(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.purpose, style: GoogleFonts.cairo(fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
        SizedBox(height: 10.h),
        DropdownButtonFormField<String>(
          value: _selectedPurpose,
          items: _purposeOptions.map((p) => DropdownMenuItem(value: p, child: Text(p, style: GoogleFonts.cairo()))).toList(),
          onChanged: (v) => setState(() => _selectedPurpose = v),
          decoration: InputDecoration(
            hintText: l10n.choosePurpose,
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFF2C6D9E), width: 2)),
          ),
        ),
      ],
    );
  }

  Widget _buildModelDropdown<T>({required String label, required T? value, required List<T> items, required String Function(T) itemLabel, required String hint, required ValueChanged<T?> onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.cairo(fontSize: 14.sp, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
        SizedBox(height: 10.h),
        DropdownButtonFormField<T>(
          value: value,
          items: items.map((i) => DropdownMenuItem(value: i, child: Text(itemLabel(i), style: GoogleFonts.cairo()))).toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Color(0xFF2C6D9E), width: 2)),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(AppLocalizations l10n, Color color) {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ملخص الطلب', style: GoogleFonts.cairo(color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.bold)),
          SizedBox(height: 24.h),
          _buildSummaryRow('الغرض', _selectedPurpose ?? '--'),
          _buildSummaryRow('الدكتور', _doctorNameController.text.isEmpty ? '--' : _doctorNameController.text),
          _buildSummaryRow('المادة', _subjectNameController.text.isEmpty ? '--' : _subjectNameController.text),
          _buildSummaryRow('اليوم', _selectedDay?.name ?? '--'),
          _buildSummaryRow('الوقت', _selectedTimeSlot?.displayTime ?? '--'),
          _buildSummaryRow('السعة', _capacityController.text.isEmpty ? '--' : _capacityController.text),
          SizedBox(height: 32.h),
          SizedBox(
            width: double.infinity,
            height: 56.h,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submitRequest,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2C6D9E),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                elevation: 0,
              ),
              child: _isSubmitting ? const CircularProgressIndicator(color: Colors.white) : Text(l10n.sendRequest, style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16.sp)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.cairo(color: const Color(0xFF94A3B8), fontSize: 13.sp)),
          Text(value, style: GoogleFonts.cairo(color: Colors.white, fontSize: 13.sp, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildErrorState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Colors.red, size: 64.sp),
          SizedBox(height: 16.h),
          Text(l10n.failedToLoadData, style: GoogleFonts.cairo(fontSize: 18.sp, fontWeight: FontWeight.bold)),
          TextButton(onPressed: _loadAllData, child: Text(l10n.retry)),
        ],
      ),
    );
  }

  void _resetForm() {
    _doctorNameController.clear();
    _subjectNameController.clear();
    _capacityController.clear();
    setState(() { _selectedPurpose = null; _selectedHallType = null; _selectedDay = null; _selectedTimeSlot = null; });
  }

  Future<void> _submitRequest() async {
    if (!_validateForm()) return;
    setState(() => _isSubmitting = true);
    try {
      final request = HallRequestModel(
        purpose: _selectedPurpose!,
        hallTypeId: _selectedHallType!.typeId,
        dayId: _selectedDay!.id,
        timeSlotId: _selectedTimeSlot!.id,
        capacity: int.parse(_capacityController.text.trim()),
        instName: _doctorNameController.text.trim(),
        subjectName: _subjectNameController.text.trim(),
      );
      final success = await _service.createHallRequest(request);
      if (success) {
        AppSnackBar.success(context, AppLocalizations.of(context)!.requestSubmittedSuccessfully);
        _resetForm();
      } else {
        AppSnackBar.error(context, AppLocalizations.of(context)!.failedToSubmitRequest);
      }
    } catch (e) { AppSnackBar.error(context, 'Error: $e'); }
    finally { setState(() => _isSubmitting = false); }
  }

  bool _validateForm() {
    if (_selectedPurpose == null) { AppSnackBar.warning(context, AppLocalizations.of(context)!.pleaseSelectPurpose); return false; }
    if (_doctorNameController.text.trim().isEmpty) { AppSnackBar.warning(context, AppLocalizations.of(context)!.pleaseEnterDoctorName); return false; }
    if (_subjectNameController.text.trim().isEmpty) { AppSnackBar.warning(context, AppLocalizations.of(context)!.pleaseEnterSubjectName); return false; }
    if (_capacityController.text.trim().isEmpty) { AppSnackBar.warning(context, AppLocalizations.of(context)!.pleaseEnterCapacity); return false; }
    if (_selectedHallType == null) { AppSnackBar.warning(context, AppLocalizations.of(context)!.pleaseSelectHallType); return false; }
    if (_selectedDay == null) { AppSnackBar.warning(context, AppLocalizations.of(context)!.pleaseSelectDay); return false; }
    if (_selectedTimeSlot == null) { AppSnackBar.warning(context, AppLocalizations.of(context)!.pleaseSelectTimeSlot); return false; }
    return true;
  }
}
