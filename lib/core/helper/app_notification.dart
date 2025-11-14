import 'package:flutter/material.dart';
import 'package:overlay_support/overlay_support.dart';

enum NotificationType { success, error, warning, info }

class NotificationService {
  NotificationService._private();
  static final NotificationService I = NotificationService._private();

  static const _typeColors = {
    NotificationType.success: Colors.green,
    NotificationType.error: Colors.red,
    NotificationType.warning: Colors.orange,
    NotificationType.info: Colors.blue,
  };

  static const _typeIcons = {
    NotificationType.success: Icons.check_circle_outline,
    NotificationType.error: Icons.error_outline,
    NotificationType.warning: Icons.warning_amber_outlined,
    NotificationType.info: Icons.info_outline,
  };

  void show({
    required BuildContext context,
    required String title,
    String? subtitle,
    NotificationType type = NotificationType.info,
    Duration duration = const Duration(seconds: 3),
    bool dismissible = true,
    bool rtl = true, // لدعم القراءة من اليمين لليسار
    VoidCallback? onTap,
    Widget? leading, // أيقونة مخصصة
    Widget? trailing, // زر/إجراء صغير
  }) {
    final bg = _typeColors[type] ?? Colors.blue;
    final icon = leading ??
        Icon(_typeIcons[type], color: Colors.white, size: 22);

    // نستخدم Directionality لضمان RTL عند الحاجة
    showSimpleNotification(
      GestureDetector(
        onTap: onTap,
        child: Directionality(
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          child: SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 2, left: 8, right: 8),
                    child: CircleAvatar(
                      backgroundColor: bg.withOpacity(0.2),
                      child: icon,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            fontSize: 15,
                          ),
                        ),
                        if (subtitle != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              subtitle,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
      background: bg,
      autoDismiss: dismissible,
      duration: duration,
      slideDismissDirection: DismissDirection.horizontal,
    );
  }

  // اختصارات لكل نوع
  void success(
    BuildContext context, {
    required String title,
    String? subtitle,
    Duration duration = const Duration(seconds: 2),
    VoidCallback? onTap,
  }) {
    show(
      context: context,
      title: title,
      subtitle: subtitle,
      type: NotificationType.success,
      duration: duration,
      onTap: onTap,
    );
  }

  void error(
    BuildContext context, {
    required String title,
    String? subtitle,
    Duration duration = const Duration(seconds: 4),
    VoidCallback? onTap,
  }) {
    show(
      context: context,
      title: title,
      subtitle: subtitle,
      type: NotificationType.error,
      duration: duration,
      onTap: onTap,
    );
  }

  void warning(
    BuildContext context, {
    required String title,
    String? subtitle,
    Duration duration = const Duration(seconds: 3),
    VoidCallback? onTap,
  }) {
    show(
      context: context,
      title: title,
      subtitle: subtitle,
      type: NotificationType.warning,
      duration: duration,
      onTap: onTap,
    );
  }

  void info(
    BuildContext context, {
    required String title,
    String? subtitle,
    Duration duration = const Duration(seconds: 2),
    VoidCallback? onTap,
  }) {
    show(
      context: context,
      title: title,
      subtitle: subtitle,
      type: NotificationType.info,
      duration: duration,
      onTap: onTap,
    );
  }
}
