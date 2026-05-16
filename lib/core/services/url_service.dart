import 'package:url_launcher/url_launcher.dart';

class UrlService {
  static launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
      return true;
    } else {
      return false;
    }
  }

  Future<void> launchPhoneDialer(String contactNumber) async {
    final Uri phoneUri = Uri(scheme: "tel", path: contactNumber);
    try {
      if (await canLaunchUrl(phoneUri)) await launchUrl(phoneUri);
    } catch (error) {
      throw ("Cannot dial");
    }
  }
}
