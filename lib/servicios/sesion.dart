import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Sesión del usuario.
///
/// El token de sesión se guarda con flutter_secure_storage, que lo cifra con
/// una llave del Android Keystore. Nunca se guarda en texto plano ni en la
/// base de datos SQLite.
class Sesion {
  static const FlutterSecureStorage _almacen = FlutterSecureStorage();
  static const String _claveToken = 'token_sesion';
  static const String _claveTelefono = 'telefono';

  /// Número de celular de la sesión activa (null = sin sesión).
  static final ValueNotifier<String?> telefono = ValueNotifier<String?>(null);

  static bool get activa => telefono.value != null;

  /// Lee la sesión guardada al abrir la app.
  static Future<void> cargar() async {
    try {
      final String? token = await _almacen.read(key: _claveToken);
      final String? numero = await _almacen.read(key: _claveTelefono);
      telefono.value = (token != null && numero != null) ? numero : null;
    } catch (_) {
      // Si el almacén no se puede leer (por ejemplo, tras restaurar un
      // respaldo), se trata como sesión cerrada.
      telefono.value = null;
    }
  }

  static Future<void> iniciar(String numero) async {
    await _almacen.write(key: _claveToken, value: generarToken());
    await _almacen.write(key: _claveTelefono, value: numero);
    telefono.value = numero;
  }

  static Future<void> cerrar() async {
    await _almacen.delete(key: _claveToken);
    await _almacen.delete(key: _claveTelefono);
    telefono.value = null;
  }

  /// Token aleatorio de 256 bits generado con un generador criptográfico.
  static String generarToken() {
    final Random aleatorio = Random.secure();
    final List<int> bytes = List<int>.generate(32, (_) => aleatorio.nextInt(256));
    return base64UrlEncode(bytes);
  }

  /// Código de verificación de 6 dígitos (simula el que llegaría por SMS).
  static String generarCodigo() {
    return (Random.secure().nextInt(900000) + 100000).toString();
  }

  /// 9191234567 -> 919 *** 4567 (no se muestra el número completo).
  static String enmascarar(String numero) {
    if (numero.length < 7) return numero;
    return '${numero.substring(0, 3)} *** ${numero.substring(numero.length - 4)}';
  }
}
