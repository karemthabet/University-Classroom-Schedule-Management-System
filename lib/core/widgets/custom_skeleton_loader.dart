import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

class CustomSkeletonizer extends StatelessWidget {
  final bool isLoading; // هل البيانات بتتحمل؟
  final Widget child; // الواجهة الأصلية
  final Duration shimmerDuration; // سرعة الحركة الرمادية (اختياري)

  const CustomSkeletonizer({
    super.key,
    required this.isLoading,
    required this.child,
    this.shimmerDuration = const Duration(milliseconds: 1500),
  });

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: isLoading, // لو true → شغّل الـ shimmer
      effect: ShimmerEffect(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        duration: shimmerDuration,
      ),
      child: child, // هو ده اللي بيتحول تلقائيًا لـ skeleton
    );
  }
}
