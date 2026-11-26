/// Contacto del directorio de emergencias (tabla `contactos_emergencia`).
class ContactoEmergencia {
  /// null = número nacional, válido en todos los municipios.
  final int? municipioId;
  final String nombre;
  final String descripcion;
  final String telefono;
  final String emoji;

  /// true = sección "Emergencias", false = sección "Directorio".
  final bool esEmergencia;

  /// Posición dentro de su sección.
  final int orden;

  const ContactoEmergencia({
    this.municipioId,
    required this.nombre,
    required this.descripcion,
    required this.telefono,
    required this.emoji,
    required this.esEmergencia,
    this.orden = 0,
  });

  /// Número nacional de emergencias en México (tarjeta roja).
  static const ContactoEmergencia numero911 = ContactoEmergencia(
    nombre: "Emergencias 911",
    descripcion: "Policía, ambulancia y bomberos",
    telefono: "911",
    emoji: "🚨",
    esEmergencia: true,
  );

  factory ContactoEmergencia.fromMap(Map<String, Object?> fila) {
    return ContactoEmergencia(
      municipioId: fila['municipio_id'] as int?,
      nombre: fila['nombre'] as String,
      descripcion: fila['descripcion'] as String,
      telefono: fila['telefono'] as String,
      emoji: fila['emoji'] as String,
      esEmergencia: fila['es_emergencia'] == 1,
      orden: fila['orden'] as int,
    );
  }

  Map<String, Object?> toMap() => {
        'municipio_id': municipioId,
        'nombre': nombre,
        'descripcion': descripcion,
        'telefono': telefono,
        'emoji': emoji,
        'es_emergencia': esEmergencia ? 1 : 0,
        'orden': orden,
      };
}
