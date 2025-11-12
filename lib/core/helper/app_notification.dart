import 'package:flutter/material.dart';

enum NotificationType { success, error, warning, info }

class GeneralNotification {
  static void show(
    BuildContext context,
    String message, {
    NotificationType type = NotificationType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    Color bgColor;
    IconData icon;

    switch (type) {
      case NotificationType.success:
        bgColor = Colors.green;
        icon = Icons.check_circle_outline;
        break;
      case NotificationType.error:
        bgColor = Colors.redAccent;
        icon = Icons.error_outline;
        break;
      case NotificationType.warning:
        bgColor = Colors.orange;
        icon = Icons.warning_amber_rounded;
        break;
      case NotificationType.info:
      default:
        bgColor = Colors.blueAccent;
        icon = Icons.info_outline;
        break;
    }

    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (_) => Positioned(
        top: 50,
        right: 50,
        child: Material(
          color: Colors.transparent,
          child: AnimatedOpacity(
            opacity: 1.0,
            duration: const Duration(milliseconds: 300),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  )
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      message,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);

    Future.delayed(duration, () {
      overlayEntry.remove();
    });
  }

  static void success(BuildContext context, String message) =>
      show(context, message, type: NotificationType.success);

  static void error(BuildContext context, String message) =>
      show(context, message, type: NotificationType.error);

  static void warning(BuildContext context, String message) =>
      show(context, message, type: NotificationType.warning);

  static void info(BuildContext context, String message) =>
      show(context, message, type: NotificationType.info);
}
