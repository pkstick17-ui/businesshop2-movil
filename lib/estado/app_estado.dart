import 'package:flutter/foundation.dart';

import '../datos/repositorio.dart';
import '../modelos/municipio.dart';

/// Estado global sencillo de la app.
///
/// [municipio] es un ValueNotifier: cuando cambia su valor, todas las
/// pantallas que lo escuchan con un ValueListenableBuilder se vuelven a
/// dibujar solas (Inicio, Buscar, Emergencias y Perfil).
class AppEstado {
  static final ValueNotifier<Municipio?> municipio =
      ValueNotifier<Municipio?>(null);

  static void elegirMunicipio(Municipio nuevo) {
    municipio.value = nuevo;
    // Se guarda en la tabla "ajustes" para recordarlo al volver a abrir la app.
    Repositorio.guardarAjuste('municipio_id', '${nuevo.id}');
  }
}
