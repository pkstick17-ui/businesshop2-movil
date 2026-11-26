import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Recurso multimedia de audio (paquete audioplayers).
/// Reproduce assets/audio/alerta.wav y hace vibrar el celular.
class Sonidos {
  static final AudioPlayer _reproductor = AudioPlayer();

  static Future<void> alerta() async {
    try {
      await HapticFeedback.heavyImpact();
      await _reproductor.stop();
      // AssetSource busca dentro de la carpeta "assets/".
      await _reproductor.play(AssetSource('audio/alerta.wav'));
    } catch (_) {
      // Si el audio falla, la alerta visual sigue funcionando.
    }
  }
}
