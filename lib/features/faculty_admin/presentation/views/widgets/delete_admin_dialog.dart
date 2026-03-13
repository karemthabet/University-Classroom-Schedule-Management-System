import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class DeleteAdminDialog extends StatefulWidget {
  final String adminName;
  final VoidCallback onDelete;
  final VoidCallback onCancel;

  const DeleteAdminDialog({
    super.key,
    required this.adminName,
    required this.onDelete,
    required this.onCancel,
  });

  @override
  State<DeleteAdminDialog> createState() => _DeleteAdminDialogState();
}

class _DeleteAdminDialogState extends State<DeleteAdminDialog> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final baseTextStyle = GoogleFonts.poppins();

    return Dialog(
      backgroundColor: const Color(0xFFF5F6F7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        width: 500,
        height: 270,
        padding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            Positioned(
              right: 16,
              top: 16,
              child: GestureDetector(
                onTapDown: (_) => setState(() => _isPressed = true),
                onTapUp: (_) => setState(() => _isPressed = false),
                onTapCancel: () => setState(() => _isPressed = false),
                onTap: widget.onCancel,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 100),
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: _isPressed
                        ? const Color(0xFFD2E3FC)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.close,
                    color: _isPressed
                        ? const Color(0xFF1A73E8)
                        : const Color(0xFF7E7E7E),
                    size: 18,
                  ),
                ),
              ),
            ),

            Positioned(
              left: 16,
              top: 22,
              child: Text(
                AppLocalizations.of(context)!.deleteFacultyAdmin,
                style: baseTextStyle.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF061023),
                  height: 1.4,
                ),
              ),
            ),

            Positioned(
              left: 16,
              right: 16,
              top: 98,
              child: Text(
                'Are you sure you want to delete ${widget.adminName}? This action cannot be undone.',
                style: baseTextStyle.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF7E7E7E),
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            Positioned(
              left: 53,
              right: 53,
              bottom: 24,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 171,
                    height: 56,
                    child: OutlinedButton(
                      onPressed: widget.onCancel,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFCECECE)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.cancel,
                        style: baseTextStyle.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF061023),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(
                    width: 171,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: widget.onDelete,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD4183D),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.deleteAccount,
                        style: baseTextStyle.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFFF5F6F7),
                        ),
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
}
