import "package:flutter/foundation.dart";
import 'package:intl/intl.dart';

class DateTimeService {
  static formateDate(DateTime? dateTime) {
    final dateFormat = DateFormat.yMd();
    if (dateTime != null) return dateFormat.format(dateTime);
  }

  String timeAgoSinceDate(String dateString,
      {bool numericDates = true, bool fromPost = false}) {
    try {
      DateTime notificationDate =
          DateFormat("dd MMM, yy hh:mm:ss a").parse(dateString);
      final currentDate = DateTime.now();
      final difference = currentDate.difference(notificationDate);

      if (difference.inDays >= 365) {
        int years = (difference.inDays / 365).floor();
        return numericDates
            ? '$years y ago'
            : (years == 1 ? 'Last year' : '$years years ago');
      } else if (difference.inDays >= 30) {
        int months = (difference.inDays / 30).floor();
        return numericDates
            ? '$months mo ago'
            : (months == 1 ? 'Last month' : '$months months ago');
      } else if (difference.inDays >= 7) {
        int weeks = (difference.inDays / 7).floor();
        return numericDates
            ? '$weeks w ago'
            : (weeks == 1 ? 'Last week' : '$weeks weeks ago');
      } else if (difference.inDays >= 1) {
        return numericDates
            ? '${difference.inDays} d ago'
            : '${difference.inDays} days ago';
      } else if (difference.inHours >= 1) {
        return numericDates
            ? '${difference.inHours} h ago'
            : '${difference.inHours} hours ago';
      } else if (difference.inMinutes >= 1) {
        return numericDates
            ? '${difference.inMinutes} m ago'
            : '${difference.inMinutes} minutes ago';
      } else if (difference.inSeconds >= 1) {
        return numericDates
            ? '${difference.inSeconds} s ago'
            : '${difference.inSeconds} seconds ago';
      } else {
        return 'just now';
      }
    } catch (e) {
      debugPrint("Error in timeAgoSinceDate ($dateString): $e");
      return 'just now';
    }
  }
}
