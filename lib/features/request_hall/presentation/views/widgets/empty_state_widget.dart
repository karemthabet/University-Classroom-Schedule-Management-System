import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/helper/extensions.dart';

class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          100.ph,
          Icon(
            Icons.inbox_outlined,
            size: 64.w,
            color: const Color(0xFF7E7E7E),
          ),
          16.ph,
          Text(
            'No requests found',
            style: AppTextStyles.bodyMedium(
              context,
            ).copyWith(color: const Color(0xFF7E7E7E)),
          ),
        ],
      ),
    );
  }
}
