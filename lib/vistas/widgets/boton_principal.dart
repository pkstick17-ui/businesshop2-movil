import 'package:flutter/material.dart';

import '../../tema/colores.dart';
import '../../tema/tipografia.dart';

/// Botón grande y redondeado.
/// Por defecto usa Blue (acción primaria) con texto blanco y el estilo
/// tipográfico "Botón" (15 px · 700). Al presionarlo se oscurece hacia
/// Dark blue (variantes de acción).
class BotonPrincipal extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;

  /// Ícono de Material a la izquierda del texto (opcional).
  final IconData? icono;

  /// Cualquier widget a la izquierda del texto, por ejemplo el cuadrito "G".
  final Widget? prefijo;

  final Color color;
  final Color colorTexto;

  /// Muestra una ruedita de carga y desactiva el botón.
  final bool cargando;

  /// true = ocupa todo el ancho disponible.
  final bool anchoCompleto;

  const BotonPrincipal({
    super.key,
    required this.texto,
    required this.onPressed,
    this.icono,
    this.prefijo,
    this.color = AppColores.blue,
    this.colorTexto = AppColores.white,
    this.cargando = false,
    this.anchoCompleto = true,
  });

  @override
  Widget build(BuildContext context) {
    final ButtonStyle estilo = FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: colorTexto,
      disabledBackgroundColor: color,
      disabledForegroundColor: colorTexto,
      overlayColor: AppColores.darkBlue,
      elevation: 0,
      minimumSize: anchoCompleto ? const Size.fromHeight(54) : const Size(0, 50),
      padding: const EdgeInsets.symmetric(horizontal: 28),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
      textStyle: AppTexto.boton,
    );

    return FilledButton(
      onPressed: cargando ? null : onPressed,
      style: estilo,
      child: _contenido(),
    );
  }

  Widget _contenido() {
    Widget? izquierda;
    if (cargando) {
      izquierda = SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2.5, color: colorTexto),
      );
    } else if (prefijo != null) {
      izquierda = prefijo;
    } else if (icono != null) {
      izquierda = Icon(icono, size: 22, color: colorTexto);
    }

    if (izquierda == null) {
      return Text(texto, maxLines: 1, overflow: TextOverflow.ellipsis);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        izquierda,
        const SizedBox(width: 10),
        Flexible(
          child: Text(texto, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
