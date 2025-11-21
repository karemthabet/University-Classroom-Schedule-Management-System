import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/app_drop_down_field.dart';

class CustomFiltersCard extends StatelessWidget {
  final List<String>? faculties;
  final List<String> capacities;
  final List<String> types;
  final List<String> states;
  final List<String> days;
  final List<String> periods;
  final bool showFaculties;

  const CustomFiltersCard({
    super.key,
    this.faculties,
    required this.capacities,
    required this.types,
    required this.states,
    required this.days,
    required this.periods,

    this.showFaculties = false,
  });

  @override
  Widget build(BuildContext context) {
    final TextStyle labelStyle = AppTextStyles.titleLarge(
      context,
    ).copyWith(fontWeight: FontWeight.w600, color: Colors.black87);

    return Container(
      padding: EdgeInsets.all(24.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              SvgPicture.asset('assets/icons/Subtract.svg'),
              12.w.pw,
              Text('Filters', style: labelStyle),
            ],
          ),
          16.h.ph,
          Row(
            children: [
              const Spacer(flex: 1),
              if (showFaculties) ...[
                _buildFixedWidthDropdown(
                  context,
                  label: 'Faculties',
                  items: faculties ?? [],
                  hint: 'All Faculties',
                ),
                const Spacer(flex: 2),
              ] else
                const SizedBox.shrink(),
              _buildFixedWidthDropdown(
                context,
                label: 'Capacity',
                items: capacities,
                hint: 'All Capacity',
              ),
              const Spacer(flex: 2),
              _buildFixedWidthDropdown(
                context,
                label: 'Types',
                items: types,
                hint: 'All Types',
              ),

              if (showFaculties)
                const SizedBox.shrink()
              else ...[
                const Spacer(flex: 2),
                _buildFixedWidthDropdown(
                  context,
                  label: 'State',
                  items: states,
                  hint: 'All State',
                ),
              ],
              const Spacer(flex: 1),
            ],
          ),
          16.h.ph,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Spacer(flex: 1),
              if (showFaculties) ...[
                _buildFixedWidthDropdown(
                  context,
                  label: 'State',
                  items: states,
                  hint: 'All State',
                ),
                const Spacer(flex: 2),
              ] else
                const SizedBox.shrink(),
              _buildFixedWidthDropdown(
                context,
                label: 'Day',
                items: days,
                hint: 'All Days',
              ),
              const Spacer(flex: 2),
              _buildFixedWidthDropdown(
                context,
                label: 'Time Period',
                items: periods,
                hint: 'All Times',
              ),
              if (!showFaculties)
                const Spacer(flex: 6)
              else
                const Spacer(flex: 1),
              const SizedBox.shrink(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFixedWidthDropdown(
    BuildContext context, {
    required String label,
    required List<String> items,
    required String hint,
  }) {
    final TextStyle labelStyle = AppTextStyles.titleLarge(
      context,
    ).copyWith(fontWeight: FontWeight.w600, color: Colors.black87);
    return SizedBox(
      width: 260.w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: labelStyle),
          6.h.ph,
          AppDropdownField<String>(
            enabled: true,
            value: null,
            hintText: hint,
            items: items
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (_) {},
          ),
        ],
      ),
    );
  }
}
