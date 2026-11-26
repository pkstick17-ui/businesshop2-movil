import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../servicios/sesion.dart';
import '../tema/colores.dart';
import '../tema/tipografia.dart';
import 'widgets/avatar_emoji.dart';
import 'widgets/boton_principal.dart';

/// "Continuar con celular": número de 10 dígitos + código de 6 dígitos.
///
/// MODO DEMOSTRACIÓN: no hay servidor de SMS, así que el código se genera en
/// el celular (Random.secure) y se muestra en pantalla. Las reglas sí son
/// las reales: el código vence en 5 minutos y solo hay 3 intentos.
class ViewIniciarSesion extends StatefulWidget {
  const ViewIniciarSesion({super.key});

  /// Abre la pantalla y devuelve true si se inició sesión.
  static Future<bool> abrir(BuildContext context) async {
    final bool? ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const ViewIniciarSesion()),
    );
    return ok ?? false;
  }

  @override
  State<ViewIniciarSesion> createState() => _ViewIniciarSesionState();
}

class _ViewIniciarSesionState extends State<ViewIniciarSesion> {
  static const int _maxIntentos = 3;
  static const Duration _vigencia = Duration(minutes: 5);

  final TextEditingController _numero = TextEditingController();
  final TextEditingController _codigoEscrito = TextEditingController();

  String? _codigo; // null = todavía no se pide el código
  DateTime? _venceEn;
  int _intentos = 0;
  String? _error;
  bool _guardando = false;
  Timer? _reloj;

  @override
  void dispose() {
    _reloj?.cancel();
    _numero.dispose();
    _codigoEscrito.dispose();
    super.dispose();
  }

  Duration get _restante {
    final DateTime? vence = _venceEn;
    if (vence == null) return Duration.zero;
    final Duration r = vence.difference(DateTime.now());
    return r.isNegative ? Duration.zero : r;
  }

  void _enviarCodigo() {
    final String numero = _numero.text.trim();
    // Validación de entrada: exactamente 10 dígitos.
    if (!RegExp(r'^\d{10}$').hasMatch(numero)) {
      setState(() => _error = 'Escribe tu número de 10 dígitos.');
      return;
    }
    FocusScope.of(context).unfocus();
    _reloj?.cancel();
    _reloj = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    setState(() {
      _codigo = Sesion.generarCodigo();
      _venceEn = DateTime.now().add(_vigencia);
      _intentos = 0;
      _error = null;
      _codigoEscrito.clear();
    });
  }

  void _cambiarNumero() {
    _reloj?.cancel();
    setState(() {
      _codigo = null;
      _venceEn = null;
      _error = null;
      _codigoEscrito.clear();
    });
  }

  Future<void> _verificar() async {
    if (_codigo == null) return;
    if (_restante == Duration.zero) {
      setState(() => _error = 'El código venció. Pide uno nuevo.');
      return;
    }
    if (_codigoEscrito.text != _codigo) {
      _intentos++;
      if (_intentos >= _maxIntentos) {
        // Se anula el código: hay que pedir otro.
        _cambiarNumero();
        setState(() => _error = 'Demasiados intentos. Pide un código nuevo.');
      } else {
        setState(() {
          _error = 'Código incorrecto. Te quedan ${_maxIntentos - _intentos} intentos.';
        });
      }
      return;
    }

    setState(() => _guardando = true);
    try {
      await Sesion.iniciar(_numero.text.trim());
      _reloj?.cancel();
      if (!mounted) return;
      final String oculto = Sesion.enmascarar(_numero.text.trim());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✅ Sesión iniciada con $oculto')),
      );
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _guardando = false;
        _error = 'No se pudo guardar la sesión. Intenta de nuevo.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool pidiendoCodigo = _codigo != null;

    return Scaffold(
      backgroundColor: AppColores.white,
      appBar: AppBar(title: const Text('Continuar con celular')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 48),
        children: [
          const Center(child: AvatarEmoji(emoji: '📱', tamano: 76, circular: true)),
          const SizedBox(height: 18),
          Text(
            pidiendoCodigo ? 'Escribe el código' : 'Tu número de celular',
            textAlign: TextAlign.center,
            style: AppTexto.h2,
          ),
          const SizedBox(height: 6),
          Text(
            pidiendoCodigo
                ? 'Lo enviamos al ${Sesion.enmascarar(_numero.text.trim())}'
                : 'Te enviaremos un código de 6 dígitos. Sin contraseñas.',
            textAlign: TextAlign.center,
            style: AppTexto.cuerpo.copyWith(color: AppColores.muted),
          ),
          const SizedBox(height: 24),
          if (!pidiendoCodigo) ..._pasoNumero() else ..._pasoCodigo(),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: AppTexto.meta.copyWith(color: AppColores.alerta),
            ),
          ],
          const SizedBox(height: 24),
          const Text(
            '🔒 Tu sesión se guarda cifrada en el celular (Android Keystore). '
            'Nunca guardamos contraseñas.',
            textAlign: TextAlign.center,
            style: AppTexto.meta,
          ),
        ],
      ),
    );
  }

  List<Widget> _pasoNumero() {
    return [
      TextField(
        controller: _numero,
        autofocus: true,
        keyboardType: TextInputType.phone,
        // Solo se aceptan dígitos y máximo 10.
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(10),
        ],
        style: AppTexto.cuerpo,
        onSubmitted: (_) => _enviarCodigo(),
        decoration: _decoracion('10 dígitos, ej. 9191234567', Icons.smartphone_outlined),
      ),
      const SizedBox(height: 18),
      BotonPrincipal(texto: 'Enviar código', onPressed: _enviarCodigo),
    ];
  }

  List<Widget> _pasoCodigo() {
    final Duration r = _restante;
    final String reloj =
        '${r.inMinutes}:${(r.inSeconds % 60).toString().padLeft(2, '0')}';

    return [
      // Aviso de demostración (llamada informativa: Soft blue).
      Container(
        padding: const EdgeInsets.all(14),
        decoration: const BoxDecoration(
          color: AppColores.softBlue,
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
        child: Column(
          children: [
            Text(
              'Modo demostración',
              style: AppTexto.boton.copyWith(color: AppColores.navy),
            ),
            const SizedBox(height: 4),
            const Text(
              'Aquí no se envía un SMS real. Tu código es:',
              textAlign: TextAlign.center,
              style: AppTexto.meta,
            ),
            const SizedBox(height: 4),
            Text(
              _codigo!,
              style: AppTexto.h2.copyWith(color: AppColores.darkBlue, letterSpacing: 6),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      TextField(
        controller: _codigoEscrito,
        autofocus: true,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(6),
        ],
        style: AppTexto.h3.copyWith(letterSpacing: 8),
        onSubmitted: (_) => _verificar(),
        decoration: _decoracion('······', Icons.pin_outlined),
      ),
      const SizedBox(height: 8),
      Text(
        r == Duration.zero ? 'El código venció' : 'El código vence en $reloj',
        textAlign: TextAlign.center,
        style: AppTexto.meta,
      ),
      const SizedBox(height: 18),
      BotonPrincipal(
        texto: 'Verificar',
        cargando: _guardando,
        onPressed: _verificar,
      ),
      const SizedBox(height: 6),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextButton(
            onPressed: _guardando ? null : _cambiarNumero,
            child: Text('Cambiar número', style: AppTexto.boton.copyWith(color: AppColores.blue)),
          ),
          TextButton(
            onPressed: _guardando ? null : _enviarCodigo,
            child: Text('Reenviar código', style: AppTexto.boton.copyWith(color: AppColores.blue)),
          ),
        ],
      ),
    ];
  }

  /// Campo de formulario: White con borde Border; foco en Blue.
  InputDecoration _decoracion(String pista, IconData icono) {
    return InputDecoration(
      hintText: pista,
      hintStyle: AppTexto.cuerpo.copyWith(color: AppColores.muted),
      prefixIcon: Icon(icono, size: 24, color: AppColores.muted),
      filled: true,
      fillColor: AppColores.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 14),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: AppColores.border),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: AppColores.blue, width: 2),
      ),
    );
  }
}
