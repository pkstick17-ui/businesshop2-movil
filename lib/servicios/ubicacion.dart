import 'package:geolocator/geolocator.dart';

import '../modelos/municipio.dart';

/// Motivos por los que no se pudo obtener la ubicación.
enum ProblemaUbicacion { gpsApagado, permisoNegado, permisoBloqueado, sinSenal }

class ResultadoUbicacion {
  final Municipio? municipio;
  final double? distanciaKm;
  final ProblemaUbicacion? problema;

  const ResultadoUbicacion.exito(this.municipio, this.distanciaKm) : problema = null;
  const ResultadoUbicacion.error(this.problema)
      : municipio = null,
        distanciaKm = null;
}

/// Sensor GPS (paquete geolocator).
///
/// Pide el permiso de ubicación en tiempo de ejecución, lee la posición UNA
/// vez y calcula el municipio más cercano. Las coordenadas no se guardan.
class ServicioUbicacion {
  static Future<ResultadoUbicacion> municipioMasCercano() async {
    // 1) ¿Está encendida la ubicación del celular?
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const ResultadoUbicacion.error(ProblemaUbicacion.gpsApagado);
    }

    // 2) Permiso en tiempo de ejecución (Android muestra el diálogo).
    LocationPermission permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }
    if (permiso == LocationPermission.denied) {
      return const ResultadoUbicacion.error(ProblemaUbicacion.permisoNegado);
    }
    if (permiso == LocationPermission.deniedForever) {
      return const ResultadoUbicacion.error(ProblemaUbicacion.permisoBloqueado);
    }

    // 3) Lectura del GPS (precisión media: basta para saber el municipio).
    Position? posicion;
    try {
      posicion = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 20),
        ),
      );
    } catch (_) {
      // Sin señal a tiempo (por ejemplo, bajo techo): se usa la última
      // posición conocida del celular, si existe.
      try {
        posicion = await Geolocator.getLastKnownPosition();
      } catch (_) {
        posicion = null;
      }
    }
    if (posicion == null) {
      return const ResultadoUbicacion.error(ProblemaUbicacion.sinSenal);
    }

    // 4) Municipio con la cabecera más cercana.
    Municipio? cercano;
    double mejorMetros = double.infinity;
    for (final Municipio m in Municipio.all()) {
      final double metros = Geolocator.distanceBetween(
        posicion.latitude,
        posicion.longitude,
        m.latitud,
        m.longitud,
      );
      if (metros < mejorMetros) {
        mejorMetros = metros;
        cercano = m;
      }
    }
    if (cercano == null) {
      return const ResultadoUbicacion.error(ProblemaUbicacion.sinSenal);
    }
    return ResultadoUbicacion.exito(cercano, mejorMetros / 1000);
  }

  static Future<bool> abrirAjustesDeLaApp() => Geolocator.openAppSettings();

  static Future<bool> abrirAjustesDeUbicacion() => Geolocator.openLocationSettings();
}
