import 'package:flutter/material.dart';
<<<<<<< HEAD
import 'package:flutter_screenutil/flutter_screenutil.dart';
=======
>>>>>>> login/AddNewAdmin

class GeneralLoading extends StatelessWidget {
  final double size;
  final Color? color;

<<<<<<< HEAD
  GeneralLoading({
    super.key,
    double? size,
    this.color,
  }) : size = size ?? 40.w;
=======
  const GeneralLoading({
    super.key,
    double? size,
    this.color,
  }) : size = size ?? 40;
>>>>>>> login/AddNewAdmin

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: CircularProgressIndicator(
<<<<<<< HEAD
          strokeWidth: 3.w,
=======
          strokeWidth: 3,
>>>>>>> login/AddNewAdmin
          valueColor: AlwaysStoppedAnimation<Color>(
            color ?? Theme.of(context).primaryColor,
          ),
        ),
      ),
    );
  }
}
