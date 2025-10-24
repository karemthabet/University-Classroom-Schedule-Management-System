import 'package:flutter/material.dart';

class GeneralLoading extends StatelessWidget {
  final double size;
  final Color? color;

  const GeneralLoading({
    super.key,
    double? size,
    this.color,
  }) : size = size ?? 40;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: CircularProgressIndicator(
          strokeWidth: 3,
          valueColor: AlwaysStoppedAnimation<Color>(
            color ?? Theme.of(context).primaryColor,
          ),
        ),
      ),
    );
  }
}
