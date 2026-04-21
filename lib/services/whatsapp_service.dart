import 'package:url_launcher/url_launcher.dart';

class WhatsAppService {
  Future<void> openChat(String phone, {String message = 'Hello'}) async {
    final uri = Uri.parse(
      'https://wa.me/$phone?text=${Uri.encodeComponent(message)}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
