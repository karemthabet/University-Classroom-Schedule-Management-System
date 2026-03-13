import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/detail_item_widget.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/dialog_action_buttons.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/dialog_header.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/hall_selection_dialog.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class AssignHallDialog extends StatefulWidget {
  final String faculty;
  final int capacity;
  final String type;
  final String time;
  final String day;
  final Function(String) onAssign;

  const AssignHallDialog({
    super.key,
    required this.faculty,
    required this.capacity,
    required this.type,
    required this.time,
    required this.day,
    required this.onAssign,
  });

  @override
  State<AssignHallDialog> createState() => _AssignHallDialogState();
}

class _AssignHallDialogState extends State<AssignHallDialog> {
  String? _selectedHall;
  final List<Map<String, dynamic>> _availableHalls = [
    {'number': '6204', 'capacity': 100},
    {'number': '1101', 'capacity': 150},
    {'number': '3101', 'capacity': 200},
    {'number': '6202', 'capacity': 100},
  ];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFF5F6F7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: SizedBox(
        width: 600,
        height: 492,
        child: Stack(
          children: [
            DialogHeader(
              title: AppLocalizations.of(context)!.assignHallToRequest,
              onClose: () => Navigator.of(context).pop(),
            ),

            Positioned(
              left: 24,
              top: 77,
              child: Text(
                widget.faculty,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF061023),
                  height: 1.375,
                ),
              ),
            ),

            Positioned(
              left: 82.5,
              top: 123,
              child: SizedBox(
                width: 435,
                height: 122,
                child: Column(
                  children: [
                    SizedBox(
                      height: 50,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          DetailItemWidget(
                            icon: Icons.people_outline,
                            label: AppLocalizations.of(context)!.capacity1,
                            value: '${widget.capacity}',
                            iconSize: 40,
                            labelSize: 16,
                            valueSize: 16,
                          ),
                          DetailItemWidget(
                            icon: Icons.door_front_door_outlined,
                            label: AppLocalizations.of(context)!.type,
                            value: widget.type,
                            iconSize: 40,
                            labelSize: 16,
                            valueSize: 16,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    SizedBox(
                      height: 48,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          DetailItemWidget(
                            icon: Icons.access_time_outlined,
                            label: AppLocalizations.of(context)!.time,
                            value: widget.time,
                            iconSize: 40,
                            labelSize: 16,
                            valueSize: 16,
                          ),
                          DetailItemWidget(
                            icon: Icons.calendar_today_outlined,
                            label: AppLocalizations.of(context)!.day,
                            value: widget.day,
                            iconSize: 40,
                            labelSize: 16,
                            valueSize: 16,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Positioned(
              left: 42.5,
              top: 293,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.hall,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF061023),
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _showHallSelectionDialog,
                    child: Container(
                      width: 515,
                      height: 56,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F1F1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFCECECE)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _selectedHall != null
                                  ? 'Hall $_selectedHall Capacity (${_getHallCapacity(_selectedHall!)})'
                                  : AppLocalizations.of(
                                      context,
                                    )!.searchForFaculty,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: _selectedHall != null
                                    ? const Color(0xFF061023)
                                    : const Color(0xFF7E7E7E),
                              ),
                            ),
                            const Icon(
                              Icons.arrow_drop_down,
                              color: Color(0xFF7E7E7E),
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Positioned(
              left: 103,
              top: 413,
              child: DialogActionButtons(
                onCancel: () => Navigator.of(context).pop(),
                onAssign: () {
                  widget.onAssign(_selectedHall!);
                  Navigator.of(context).pop();
                },
                isAssignEnabled: _selectedHall != null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showHallSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) => HallSelectionDialog(
        availableHalls: _availableHalls,
        onHallSelected: (hallNumber) {
          setState(() {
            _selectedHall = hallNumber;
          });
        },
      ),
    );
  }

  int _getHallCapacity(String hallNumber) {
    final hall = _availableHalls.firstWhere(
      (h) => h['number'] == hallNumber,
      orElse: () => {'capacity': 0},
    );
    return hall['capacity'];
  }
}
