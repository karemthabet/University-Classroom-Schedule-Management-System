// lib/features/requests/presentation/views/widgets/edit_request_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/features/requests/data/models/requeste_model.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_type_model.dart';
import 'package:whatsapp/features/request_hall/data/models/day_model.dart';
import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class EditRequestDialog extends StatefulWidget {
  final RequestModel request;
  final List<HallTypeModel> hallTypes;
  final List<DayModel> days;
  final List<TimeSlotModel> timeSlots;
  final Function(String, int, int, int, int) onUpdate;

  const EditRequestDialog({
    super.key,
    required this.request,
    required this.hallTypes,
    required this.days,
    required this.timeSlots,
    required this.onUpdate,
  });

  @override
  State<EditRequestDialog> createState() => _EditRequestDialogState();
}

class _EditRequestDialogState extends State<EditRequestDialog> {
  late TextEditingController _purposeController;
  late TextEditingController _capacityController;

  int? _selectedHallTypeId;
  int? _selectedDayId;
  int? _selectedTimeSlotId;

  @override
  void initState() {
    super.initState();
    _purposeController = TextEditingController(text: widget.request.purpose);
    _capacityController = TextEditingController(
      text: widget.request.capacity.toString(),
    );

    // Find IDs from names
    _selectedHallTypeId = widget.hallTypes
        .firstWhere((type) => type.typeName == widget.request.hallTypeName)
        .typeId;
    _selectedDayId = widget.days
        .firstWhere((day) => day.name == widget.request.dayName)
        .id;

    // Find time slot ID by matching with the first slot in the request
    if (widget.request.timeSlots.isNotEmpty) {
      _selectedTimeSlotId = widget.timeSlots.firstWhere(
        (slot) => slot.id == widget.request.timeSlots.first.id,
        orElse: () => widget.timeSlots.first,
      ).id;
    } else {
      _selectedTimeSlotId = widget.timeSlots.first.id;
    }
  }

  @override
  void dispose() {
    _purposeController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  bool get _isValid {
    return _purposeController.text.trim().isNotEmpty &&
        _capacityController.text.trim().isNotEmpty &&
        _selectedHallTypeId != null &&
        _selectedDayId != null &&
        _selectedTimeSlotId != null;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB).withOpacity(0.08),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.edit_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.editRequest,
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppLocalizations.of(
                            context,
                          )!.updateYourBookingDetails,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    color: const Color(0xFF64748B),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Purpose
                    _buildLabel(AppLocalizations.of(context)!.purpose),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _purposeController,
                      decoration: _inputDecoration(
                        AppLocalizations.of(context)!.enterPurpose,
                      ),
                      style: GoogleFonts.inter(fontSize: 14),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 20),

                    // Hall Type
                    _buildLabel(AppLocalizations.of(context)!.hallType),
                    const SizedBox(height: 8),
                    _buildDropdown<int>(
                      value: _selectedHallTypeId,
                      hint: AppLocalizations.of(context)!.selectHallType,
                      items: widget.hallTypes.map((type) {
                        return DropdownMenuItem<int>(
                          value: type.typeId,
                          child: Row(
                            children: [
                              const Icon(
                                Icons.category_rounded,
                                size: 16,
                                color: Color(0xFF64748B),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                type.typeName,
                                style: GoogleFonts.inter(fontSize: 14),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedHallTypeId = value;
                        });
                      },
                    ),
                    const SizedBox(height: 20),

                    // Day
                    _buildLabel(AppLocalizations.of(context)!.day),
                    const SizedBox(height: 8),
                    _buildDropdown<int>(
                      value: _selectedDayId,
                      hint: AppLocalizations.of(context)!.selectDay,
                      items: widget.days.map((day) {
                        return DropdownMenuItem<int>(
                          value: day.id,
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_rounded,
                                size: 16,
                                color: Color(0xFF64748B),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                day.name,
                                style: GoogleFonts.inter(fontSize: 14),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedDayId = value;
                        });
                      },
                    ),
                    const SizedBox(height: 20),

                    // Time Slot
                    _buildLabel(AppLocalizations.of(context)!.timeSlot),
                    const SizedBox(height: 8),
                    _buildDropdown<int>(
                      value: _selectedTimeSlotId,
                      hint: AppLocalizations.of(context)!.selectTimeSlot,
                      items: widget.timeSlots.map((slot) {
                        return DropdownMenuItem<int>(
                          value: slot.id,
                          child: Row(
                            children: [
                              const Icon(
                                Icons.access_time_rounded,
                                size: 16,
                                color: Color(0xFF64748B),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${slot.startTime} - ${slot.endTime}',
                                style: GoogleFonts.inter(fontSize: 14),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedTimeSlotId = value;
                        });
                      },
                    ),
                    const SizedBox(height: 20),

                    // Capacity
                    _buildLabel(AppLocalizations.of(context)!.capacity),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _capacityController,
                      decoration: _inputDecoration(
                        AppLocalizations.of(context)!.enterCapacity,
                      ),
                      style: GoogleFonts.inter(fontSize: 14),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF64748B),
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.cancel,
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _isValid
                          ? () {
                              widget.onUpdate(
                                _purposeController.text.trim(),
                                _selectedHallTypeId!,
                                _selectedDayId!,
                                _selectedTimeSlotId!,
                                int.parse(_capacityController.text.trim()),
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                        disabledBackgroundColor: const Color(0xFFE2E8F0),
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.updateRequest,
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                      ),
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

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF0F172A),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(
        fontSize: 14,
        color: const Color(0xFF94A3B8),
      ),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  Widget _buildDropdown<T>({
    required T? value,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required Function(T?) onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      hint: Text(
        hint,
        style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF94A3B8)),
      ),
      items: items,
      onChanged: onChanged,
      decoration: _inputDecoration(''),
      style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF0F172A)),
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
      dropdownColor: Colors.white,
      isExpanded: true,
    );
  }
}
