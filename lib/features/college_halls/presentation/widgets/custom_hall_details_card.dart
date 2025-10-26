import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/general_button.dart';

class CustomHallDetailsCard extends StatelessWidget {
  const CustomHallDetailsCard({
    super.key,
    required this.hallNumber,
    required this.capacity,
    required this.type,
    required this.faculty,
    required this.location,
  });
  final String hallNumber;
  final String capacity;
  final String type;
  final String faculty;
  final String location;
  @override
  Widget build(BuildContext context) {
    final labelStyle = AppTextStyles.titleMedium(
      context,
    ).copyWith(fontWeight: FontWeight.w500, color: Colors.black87);

    final valueStyle = AppTextStyles.bodyMedium(
      context,
    ).copyWith(color: Colors.grey[700], fontWeight: FontWeight.w400);

    Widget infoRow(String iconPath, String label, String value) {
      return Row(
        children: [
          SvgPicture.asset(
            iconPath,
            width: 18,
            height: 18,
            colorFilter: const ColorFilter.mode(
              Colors.black54,
              BlendMode.srcIn,
            ),
          ),
          8.pw,
          Text('$label: ', style: labelStyle),
          4.pw,
          Expanded(
            child: Text(
              value,
              style: valueStyle,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hall $hallNumber',
            style: AppTextStyles.titleLarge(
              context,
            ).copyWith(fontWeight: FontWeight.bold, color: Colors.black),
          ),
          16.ph,
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                infoRow('assets/icons/users.svg', 'Capacity', capacity),
                16.ph,
                infoRow('assets/icons/type.svg', 'Type', type),
                16.ph,
                infoRow('assets/icons/faculty.svg', 'Faculty', faculty),
                16.ph,
                infoRow('assets/icons/location.svg', 'Location', location),
              ],
            ),
          ),
          18.ph,
          Center(
            child: GeneralButton(
              text: 'View',
              width: 170,
              isFullWidth: false,
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }
}
