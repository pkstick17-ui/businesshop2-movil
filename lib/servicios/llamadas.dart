import 'package:url_launcher/url_launcher.dart';

/// Abre la app de teléfono con el número marcado (paquete url_launcher).
/// La app no llama sola: el usuario confirma en su marcador.
class Llamadas {
  static Future<bool> llamar(String numero) async {
    final String limpio = numero.replaceAll(RegExp(r'[^0-9+]'), '');
    final Uri uri = Uri(scheme: 'tel', path: limpio);
    try {
      return await launchUrl(uri);
    } catch (_) {
      return false;
    }
  }
}
