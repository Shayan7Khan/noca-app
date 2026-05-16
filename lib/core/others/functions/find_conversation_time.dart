import 'package:noca/core/others/logger_customizations/custom_logger.dart';
import 'package:intl/intl.dart';

class ConversationTime {
  final log = CustomLogger(className: "ConversationTime");
  String timeAgoSinceDate(String dateString, {bool numericDates = true}) {
    DateTime notificationDate =
        DateFormat("MM-dd-yyyy hh:mm a").parse(dateString);
    final date2 = DateTime.now();
    List<String> date = dateString.split(" ");
    final difference = date2.difference(notificationDate);
    if (difference.inDays >= 2) {
      // Define the input format
      DateFormat inputFormat = DateFormat('MM-dd-yyyy');

      // Parse the date string into a DateTime object
      DateTime dateTime = inputFormat.parse(date.first);

      // Define the output format
      DateFormat outputFormat = DateFormat('MMM d, yyyy');

      // Format the DateTime object into the desired format
      String formattedDateString = outputFormat.format(dateTime);
      return formattedDateString;
    } else if ((difference.inDays / 7).floor() >= 1) {
      return (numericDates) ? '1 w ago' : 'Last week';
    } else if (difference.inDays >= 2) {
      return DateFormat("MMM d, yyyy").format(notificationDate);
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inHours >= 2 ||
        difference.inHours >= 1 ||
        difference.inMinutes > 1) {
      return DateFormat("hh:mm a").format(notificationDate);
    } else if (difference.inMinutes <= 1) {
      return "now";
    } else {
      return 'now';
    }
  }
}
