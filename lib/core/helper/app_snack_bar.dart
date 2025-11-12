import 'package:flutter/material.dart';

/// SnackBarType لتحديد نوع الرسالة
enum SnackBarType { success, error, warning, info }

/// AppSnackBar مخصصة للويب – تظهر في الأعلى بشكل احترافي
class AppSnackBar {
  static void show(
    BuildContext context,
    String message, {
    SnackBarType type = SnackBarType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    // تحديد اللون والرمز حسب نوع الرسالة
    Color bgColor;
    IconData icon;

    switch (type) {
      case SnackBarType.success:
        bgColor = Colors.green.shade600;
        icon = Icons.check_circle_outline;
        break;
      case SnackBarType.error:
        bgColor = Colors.red.shade600;
        icon = Icons.error_outline;
        break;
      case SnackBarType.warning:
        bgColor = Colors.orange.shade700;
        icon = Icons.warning_amber_rounded;
        break;
      case SnackBarType.info:
        bgColor = Colors.blueAccent.shade700;
        icon = Icons.info_outline;
        break;
    }

    final overlay = Overlay.of(context);

    // بناء الودجت المنبثق
    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 20,
        left: 0,
        right: 0,
        child: Center(
          child: AnimatedSlideSnack(
            color: bgColor,
            icon: icon,
            message: message,
            duration: duration,
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);

    Future.delayed(duration + const Duration(milliseconds: 300), () {
      overlayEntry.remove();
    });
  }

  /// اختصارات
  static void success(BuildContext context, String msg) =>
      show(context, msg, type: SnackBarType.success);

  static void error(BuildContext context, String msg) =>
      show(context, msg, type: SnackBarType.error);

  static void warning(BuildContext context, String msg) =>
      show(context, msg, type: SnackBarType.warning);

  static void info(BuildContext context, String msg) =>
      show(context, msg, type: SnackBarType.info);
}

/// ويدجت داخلية لعمل أنيميشن احترافية
class AnimatedSlideSnack extends StatefulWidget {
  final Color color;
  final IconData icon;
  final String message;
  final Duration duration;

  const AnimatedSlideSnack({
    super.key,
    required this.color,
    required this.icon,
    required this.message,
    required this.duration,
  });

  @override
  State<AnimatedSlideSnack> createState() => _AnimatedSlideSnackState();
}

class _AnimatedSlideSnackState extends State<AnimatedSlideSnack>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _controller.forward();

    Future.delayed(widget.duration, () {
      if (mounted) _controller.reverse();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _offsetAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            constraints: const BoxConstraints(maxWidth: 400),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.icon, color: Colors.white, size: 24),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    widget.message,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
