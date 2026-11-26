import 'package:flutter/material.dart';

import '../../tema/colores.dart';
import '../../tema/tipografia.dart';

/// Renglón de menú con emoji, texto y flecha ">", como
/// "🏘️ Cambiar municipio" o "📄 Términos y condiciones".
class FilaOpcion extends StatelessWidget {
  final String emoji;
  final String titulo;
  final String? subtitulo;
  final VoidCallback onTap;

  const FilaOpcion({
    super.key,
    required this.emoji,
    required this.titulo,
    this.subtitulo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColores.white,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: AppTexto.cuerpo.copyWith(fontSize: 17)),
                    if (subtitulo != null) Text(subtitulo!, style: AppTexto.meta),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColores.muted),
            ],
          ),
        ),
      ),
    );
  }
}
