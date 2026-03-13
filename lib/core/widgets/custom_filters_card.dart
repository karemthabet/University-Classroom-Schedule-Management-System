import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/app_drop_down_field.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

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
              Text(AppLocalizations.of(context)!.filters, style: labelStyle),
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
                  hint: AppLocalizations.of(context)!.allFaculties,
                ),
                const Spacer(flex: 2),
              ] else
                const SizedBox.shrink(),
              _buildFixedWidthDropdown(
                context,
                label: AppLocalizations.of(context)!.capacity,
                items: capacities,
                hint: AppLocalizations.of(context)!.allCapacity,
              ),
              const Spacer(flex: 2),
              _buildFixedWidthDropdown(
                context,
                label: AppLocalizations.of(context)!.types,
                items: types,
                hint: AppLocalizations.of(context)!.allTypes,
              ),

              if (showFaculties)
                const SizedBox.shrink()
              else ...[
                const Spacer(flex: 2),
                _buildFixedWidthDropdown(
                  context,
                  label: AppLocalizations.of(context)!.state,
                  items: states,
                  hint: AppLocalizations.of(context)!.allState,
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
                  label: AppLocalizations.of(context)!.state,
                  items: states,
                  hint: AppLocalizations.of(context)!.allState,
                ),
                const Spacer(flex: 2),
              ] else
                const SizedBox.shrink(),
              _buildFixedWidthDropdown(
                context,
                label: AppLocalizations.of(context)!.day,
                items: days,
                hint: AppLocalizations.of(context)!.allDays,
              ),
              const Spacer(flex: 2),
              _buildFixedWidthDropdown(
                context,
                label: AppLocalizations.of(context)!.timePeriod,
                items: periods,
                hint: AppLocalizations.of(context)!.allTimes,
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
