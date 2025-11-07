import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HallSelectionDialog extends StatelessWidget {
  final List<Map<String, dynamic>> availableHalls;
  final Function(String) onHallSelected;

  const HallSelectionDialog({
    super.key,
    required this.availableHalls,
    required this.onHallSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: SizedBox(
        width: 474,
        height: 184,
        child: ListView.builder(
          itemCount: availableHalls.length,
          itemBuilder: (context, index) {
            final hall = availableHalls[index];
            return GestureDetector(
              onTap: () {
                onHallSelected(hall['number']);
                Navigator.of(context).pop();
              },
              child: Container(
                width: 474,
                height: 40,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: const Color(0xFFE1E1E1),
                      width: index < availableHalls.length - 1 ? 1 : 0,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      Text(
                        'Hall ${hall['number']} Capacity (${hall['capacity']})',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF171616),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
