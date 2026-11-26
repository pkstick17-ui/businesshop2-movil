import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Cámara y galería (paquete image_picker).
///
/// La foto se reduce a 1280 px y calidad 80 % para que no pese de más, y se
/// copia a la carpeta privada de la app; en la BD solo se guarda su ruta.
class Fotos {
  static final ImagePicker _selector = ImagePicker();

  /// Devuelve la ruta de la foto guardada o null si el usuario canceló.
  static Future<String?> obtener(ImageSource origen) async {
    final XFile? archivo = await _selector.pickImage(
      source: origen,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 80,
    );
    if (archivo == null) return null;

    final Directory documentos = await getApplicationDocumentsDirectory();
    final Directory carpeta = Directory(p.join(documentos.path, 'fotos_productos'));
    if (!await carpeta.exists()) {
      await carpeta.create(recursive: true);
    }
    final String ext = p.extension(archivo.path).isEmpty ? '.jpg' : p.extension(archivo.path);
    final String destino = p.join(
      carpeta.path,
      'producto_${DateTime.now().millisecondsSinceEpoch}$ext',
    );
    await File(archivo.path).copy(destino);
    return destino;
  }
}
