import 'package:flutter/material.dart';

enum SnackBarType { success, error, warning, info }

enum SnackBarPosition {
  top,
  topLeft,
  topRight,
  bottom,
  bottomLeft,
  bottomRight,
}

class AppSnackBar {
  static OverlayEntry? _currentOverlay;

  static void show(
    BuildContext context,
    String message, {
    SnackBarType type = SnackBarType.info,
    Duration duration = const Duration(seconds: 2),
    SnackBarPosition position = SnackBarPosition.top,
    bool dismissible = true,
    VoidCallback? onTap,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    _currentOverlay?.remove();
    _currentOverlay = null;

    final config = _getConfig(type);
    final overlay = Overlay.of(context);

    _currentOverlay = OverlayEntry(
      builder: (context) => _PositionedSnackBar(
        position: position,
        child: _AnimatedSnackBar(
          config: config,
          message: message,
          duration: duration,
          dismissible: dismissible,
          onTap: onTap,
          actionLabel: actionLabel,
          onAction: onAction,
          onDismiss: () {
            _currentOverlay?.remove();
            _currentOverlay = null;
          },
        ),
      ),
    );

    overlay.insert(_currentOverlay!);
  }

  static void success(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 2),
    SnackBarPosition position = SnackBarPosition.top,
  }) => show(
    context,
    message,
    type: SnackBarType.success,
    duration: duration,
    position: position,
  );

  static void error(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 2),
    SnackBarPosition position = SnackBarPosition.top,
  }) => show(
    context,
    message,
    type: SnackBarType.error,
    duration: duration,
    position: position,
  );

  static void warning(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 2),
    SnackBarPosition position = SnackBarPosition.top,
  }) => show(
    context,
    message,
    type: SnackBarType.warning,
    duration: duration,
    position: position,
  );

  static void info(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
    SnackBarPosition position = SnackBarPosition.top,
  }) => show(
    context,
    message,
    type: SnackBarType.info,
    duration: duration,
    position: position,
  );

  static void dismiss() {
    _currentOverlay?.remove();
    _currentOverlay = null;
  }

  static _SnackBarConfig _getConfig(SnackBarType type) {
    switch (type) {
      case SnackBarType.success:
        return _SnackBarConfig(
          bgColor: const Color(0xFF10B981),
          icon: Icons.check_circle_rounded,
          iconBgColor: const Color(0xFF059669),
        );
      case SnackBarType.error:
        return _SnackBarConfig(
          bgColor: const Color(0xFFEF4444),
          icon: Icons.error_rounded,
          iconBgColor: const Color(0xFFDC2626),
        );
      case SnackBarType.warning:
        return _SnackBarConfig(
          bgColor: const Color(0xFFF59E0B),
          icon: Icons.warning_rounded,
          iconBgColor: const Color(0xFFD97706),
        );
      case SnackBarType.info:
        return _SnackBarConfig(
          bgColor: const Color(0xFF3B82F6),
          icon: Icons.info_rounded,
          iconBgColor: const Color(0xFF2563EB),
        );
    }
  }
}

class _SnackBarConfig {
  final Color bgColor;
  final IconData icon;
  final Color iconBgColor;

  _SnackBarConfig({
    required this.bgColor,
    required this.icon,
    required this.iconBgColor,
  });
}

class _PositionedSnackBar extends StatelessWidget {
  final SnackBarPosition position;
  final Widget child;

  const _PositionedSnackBar({required this.position, required this.child});

  @override
  Widget build(BuildContext context) {
    double? top, bottom, left, right;
    const margin = 20.0;

    switch (position) {
      case SnackBarPosition.top:
        top = margin;
        left = 0;
        right = 0;
        break;
      case SnackBarPosition.topLeft:
        top = margin;
        left = margin;
        break;
      case SnackBarPosition.topRight:
        top = margin;
        right = margin;
        break;
      case SnackBarPosition.bottom:
        bottom = margin;
        left = 0;
        right = 0;
        break;
      case SnackBarPosition.bottomLeft:
        bottom = margin;
        left = margin;
        break;
      case SnackBarPosition.bottomRight:
        bottom = margin;
        right = margin;
        break;
    }

    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child:
          position == SnackBarPosition.top ||
              position == SnackBarPosition.bottom
          ? Center(child: child)
          : child,
    );
  }
}

class _AnimatedSnackBar extends StatefulWidget {
  final _SnackBarConfig config;
  final String message;
  final Duration duration;
  final bool dismissible;
  final VoidCallback? onTap;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onDismiss;

  const _AnimatedSnackBar({
    required this.config,
    required this.message,
    required this.duration,
    required this.dismissible,
    required this.onDismiss,
    this.onTap,
    this.actionLabel,
    this.onAction,
  });

  @override
  State<_AnimatedSnackBar> createState() => _AnimatedSnackBarState();
}

class _AnimatedSnackBarState extends State<_AnimatedSnackBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _controller.forward();

    Future.delayed(widget.duration, () {
      if (mounted && !_isHovered) _dismiss();
    });
  }

  void _dismiss() async {
    await _controller.reverse();
    widget.onDismiss();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: MouseRegion(
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            cursor: widget.onTap != null || widget.dismissible
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            child: GestureDetector(
              onTap: widget.onTap,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  constraints: const BoxConstraints(
                    maxWidth: 500,
                    minWidth: 300,
                  ),
                  decoration: BoxDecoration(
                    color: widget.config.bgColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: widget.config.bgColor.withOpacity(0.4),
                        blurRadius: _isHovered ? 20 : 15,
                        offset: const Offset(0, 4),
                        spreadRadius: _isHovered ? 2 : 0,
                      ),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      children: [
                        // شريط جانبي للزينة
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          child: Container(
                            width: 4,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.white.withOpacity(0.3),
                                  Colors.white.withOpacity(0.1),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // المحتوى
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              // أيقونة مع خلفية دائرية
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: widget.config.iconBgColor,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  widget.config.icon,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 14),
                              // الرسالة
                              Expanded(
                                child: Text(
                                  widget.message,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                    height: 1.4,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),
                              // زر الإجراء (اختياري)
                              if (widget.actionLabel != null &&
                                  widget.onAction != null) ...[
                                const SizedBox(width: 12),
                                TextButton(
                                  onPressed: () {
                                    widget.onAction!();
                                    _dismiss();
                                  },
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    backgroundColor: Colors.white.withOpacity(
                                      0.2,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: Text(
                                    widget.actionLabel!,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                              // زر الإغلاق (اختياري)
                              if (widget.dismissible) ...[
                                const SizedBox(width: 8),
                                IconButton(
                                  onPressed: _dismiss,
                                  icon: const Icon(Icons.close_rounded),
                                  color: Colors.white.withOpacity(0.9),
                                  iconSize: 20,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  splashRadius: 18,
                                  tooltip: 'Close',
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// مثال على الاستخدام:
///
/// AppSnackBar.success(context, 'تم الحفظ بنجاح!');
///
/// AppSnackBar.error(context, 'حدث خطأ أثناء العملية');
///
/// AppSnackBar.show(
///   context,
///   'هل تريد التراجع؟',
///   type: SnackBarType.warning,
///   position: SnackBarPosition.bottomRight,
///   actionLabel: 'تراجع',
///   onAction: () => print('تم التراجع'),
/// );
