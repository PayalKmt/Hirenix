import 'package:url_launcher/url_launcher.dart';
import 'api_service.dart';

class OAuthService {
  static Future<void> signInWithGoogle() async {
    await _openUrl('${ApiService.baseUrl}/auth/google');
  }

  static Future<void> signInWithLinkedIn() async {
    await _openUrl('${ApiService.baseUrl}/auth/linkedin');
  }

  static Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      throw Exception(
        'Could not open browser for authentication. '
        'Please open this URL manually in your browser:\n$url',
      );
    }
  }
}
