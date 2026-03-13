import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

extension SpacingExtension on num {
  SizedBox get ph => SizedBox(height: toDouble().h);
  SizedBox get pw => SizedBox(width: toDouble().w);
}

class EmptyStateWidget extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final Color? iconColor;
  final double? iconSize;
  final EdgeInsets? padding;
  final Widget? action;

  const EmptyStateWidget({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.iconColor,
    this.iconSize,
    this.padding,
    this.action,
  });

  factory EmptyStateWidget.noHalls(
    BuildContext context, {
    String? facultyName,
    Widget? action,
  }) {
    return EmptyStateWidget(
      title: AppLocalizations.of(context)!.noHallsAvailable,
      message: facultyName != null
          ? 'There are no halls assigned to $facultyName yet.'
          : AppLocalizations.of(context)!.thereAreNoHallsAvailableAtTheMoment,
      icon: Icons.meeting_room_outlined,
      action: action,
    );
  }

  factory EmptyStateWidget.noSearchResults(
    BuildContext context, {
    String? query,
    Widget? action,
  }) {
    return EmptyStateWidget(
      title: AppLocalizations.of(context)!.noResultsFound,
      message: query != null
          ? 'No halls found matching "$query". Try a different search term.'
          : AppLocalizations.of(context)!.noResultsFoundForYourSearch,
      icon: Icons.search_off_rounded,
      action: action,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Padding(
      padding: padding ?? EdgeInsets.all(24.r),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: iconSize ?? 80.sp,
              color: iconColor ?? colorScheme.primary.withOpacity(0.3),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ),
            if (action != null) ...[const SizedBox(height: 24), action!],
          ],
        ),
      ),
    );
  }
}
