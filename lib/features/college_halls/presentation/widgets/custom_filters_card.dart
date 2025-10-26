import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/app_drop_down_field.dart';

class CustomFiltersCard extends StatelessWidget {
  const CustomFiltersCard({super.key});

  @override
  Widget build(BuildContext context) {
    final capacities = [
      'All Capacity',
      'Small (Less than 100)',
      'Medium (100-150)',
      'Large (More than 150)',
    ];
    final types = ['All Types', 'Lecture Hall', 'Lab', 'Drawing Hall'];
    final states = ['All State', 'Empty', 'Occupied', 'Shared'];
    final days = [
      'All Days',
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
    ];
    final periods = ['All time', '8:45 AM', '10:30 AM', '12:30 PM', '2:20 PM'];
    final levels = ['Level 1', 'Level 2', 'Level 3'];

    TextStyle labelStyle = AppTextStyles.titleLarge(
      context,
    ).copyWith(fontWeight: FontWeight.w600, color: Colors.black87);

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
        children: [
          Row(
            children: [
              SvgPicture.asset('assets/icons/Subtract.svg'),
              12.pw,
              Text(
                'Filters',
                style: AppTextStyles.titleLarge(
                  context,
                ).copyWith(fontWeight: FontWeight.w600, color: Colors.black87),
              ),
            ],
          ),
          16.ph,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Capacity', style: labelStyle),
                          const SizedBox(height: 6),
                          AppDropdownField<String>(
                            value: null,
                            hintText: 'Select capacity',
                            items: capacities
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                            onChanged: (_) {},
                          ),
                        ],
                      ),
                    ),
                    135.pw,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Type', style: labelStyle),
                          const SizedBox(height: 6),
                          AppDropdownField<String>(
                            value: null,
                            hintText: 'Select type',
                            items: types
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                            onChanged: (_) {},
                          ),
                        ],
                      ),
                    ),
                    135.pw,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('State', style: labelStyle),
                          const SizedBox(height: 6),
                          AppDropdownField<String>(
                            value: null,
                            hintText: 'Select state',
                            items: states
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                            onChanged: (_) {},
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                16.ph,
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Day', style: labelStyle),
                          const SizedBox(height: 6),
                          AppDropdownField<String>(
                            value: null,
                            hintText: 'Select day',
                            items: days
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                            onChanged: (_) {},
                          ),
                        ],
                      ),
                    ),
                    135.pw,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Time Period', style: labelStyle),
                          const SizedBox(height: 6),
                          AppDropdownField<String>(
                            value: null,
                            hintText: 'Select period',
                            items: periods
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                            onChanged: (_) {},
                          ),
                        ],
                      ),
                    ),
                    135.pw,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Level', style: labelStyle),
                          const SizedBox(height: 6),
                          AppDropdownField<String>(
                            value: null,
                            hintText: 'Select level',
                            items: levels
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                            onChanged: (_) {},
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
