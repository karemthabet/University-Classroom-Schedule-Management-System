import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/widgets/general_button.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class DeleteHallPopup extends StatelessWidget {
  final String hallName;
  final VoidCallback onDelete;

  const DeleteHallPopup({
    super.key,
    required this.hallName,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
      backgroundColor: Colors.white,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 500.w),
        child: Padding(
          padding: EdgeInsets.all(24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.deleteHall,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: Colors.black54),
                  ),
                ],
              ),
              20.h.ph,
              Text(
                'Are you sure you want to delete $hallName ? This action cannot be undone.',
                style: TextStyle(fontSize: 13.sp, color: Colors.black87),
              ),
              30.h.ph,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: GeneralButton(
                      text: AppLocalizations.of(context)!.cancel,
                      backgroundColor: const Color(0xffF3F3F3),
                      textColor: Colors.black,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  32.w.pw,
                  Expanded(
                    child: GeneralButton(
                      text: AppLocalizations.of(context)!.deleteAccount,
                      backgroundColor: const Color(0xffD92D20),
                      onPressed: () {
                        Navigator.pop(context);
                        onDelete();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
