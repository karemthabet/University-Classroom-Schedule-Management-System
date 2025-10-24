import 'package:intl/intl.dart';

String formatDateTime(String isoTime) {
    try {
      final dateTime = DateTime.parse(isoTime).toLocal();
      final now = DateTime.now();
      final difference = now.difference(dateTime).inDays;

      if (difference == 0 && dateTime.day == now.day) {
        return DateFormat('hh:mm a').format(dateTime);
      } else if (difference == 1 ||
          (now.day - dateTime.day == 1 && now.month == dateTime.month)) {
        return 'Yesterday';
      } else {
        return DateFormat('MMM d').format(dateTime);
      }
    } catch (_) {
      return '';
    }
  }