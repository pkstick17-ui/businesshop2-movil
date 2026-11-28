import 'package:flutter/material.dart';

import '../tema/colores.dart';
import '../tema/tipografia.dart';

/// Un título con su párrafo dentro de un texto legal.
class SeccionLegal {
  final String titulo;
  final String texto;

  const SeccionLegal(this.titulo, this.texto);
}

/// Pantalla de texto simple para "Términos y condiciones" y
/// "Política de privacidad". El contenido es de ejemplo.
class ViewTextoLegal extends StatelessWidget {
  final String titulo;
  final List<SeccionLegal> secciones;

  const ViewTextoLegal({super.key, required this.titulo, required this.secciones});

  static void abrirTerminos(BuildContext context) {
    _abrir(context, 'Términos y condiciones', _terminos);
  }

  static void abrirPrivacidad(BuildContext context) {
    _abrir(context, 'Política de privacidad', _privacidad);
  }

  static void _abrir(BuildContext context, String titulo, List<SeccionLegal> secciones) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ViewTextoLegal(titulo: titulo, secciones: secciones),
      ),
    );
  }

  /// Texto largo: subtítulos en H3 y párrafos en Cuerpo (lectura continua).
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColores.white,
      appBar: AppBar(title: Text(titulo)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        children: [
          for (final SeccionLegal s in secciones) ...[
            Text(s.titulo, style: AppTexto.h3),
            const SizedBox(height: 6),
            Text(s.texto, style: AppTexto.cuerpo),
            const SizedBox(height: 20),
          ],
          const Text('BusinessSHOP v1.1.0', style: AppTexto.meta),
        ],
      ),
    );
  }
}

const List<SeccionLegal> _terminos = [
  SeccionLegal(
    '1. ¿Qué es BusinessSHOP?',
    'BusinessSHOP es una aplicación para encontrar productos, negocios y números '
        'de emergencia de tu municipio.',
  ),
  SeccionLegal(
    '2. Uso de la aplicación',
    'Puedes explorar sin cuenta. Para publicar productos o registrar un negocio '
        'necesitas iniciar sesión con Google o con tu número de celular.',
  ),
  SeccionLegal(
    '3. Publicaciones',
    'Cada vendedor es responsable de la información, precios y disponibilidad '
        'de lo que publica. BusinessSHOP no vende directamente ningún producto.',
  ),
  SeccionLegal(
    '4. Contenido no permitido',
    'No se permite publicar productos ilegales, información falsa o contenido '
        'ofensivo. Las publicaciones que no cumplan podrán ser eliminadas.',
  ),
  SeccionLegal(
    '5. Cambios',
    'Estos términos pueden actualizarse. Si continúas usando la app después de '
        'un cambio, aceptas la versión nueva.',
  ),
];

const List<SeccionLegal> _privacidad = [
  SeccionLegal(
    '1. Ubicación',
    'Solo se lee cuando tocas "Detectar mi ubicación" y mientras la app está '
        'abierta. Se usa en el momento para sugerirte el municipio más cercano y '
        'no se guarda.',
  ),
  SeccionLegal(
    '2. Cámara y fotos',
    'Las fotos de tus productos se guardan en la carpeta privada de la app en '
        'tu celular. Al eliminar una publicación también se borra su foto.',
  ),
  SeccionLegal(
    '3. Datos de tu cuenta',
    'Si inicias sesión, guardamos solo tu número de celular y un token de sesión, '
        'cifrados con el almacén seguro de Android (Keystore). No usamos contraseñas.',
  ),
  SeccionLegal(
    '4. Uso de la información',
    'Tus datos se usan únicamente para el funcionamiento de la app. No los '
        'vendemos ni los compartimos con terceros, y no se copian a respaldos en la nube.',
  ),
  SeccionLegal(
    '5. Tus derechos',
    'Puedes cerrar sesión y eliminar tus publicaciones en cualquier momento desde '
        'Mi perfil.',
  ),
];
