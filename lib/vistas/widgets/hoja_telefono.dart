import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../servicios/llamadas.dart';
import '../../tema/colores.dart';
import '../../tema/tipografia.dart';

/// Hoja con dos opciones para un teléfono: "Llamar" (abre el marcador con
/// url_launcher) o "Copiar número" (portapapeles).
Future<void> mostrarOpcionesTelefono(
  BuildContext context, {
  required String titulo,
  required String telefono,
}) async {
  // Se toma antes del await para no usar el context después.
  final ScaffoldMessengerState mensajero = ScaffoldMessenger.of(context);

  final String? accion = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColores.white,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(titulo, textAlign: TextAlign.center, style: AppTexto.h3),
              const SizedBox(height: 2),
              Text(telefono, style: AppTexto.meta),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                leading: const Icon(Icons.call_rounded, color: AppColores.blue),
                title: const Text('Llamar', style: AppTexto.cuerpo),
                onTap: () => Navigator.pop(context, 'llamar'),
              ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                leading: const Icon(Icons.copy_rounded, color: AppColores.blue),
                title: const Text('Copiar número', style: AppTexto.cuerpo),
                onTap: () => Navigator.pop(context, 'copiar'),
              ),
            ],
          ),
        ),
      );
    },
  );

  if (accion == 'llamar') {
    final bool abrio = await Llamadas.llamar(telefono);
    if (!abrio) {
      mensajero.hideCurrentSnackBar();
      mensajero.showSnackBar(
        SnackBar(content: Text('No se pudo abrir el marcador. Número: $telefono')),
      );
    }
  } else if (accion == 'copiar') {
    await Clipboard.setData(ClipboardData(text: telefono.replaceAll(' ', '')));
    mensajero.hideCurrentSnackBar();
    mensajero.showSnackBar(
      SnackBar(content: Text('Número copiado: $titulo · $telefono')),
    );
  }
}
