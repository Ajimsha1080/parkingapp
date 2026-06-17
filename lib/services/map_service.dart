import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart' show kIsWeb, debugDefaultTargetPlatformOverride, defaultTargetPlatform, TargetPlatform;

class MapService {
  /// Opens the external map app for navigation to specific coordinates
  static Future<void> openNavigation(double lat, double lng) async {
    Uri uri;
    
    if (kIsWeb) {
      // Web: Open Google Maps in a new tab
      uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      // Android: Google Maps intent
      uri = Uri.parse('google.navigation:q=$lat,$lng');
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      // iOS: Apple Maps
      uri = Uri.parse('http://maps.apple.com/?daddr=$lat,$lng');
    } else {
      // Fallback for Desktop/Others
      uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    }

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      // Final fallback to web browser link
      final fallbackUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
      await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
    }
  }
}
